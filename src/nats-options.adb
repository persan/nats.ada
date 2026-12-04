with Ada.Unchecked_Conversion;
with Interfaces;
with Interfaces.C;
with Interfaces.C.Extensions;
with Interfaces.C.Strings;
with NATS.Low_Level.nats_status_h;
with NATS.Status_To_Thick;
with NATS.Low_Level.nats_nats_h;

package body NATS.Options is

   use Low_Level.nats_nats_h;
   use Interfaces.C.Extensions;
   use Interfaces.C.Strings;

   procedure Check (S : NATS.Low_Level.nats_status_h.natsStatus);

   procedure Check (S : NATS.Low_Level.nats_status_h.natsStatus) is
      Code : constant NATS.Status_Code := Status_To_Thick (S);
   begin
      Raise_On (Code);
   end Check;

   function GetImpl (Opts : Option) return NATSOptions_Access is
   begin
      return Opts.Impl;
   end GetImpl;

   ---------------------------------------------------------------------------
   --  Token handler bridging
   --
   --  The C library stores the token callback and its closure, then calls the
   --  callback from the connection thread while building the CONNECT
   --  protocol. The closure points into a static pool of boxes so that the
   --  user's handler access stays reachable (no GC relocation, no heap
   --  bookkeeping). The token string itself is copied into a single
   --  package-level buffer: the C library reads it synchronously within the
   --  callback call, so one buffer is safe for all handlers.
   ---------------------------------------------------------------------------

   type Token_Box is record
      Handler : TokenHandler_Access;
   end record;

   Token_Boxes : array (1 .. 32) of Token_Box;

   type Token_Box_Access is access all Token_Box;
   function As_Box is new
     Ada.Unchecked_Conversion (System.Address, Token_Box_Access);

   Token_Buffer : aliased String (1 .. 4096) := (others => Character'Val (0));
   function As_Chars_Ptr is new
     Ada.Unchecked_Conversion (System.Address, chars_ptr);

   function Token_Bridge (Closure : System.Address) return chars_ptr
   with Convention => C;

   function Token_Bridge (Closure : System.Address) return chars_ptr is
      type Local is record
         Handler : TokenHandler_Access;
      end record;
      L     : aliased constant Local := (Handler => As_Box (Closure).Handler);
      Token : constant String := L.Handler.TokenHandler;
   begin
      if Token'Length + 1 > Token_Buffer'Length then
         raise NATS_Error
           with
             "token longer than "
             & Integer'Image (Token_Buffer'Length - 1)
             & " characters";
      end if;
      Token_Buffer (1 .. Token'Length) := Token;
      Token_Buffer (Token'Length + 1) := Character'Val (0);
      return As_Chars_Ptr (Token_Buffer'Address);
   end Token_Bridge;

   ---------------------------------------------------------------------------
   --  Create / destroy
   ---------------------------------------------------------------------------

   procedure Initialize (opts : in out Option) is
   begin
      Check (natsOptions_Create (opts.Impl'Address));
   end Initialize;

   procedure Finalize (opts : in out Option) is
   begin
      if opts.Impl /= null then
         natsOptions_Destroy (opts.Impl);
         opts.Impl := null;
      end if;
   end Finalize;

   ---------------------------------------------------------------------------
   --  Server / connection
   ---------------------------------------------------------------------------

   procedure SetURL (opts : in out Option; url : String) is
      URL_C : chars_ptr;
   begin
      URL_C := New_String (url);
      Check (natsOptions_SetURL (opts.Impl, URL_C));
      URL_C.Free;
   end SetURL;

   procedure SetServers
     (opts : in out Option; servers : System.Address; serversCount : Integer)
   is
   begin
      Check
        (natsOptions_SetServers
           (opts.Impl, servers, Interfaces.C.int (serversCount)));
   end SetServers;

   procedure SetUserInfo
     (opts : in out Option; user : String; password : String)
   is
      User_C     : chars_ptr;
      Password_C : chars_ptr;
   begin
      User_C := New_String (user);
      Password_C := New_String (password);
      Check (natsOptions_SetUserInfo (opts.Impl, User_C, Password_C));
      User_C.Free;
      Password_C.Free;
   end SetUserInfo;

   procedure SetToken (opts : in out Option; token : String) is
      Token_C : chars_ptr;
   begin
      Token_C := New_String (token);
      Check (natsOptions_SetToken (opts.Impl, Token_C));
      Token_C.Free;
   end SetToken;

   procedure SetTokenHandler
     (opts : in out Option; Handler : TokenHandler_Access)
   is
      Index : Natural := 0;
   begin
      if Handler = null then
         raise NATS_Error with "null token handler";
      end if;
      for I in Token_Boxes'Range loop
         if Token_Boxes (I).Handler = null then
            Index := I;
            exit;
         end if;
      end loop;
      if Index = 0 then
         raise NATS_Error
           with
             "no free token handler slot (maximum "
             & Integer'Image (Token_Boxes'Length)
             & ")";
      end if;
      Token_Boxes (Index).Handler := Handler;
      Check
        (natsOptions_SetTokenHandler
           (opts.Impl, Token_Bridge'Access, Token_Boxes (Index)'Address));
   end SetTokenHandler;

   ---------------------------------------------------------------------------
   --  Connection-event handler bridging (connected / closed callbacks).
   --
   --  Same closure-pool approach as the token handler: a static pool of
   --  boxes carries the user's handler accesses, and the C trampolines
   --  dispatch through the box. The callbacks are invoked from library
   --  threads.
   ---------------------------------------------------------------------------

   type Event_Box is record
      Connected : Connected_Handler_Access;
      Closed    : Closed_Handler_Access;
   end record;

   Event_Boxes : array (1 .. 32) of Event_Box;

   type Event_Box_Access is access all Event_Box;
   function As_Event_Box is new
     Ada.Unchecked_Conversion (System.Address, Event_Box_Access);

   procedure Connected_Bridge
     (NC : access natsConnection; Closure : System.Address)
   with Convention => C;

   procedure Connected_Bridge
     (NC : access natsConnection; Closure : System.Address)
   is
      Buffer : aliased String (1 .. 256) := (others => Character'Val (0));
      function As_Chars is new
        Ada.Unchecked_Conversion (System.Address, chars_ptr);
   begin
      if As_Event_Box (Closure).Connected /= null then
         if Status_To_Thick
              (natsConnection_GetConnectedUrl
                 (NC, As_Chars (Buffer'Address), 255)) = Ok
         then
            As_Event_Box (Closure).Connected.On_Connected
              (As_Chars (Buffer'Address).Value);
         end if;
      end if;
   end Connected_Bridge;

   procedure Closed_Bridge
     (NC : access natsConnection; Closure : System.Address)
   with Convention => C;

   procedure Closed_Bridge
     (NC : access natsConnection; Closure : System.Address)
   is
      Buffer : aliased String (1 .. 1024) := (others => Character'Val (0));
      function As_Chars is new
        Ada.Unchecked_Conversion (System.Address, chars_ptr);
   begin
      if As_Event_Box (Closure).Closed /= null then
         if Status_To_Thick
              (natsConnection_ReadLastError
                 (NC, As_Chars (Buffer'Address), 1023)) = Ok
         then
            As_Event_Box (Closure).Closed.On_Closed
              (As_Chars (Buffer'Address).Value);
         end if;
      end if;
   end Closed_Bridge;

   procedure Set_Retry_On_Failed_Connect
     (opts : in out Option; retry : Boolean := True;
      Connected : Connected_Handler_Access := null)
   is
      Index : Natural := 0;
   begin
      if Connected /= null then
         for I in Event_Boxes'Range loop
            if Event_Boxes (I).Connected = null
              and then Event_Boxes (I).Closed = null
            then
               Index := I;
               exit;
            end if;
         end loop;
         if Index = 0 then
            raise NATS_Error
              with "no free connection-event handler slot (maximum "
              & Integer'Image (Event_Boxes'Length) & ")";
         end if;
         Event_Boxes (Index).Connected := Connected;
      end if;
      Check
        (natsOptions_SetRetryOnFailedConnect
           (opts.Impl,
            bool (retry),
            (if Connected = null
             then null
             else Connected_Bridge'Access),
            (if Connected = null
             then System.Null_Address
             else Event_Boxes (Index)'Address)));
   end Set_Retry_On_Failed_Connect;

   procedure Set_Closed_CB
     (opts : in out Option; Handler : Closed_Handler_Access)
   is
      Index : Natural := 0;
   begin
      if Handler /= null then
         for I in Event_Boxes'Range loop
            if Event_Boxes (I).Connected = null
              and then Event_Boxes (I).Closed = null
            then
               Index := I;
               exit;
            end if;
         end loop;
         if Index = 0 then
            raise NATS_Error
              with "no free connection-event handler slot (maximum "
              & Integer'Image (Event_Boxes'Length) & ")";
         end if;
         Event_Boxes (Index).Closed := Handler;
      end if;
      Check
        (natsOptions_SetClosedCB
           (opts.Impl,
            (if Handler = null
             then null
             else Closed_Bridge'Access),
            (if Handler = null
             then System.Null_Address
             else Event_Boxes (Index)'Address)));
   end Set_Closed_CB;

   procedure SetNoRandomize
     (opts : in out Option; noRandomize : Boolean := True) is
   begin
      Check (natsOptions_SetNoRandomize (opts.Impl, bool (noRandomize)));
   end SetNoRandomize;

   procedure SetTimeout (opts : in out Option; timeout : Duration) is
   begin
      Check (natsOptions_SetTimeout (opts.Impl, To_MS (timeout)));
   end SetTimeout;

   procedure SetName (opts : in out Option; name : String) is
      Name_C : chars_ptr;
   begin
      Name_C := New_String (name);
      Check (natsOptions_SetName (opts.Impl, Name_C));
      Name_C.Free;
   end SetName;

   procedure SetSecure (opts : in out Option; secure : Boolean := True) is
   begin
      Check (natsOptions_SetSecure (opts.Impl, bool (secure)));
   end SetSecure;

   ---------------------------------------------------------------------------
   --  TLS
   ---------------------------------------------------------------------------

   procedure TLSHandshakeFirst (opts : in out Option) is
   begin
      Check (natsOptions_TLSHandshakeFirst (opts.Impl));
   end TLSHandshakeFirst;

   procedure AllowConcurrentTLSHandshakes (opts : in out Option) is
   begin
      Check (natsOptions_AllowConcurrentTLSHandshakes (opts.Impl));
   end AllowConcurrentTLSHandshakes;

   procedure LoadCATrustedCertificates
     (opts : in out Option; fileName : String)
   is
      FileName_C : chars_ptr;
   begin
      FileName_C := New_String (fileName);
      Check (natsOptions_LoadCATrustedCertificates (opts.Impl, FileName_C));
      FileName_C.Free;
   end LoadCATrustedCertificates;

   procedure LoadCATrustedCertificatesPath
     (opts : in out Option; path : String) is
   begin
      --  The symbol natsOptions_LoadCATrustedCertificatesPath is defined in
      --  the C source (opts.c) but is not exported by the prebuilt libnats.
      --  Calling it would be an undefined reference at link time, so the
      --  operation is reported as unavailable instead. Rebuild nats.c and
      --  restore the C call to enable it.
      null;  --  Opts is not dereferenced: the operation never reaches C.
      raise NATS_Error
        with
          "LoadCATrustedCertificatesPath("""
          & path
          & """) unavailable: symbol missing from linked libnats";
   end LoadCATrustedCertificatesPath;

   procedure SetCATrustedCertificates
     (opts : in out Option; certificates : String)
   is
      Certificates_C : chars_ptr;
   begin
      Certificates_C := New_String (certificates);
      Check (natsOptions_SetCATrustedCertificates (opts.Impl, Certificates_C));
      Certificates_C.Free;
   end SetCATrustedCertificates;

   procedure LoadCertificatesChain
     (opts : in out Option; certsFileName : String; keyFileName : String)
   is
      CertsFileName_C : chars_ptr;
      KeyFileName_C   : chars_ptr;
   begin
      CertsFileName_C := New_String (certsFileName);
      KeyFileName_C := New_String (keyFileName);
      Check
        (natsOptions_LoadCertificatesChain
           (opts.Impl, CertsFileName_C, KeyFileName_C));
      CertsFileName_C.Free;
      KeyFileName_C.Free;
   end LoadCertificatesChain;

   procedure LoadCertificatesChainDynamic
     (opts : in out Option; certsFileName : String; keyFileName : String) is
   begin
      --  The symbol natsOptions_LoadCertificatesChainDynamic is defined in
      --  the C source (opts.c) but is not exported by the prebuilt libnats.
      --  Calling it would be an undefined reference at link time, so the
      --  operation is reported as unavailable instead. Rebuild nats.c and
      --  restore the C call to enable it.
      null;  --  Opts is not dereferenced: the operation never reaches C.
      raise NATS_Error
        with
          "LoadCertificatesChainDynamic("""
          & certsFileName
          & """, """
          & keyFileName
          & """) unavailable: symbol missing from linked libnats";
   end LoadCertificatesChainDynamic;

   procedure SetCertificatesChain
     (opts : in out Option; cert : String; key : String)
   is
      Cert_C : chars_ptr;
      Key_C  : chars_ptr;
   begin
      Cert_C := New_String (cert);
      Key_C := New_String (key);
      Check (natsOptions_SetCertificatesChain (opts.Impl, Cert_C, Key_C));
      Cert_C.Free;
      Key_C.Free;
   end SetCertificatesChain;

   procedure SetCiphers (opts : in out Option; ciphers : String) is
      Ciphers_C : chars_ptr;
   begin
      Ciphers_C := New_String (ciphers);
      Check (natsOptions_SetCiphers (opts.Impl, Ciphers_C));
      Ciphers_C.Free;
   end SetCiphers;

   procedure SetCipherSuites (opts : in out Option; ciphers : String) is
   begin
      --  The symbol natsOptions_SetCipherSuites is defined in the C source
      --  (opts.c) but is not exported by the prebuilt libnats. Calling it
      --  would be an undefined reference at link time, so the operation is
      --  reported as unavailable instead. Rebuild nats.c and restore the C
      --  call to enable it.
      null;  --  Opts is not dereferenced: the operation never reaches C.
      raise NATS_Error
        with
          "SetCipherSuites("""
          & ciphers
          & """) unavailable: symbol missing from linked libnats";
   end SetCipherSuites;

   procedure SetExpectedHostname (opts : in out Option; hostname : String) is
      Hostname_C : chars_ptr;
   begin
      Hostname_C := New_String (hostname);
      Check (natsOptions_SetExpectedHostname (opts.Impl, Hostname_C));
      Hostname_C.Free;
   end SetExpectedHostname;

   procedure SkipServerVerification
     (opts : in out Option; skip : Boolean := True) is
   begin
      Check (natsOptions_SkipServerVerification (opts.Impl, bool (skip)));
   end SkipServerVerification;

   ---------------------------------------------------------------------------
   --  Client behaviour
   ---------------------------------------------------------------------------

   procedure SetVerbose (opts : in out Option; verbose : Boolean := True) is
   begin
      Check (natsOptions_SetVerbose (opts.Impl, bool (verbose)));
   end SetVerbose;

   procedure SetPedantic (opts : in out Option; pedantic : Boolean := True) is
   begin
      Check (natsOptions_SetPedantic (opts.Impl, bool (pedantic)));
   end SetPedantic;

   procedure SetPingInterval (opts : in out Option; interval : Duration) is
   begin
      Check (natsOptions_SetPingInterval (opts.Impl, To_MS (interval)));
   end SetPingInterval;

   procedure SetMaxPingsOut (opts : in out Option; maxPingsOut : Positive) is
   begin
      Check
        (natsOptions_SetMaxPingsOut
           (opts.Impl, Interfaces.C.int (maxPingsOut)));
   end SetMaxPingsOut;

   procedure SetIgnoreAuthErrorAbort
     (opts : in out Option; ignore : Boolean := True) is
   begin
      Check (natsOptions_SetIgnoreAuthErrorAbort (opts.Impl, bool (ignore)));
   end SetIgnoreAuthErrorAbort;

   procedure SetIOBufSize (opts : in out Option; ioBufSize : Natural) is
   begin
      Check
        (natsOptions_SetIOBufSize (opts.Impl, Interfaces.C.int (ioBufSize)));
   end SetIOBufSize;

   ---------------------------------------------------------------------------
   --  Reconnect
   ---------------------------------------------------------------------------

   procedure SetAllowReconnect (opts : in out Option; allow : Boolean := True)
   is
   begin
      Check (natsOptions_SetAllowReconnect (opts.Impl, bool (allow)));
   end SetAllowReconnect;

   procedure SetReconnectOnProtocolError
     (opts : in out Option; reconnect : Boolean := True) is
   begin
      Check
        (natsOptions_SetReconnectOnProtocolError
           (opts.Impl, bool (reconnect)));
   end SetReconnectOnProtocolError;

   procedure SetMaxReconnect (opts : in out Option; maxReconnect : Positive) is
   begin
      Check
        (natsOptions_SetMaxReconnect
           (opts.Impl, Interfaces.C.int (maxReconnect)));
   end SetMaxReconnect;

   procedure SetReconnectWait (opts : in out Option; reconnectWait : Duration)
   is
   begin
      Check (natsOptions_SetReconnectWait (opts.Impl, To_MS (reconnectWait)));
   end SetReconnectWait;

   procedure SetReconnectJitter
     (opts : in out Option; jitter : Duration; jitterTLS : Duration) is
   begin
      Check
        (natsOptions_SetReconnectJitter
           (opts.Impl, To_MS (jitter), To_MS (jitterTLS)));
   end SetReconnectJitter;

   procedure SetReconnectBufSize
     (opts : in out Option; reconnectBufSize : Natural) is
   begin
      Check
        (natsOptions_SetReconnectBufSize
           (opts.Impl, Interfaces.C.int (reconnectBufSize)));
   end SetReconnectBufSize;

   ---------------------------------------------------------------------------
   --  Pending limits / message delivery
   ---------------------------------------------------------------------------

   procedure SetMaxPendingMsgs (opts : in out Option; maxPending : Natural) is
   begin
      Check
        (natsOptions_SetMaxPendingMsgs
           (opts.Impl, Interfaces.C.int (maxPending)));
   end SetMaxPendingMsgs;

   procedure SetMaxPendingBytes (opts : in out Option; maxPending : Natural) is
   begin
      Check
        (natsOptions_SetMaxPendingBytes
           (opts.Impl, Interfaces.Integer_64 (maxPending)));
   end SetMaxPendingBytes;

   procedure SetIgnoreDiscoveredServers
     (opts : in out Option; ignore : Boolean := True) is
   begin
      Check
        (natsOptions_SetIgnoreDiscoveredServers (opts.Impl, bool (ignore)));
   end SetIgnoreDiscoveredServers;

   procedure UseGlobalMessageDelivery
     (opts : in out Option; global : Boolean := True) is
   begin
      Check (natsOptions_UseGlobalMessageDelivery (opts.Impl, bool (global)));
   end UseGlobalMessageDelivery;

   procedure IPResolutionOrder (opts : in out Option; order : Integer) is
   begin
      Check
        (natsOptions_IPResolutionOrder (opts.Impl, Interfaces.C.int (order)));
   end IPResolutionOrder;

   ---------------------------------------------------------------------------
   --  Publishing / requests
   ---------------------------------------------------------------------------

   procedure SetSendAsap (opts : in out Option; sendAsap : Boolean := True) is
   begin
      Check (natsOptions_SetSendAsap (opts.Impl, bool (sendAsap)));
   end SetSendAsap;

   procedure SetFlusherWaitMicros
     (opts : in out Option; FlusherWait : Duration) is
   begin
      Check
        (natsOptions_SetFlusherWaitMicros (opts.Impl, To_US (FlusherWait)));
   end SetFlusherWaitMicros;

   procedure UseOldRequestStyle
     (opts : in out Option; useOldStyle : Boolean := True) is
   begin
      Check (natsOptions_UseOldRequestStyle (opts.Impl, bool (useOldStyle)));
   end UseOldRequestStyle;

   procedure SetFailRequestsOnDisconnect
     (opts : in out Option; failRequests : Boolean := True) is
   begin
      Check
        (natsOptions_SetFailRequestsOnDisconnect
           (opts.Impl, bool (failRequests)));
   end SetFailRequestsOnDisconnect;

   procedure SetNoEcho (opts : in out Option; noEcho : Boolean := True) is
   begin
      Check (natsOptions_SetNoEcho (opts.Impl, bool (noEcho)));
   end SetNoEcho;

   ---------------------------------------------------------------------------
   --  Authentication
   ---------------------------------------------------------------------------

   procedure SetUserCredentialsFromFiles
     (opts : in out Option; userOrChainedFile : String; seedFile : String)
   is
      UserOrChainedFile_C : chars_ptr;
      SeedFile_C          : chars_ptr;
   begin
      UserOrChainedFile_C := New_String (userOrChainedFile);
      SeedFile_C := New_String (seedFile);
      Check
        (natsOptions_SetUserCredentialsFromFiles
           (opts.Impl, UserOrChainedFile_C, SeedFile_C));
      UserOrChainedFile_C.Free;
      SeedFile_C.Free;
   end SetUserCredentialsFromFiles;

   procedure SetUserCredentialsFromMemory
     (opts : in out Option; jwtAndSeedContent : String)
   is
      JwtAndSeedContent_C : chars_ptr;
   begin
      JwtAndSeedContent_C := New_String (jwtAndSeedContent);
      Check
        (natsOptions_SetUserCredentialsFromMemory
           (opts.Impl, JwtAndSeedContent_C));
      JwtAndSeedContent_C.Free;
   end SetUserCredentialsFromMemory;

   procedure SetNKeyFromSeed
     (opts : in out Option; pubKey : String; seedFile : String)
   is
      PubKey_C   : chars_ptr;
      SeedFile_C : chars_ptr;
   begin
      PubKey_C := New_String (pubKey);
      SeedFile_C := New_String (seedFile);
      Check (natsOptions_SetNKeyFromSeed (opts.Impl, PubKey_C, SeedFile_C));
      PubKey_C.Free;
      SeedFile_C.Free;
   end SetNKeyFromSeed;

   ---------------------------------------------------------------------------
   --  Misc
   ---------------------------------------------------------------------------

   procedure SetWriteDeadline (opts : in out Option; deadline : Duration) is
   begin
      Check (natsOptions_SetWriteDeadline (opts.Impl, To_MS (deadline)));
   end SetWriteDeadline;

   procedure DisableNoResponders
     (opts : in out Option; disabled : Boolean := True) is
   begin
      Check (natsOptions_DisableNoResponders (opts.Impl, bool (disabled)));
   end DisableNoResponders;

   procedure SetCustomInboxPrefix (opts : in out Option; inboxPrefix : String)
   is
      InboxPrefix_C : chars_ptr;
   begin
      InboxPrefix_C := New_String (inboxPrefix);
      Check (natsOptions_SetCustomInboxPrefix (opts.Impl, InboxPrefix_C));
      InboxPrefix_C.Free;
   end SetCustomInboxPrefix;

   procedure SetMessageBufferPadding
     (opts : in out Option; paddingSize : Natural) is
   begin
      Check
        (natsOptions_SetMessageBufferPadding
           (opts.Impl, Interfaces.C.int (paddingSize)));
   end SetMessageBufferPadding;

end NATS.Options;
