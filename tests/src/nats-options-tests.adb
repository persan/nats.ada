------------------------------------------------------------------------------
--  NATS.Options.Tests
--
--  Test case for the NATS.Options package. Each test builds a fresh
--  NATS.Options.Option (which creates and destroys a C natsOptions behind
--  the scenes) so the tests are independent.
--
--  Conventions:
--    * "PASS" tests call a setter with a valid argument and expect no
--      exception. If the setter raises, AUnit records the failure.
--    * "RAISE" tests call a setter with an argument that the (TLS-off)
--      C library rejects and expect NATS.Error to be raised.
--
--  NOTE: Three setters (LoadCATrustedCertificatesPath,
--  LoadCertificatesChainDynamic, SetCipherSuites) are intentionally NOT
--  tested: they are not exported by the TLS-off C library (libnats.dll),
--  so references to them would not link.
------------------------------------------------------------------------------
with AUnit.Assertions;
with GNAT.Source_Info;
with NATS;
with NATS.Options;
use  AUnit.Assertions;

package body NATS.Options.Tests is

   Test_Case_Name : constant String :=
      GNAT.Source_Info.Enclosing_Entity;

   function Name (Test : Test_Case) return AUnit.Message_String is
      pragma Unreferenced (Test);
   begin
      return AUnit.Format (Test_Case_Name);
   end Name;

   procedure Set_Up_Case (Test : in out Test_Case) is
      pragma Unreferenced (Test);
   begin
      NATS.Initialize (0);
   end Set_Up_Case;

   ---------------------------------------------------------------------------
   --  Forward declarations
   ---------------------------------------------------------------------------
   procedure Set_URL (Test : in out AUnit.Test_Cases.Test_Case'Class);
   procedure Set_Servers (Test : in out AUnit.Test_Cases.Test_Case'Class);
   procedure Set_User_Info (Test : in out AUnit.Test_Cases.Test_Case'Class);
   procedure Set_Token (Test : in out AUnit.Test_Cases.Test_Case'Class);
   procedure Set_Token_Handler_Valid (Test : in out AUnit.Test_Cases.Test_Case'Class);
   procedure Set_Token_Handler_Null_Raises (Test : in out AUnit.Test_Cases.Test_Case'Class);
   procedure Set_No_Randomize (Test : in out AUnit.Test_Cases.Test_Case'Class);
   procedure Set_Timeout_Positive (Test : in out AUnit.Test_Cases.Test_Case'Class);
   procedure Set_Timeout_Negative_Raises (Test : in out AUnit.Test_Cases.Test_Case'Class);
   procedure Set_Name (Test : in out AUnit.Test_Cases.Test_Case'Class);
   procedure Set_Verbose (Test : in out AUnit.Test_Cases.Test_Case'Class);
   procedure Set_Pedantic (Test : in out AUnit.Test_Cases.Test_Case'Class);
   procedure Set_Ping_Interval (Test : in out AUnit.Test_Cases.Test_Case'Class);
   procedure Set_Max_Pings_Out (Test : in out AUnit.Test_Cases.Test_Case'Class);
   procedure Set_Ignore_Auth_Error_Abort (Test : in out AUnit.Test_Cases.Test_Case'Class);
   procedure Set_IO_Buf_Size (Test : in out AUnit.Test_Cases.Test_Case'Class);
   procedure Set_Allow_Reconnect (Test : in out AUnit.Test_Cases.Test_Case'Class);
   procedure Set_Reconnect_On_Protocol_Error (Test : in out AUnit.Test_Cases.Test_Case'Class);
   procedure Set_Max_Reconnect (Test : in out AUnit.Test_Cases.Test_Case'Class);
   procedure Set_Reconnect_Wait_Positive (Test : in out AUnit.Test_Cases.Test_Case'Class);
   procedure Set_Reconnect_Wait_Negative_Raises (Test : in out AUnit.Test_Cases.Test_Case'Class);
   procedure Set_Reconnect_Jitter_Positive (Test : in out AUnit.Test_Cases.Test_Case'Class);
   procedure Set_Reconnect_Jitter_Negative_Raises (Test : in out AUnit.Test_Cases.Test_Case'Class);
   procedure Set_Reconnect_Buf_Size (Test : in out AUnit.Test_Cases.Test_Case'Class);
   procedure Set_Max_Pending_Msgs (Test : in out AUnit.Test_Cases.Test_Case'Class);
   procedure Set_Max_Pending_Bytes (Test : in out AUnit.Test_Cases.Test_Case'Class);
   procedure Set_Ignore_Discovered_Servers (Test : in out AUnit.Test_Cases.Test_Case'Class);
   procedure Use_Global_Message_Delivery (Test : in out AUnit.Test_Cases.Test_Case'Class);
   procedure IP_Resolution_Order (Test : in out AUnit.Test_Cases.Test_Case'Class);
   procedure Set_Send_Asap (Test : in out AUnit.Test_Cases.Test_Case'Class);
   procedure Set_Flusher_Wait_Micros_Positive (Test : in out AUnit.Test_Cases.Test_Case'Class);
   procedure Set_Flusher_Wait_Negative_Raises (Test : in out AUnit.Test_Cases.Test_Case'Class);
   procedure Use_Old_Request_Style (Test : in out AUnit.Test_Cases.Test_Case'Class);
   procedure Set_Fail_Requests_On_Disconnect (Test : in out AUnit.Test_Cases.Test_Case'Class);
   procedure Set_No_Echo (Test : in out AUnit.Test_Cases.Test_Case'Class);
   procedure Set_Write_Deadline_Positive (Test : in out AUnit.Test_Cases.Test_Case'Class);
   procedure Set_Write_Deadline_Negative_Raises (Test : in out AUnit.Test_Cases.Test_Case'Class);
   procedure Disable_No_Responders (Test : in out AUnit.Test_Cases.Test_Case'Class);
   procedure Set_Custom_Inbox_Prefix (Test : in out AUnit.Test_Cases.Test_Case'Class);
   procedure Set_Message_Buffer_Padding (Test : in out AUnit.Test_Cases.Test_Case'Class);
   procedure Set_User_Credentials_From_Files_Raises (Test : in out AUnit.Test_Cases.Test_Case'Class);
   procedure Set_NKey_From_Seed_Raises (Test : in out AUnit.Test_Cases.Test_Case'Class);
   procedure Get_Impl_Non_Null (Test : in out AUnit.Test_Cases.Test_Case'Class);
   procedure Set_Secure_Raises (Test : in out AUnit.Test_Cases.Test_Case'Class);
   procedure TLS_Handshake_First_Raises (Test : in out AUnit.Test_Cases.Test_Case'Class);
   procedure Allow_Concurrent_TLS_Handshakes_Raises (Test : in out AUnit.Test_Cases.Test_Case'Class);
   procedure Load_CA_Trusted_Certificates_Raises (Test : in out AUnit.Test_Cases.Test_Case'Class);
   procedure Set_CA_Trusted_Certificates_Raises (Test : in out AUnit.Test_Cases.Test_Case'Class);
   procedure Load_Certificates_Chain_Raises (Test : in out AUnit.Test_Cases.Test_Case'Class);
   procedure Set_Certificates_Chain_Raises (Test : in out AUnit.Test_Cases.Test_Case'Class);
   procedure Set_Ciphers_Raises (Test : in out AUnit.Test_Cases.Test_Case'Class);
   procedure Set_Expected_Hostname_Raises (Test : in out AUnit.Test_Cases.Test_Case'Class);
   procedure Skip_Server_Verification_Raises (Test : in out AUnit.Test_Cases.Test_Case'Class);

   ---------------------------------------------------------------------------
   --  PASS tests: valid argument, no exception expected
   ---------------------------------------------------------------------------
   procedure Set_URL (Test : in out AUnit.Test_Cases.Test_Case'Class) is
      pragma Unreferenced (Test);
      O : NATS.Options.Option;
   begin
      NATS.Options.SetURL (O, "nats://localhost:4222");
      Assert (True, "Set_URL");
   end Set_URL;

   procedure Set_Servers (Test : in out AUnit.Test_Cases.Test_Case'Class) is
      pragma Unreferenced (Test);
      O : NATS.Options.Option;
   begin
      NATS.Options.SetServers (O, System.Null_Address, 0);
      Assert (True, "Set_Servers (null, 0)");
   end Set_Servers;

   procedure Set_User_Info (Test : in out AUnit.Test_Cases.Test_Case'Class) is
      pragma Unreferenced (Test);
      O : NATS.Options.Option;
   begin
      NATS.Options.SetUserInfo (O, "user", "pass");
      Assert (True, "Set_User_Info");
   end Set_User_Info;

   procedure Set_Token (Test : in out AUnit.Test_Cases.Test_Case'Class) is
      pragma Unreferenced (Test);
      O : NATS.Options.Option;
   begin
      NATS.Options.SetToken (O, "mytoken");
      Assert (True, "Set_Token");
   end Set_Token;

   procedure Set_Token_Handler_Valid (Test : in out AUnit.Test_Cases.Test_Case'Class) is
      pragma Unreferenced (Test);
      O : NATS.Options.Option;

      type Handler_Type is new NATS.Options.TokenHandler_Interface with null record;

      function TokenHandler (Self : in out Handler_Type) return String is
         pragma Unreferenced (Self);
      begin
         return "handler-token";
      end TokenHandler;

      H : aliased Handler_Type;
   begin
      NATS.Options.SetTokenHandler (O, H'Unchecked_Access);
      Assert (True, "Set_Token_Handler_Valid");
   end Set_Token_Handler_Valid;

   procedure Set_No_Randomize (Test : in out AUnit.Test_Cases.Test_Case'Class) is
      pragma Unreferenced (Test);
      O : NATS.Options.Option;
   begin
      NATS.Options.SetNoRandomize (O, True);
      Assert (True, "Set_No_Randomize");
   end Set_No_Randomize;

   procedure Set_Timeout_Positive (Test : in out AUnit.Test_Cases.Test_Case'Class) is
      pragma Unreferenced (Test);
      O : NATS.Options.Option;
   begin
      NATS.Options.SetTimeout (O, Duration (5.0));
      Assert (True, "Set_Timeout (5s)");
   end Set_Timeout_Positive;

   procedure Set_Name (Test : in out AUnit.Test_Cases.Test_Case'Class) is
      pragma Unreferenced (Test);
      O : NATS.Options.Option;
   begin
      NATS.Options.SetName (O, "test-client");
      Assert (True, "Set_Name");
   end Set_Name;

   procedure Set_Verbose (Test : in out AUnit.Test_Cases.Test_Case'Class) is
      pragma Unreferenced (Test);
      O : NATS.Options.Option;
   begin
      NATS.Options.SetVerbose (O, True);
      Assert (True, "Set_Verbose");
   end Set_Verbose;

   procedure Set_Pedantic (Test : in out AUnit.Test_Cases.Test_Case'Class) is
      pragma Unreferenced (Test);
      O : NATS.Options.Option;
   begin
      NATS.Options.SetPedantic (O, True);
      Assert (True, "Set_Pedantic");
   end Set_Pedantic;

   procedure Set_Ping_Interval (Test : in out AUnit.Test_Cases.Test_Case'Class) is
      pragma Unreferenced (Test);
      O : NATS.Options.Option;
   begin
      NATS.Options.SetPingInterval (O, Duration (30.0));
      Assert (True, "Set_Ping_Interval (30s)");
   end Set_Ping_Interval;

   procedure Set_Max_Pings_Out (Test : in out AUnit.Test_Cases.Test_Case'Class) is
      pragma Unreferenced (Test);
      O : NATS.Options.Option;
   begin
      NATS.Options.SetMaxPingsOut (O, 2);
      Assert (True, "Set_Max_Pings_Out");
   end Set_Max_Pings_Out;

   procedure Set_Ignore_Auth_Error_Abort (Test : in out AUnit.Test_Cases.Test_Case'Class) is
      pragma Unreferenced (Test);
      O : NATS.Options.Option;
   begin
      NATS.Options.SetIgnoreAuthErrorAbort (O, True);
      Assert (True, "Set_Ignore_Auth_Error_Abort");
   end Set_Ignore_Auth_Error_Abort;

   procedure Set_IO_Buf_Size (Test : in out AUnit.Test_Cases.Test_Case'Class) is
      pragma Unreferenced (Test);
      O : NATS.Options.Option;
   begin
      NATS.Options.SetIOBufSize (O, 32000);
      Assert (True, "Set_IO_Buf_Size");
   end Set_IO_Buf_Size;

   procedure Set_Allow_Reconnect (Test : in out AUnit.Test_Cases.Test_Case'Class) is
      pragma Unreferenced (Test);
      O : NATS.Options.Option;
   begin
      NATS.Options.SetAllowReconnect (O, True);
      Assert (True, "Set_Allow_Reconnect");
   end Set_Allow_Reconnect;

   procedure Set_Reconnect_On_Protocol_Error (Test : in out AUnit.Test_Cases.Test_Case'Class) is
      pragma Unreferenced (Test);
      O : NATS.Options.Option;
   begin
      NATS.Options.SetReconnectOnProtocolError (O, True);
      Assert (True, "Set_Reconnect_On_Protocol_Error");
   end Set_Reconnect_On_Protocol_Error;

   procedure Set_Max_Reconnect (Test : in out AUnit.Test_Cases.Test_Case'Class) is
      pragma Unreferenced (Test);
      O : NATS.Options.Option;
   begin
      NATS.Options.SetMaxReconnect (O, 10);
      Assert (True, "Set_Max_Reconnect");
   end Set_Max_Reconnect;

   procedure Set_Reconnect_Wait_Positive (Test : in out AUnit.Test_Cases.Test_Case'Class) is
      pragma Unreferenced (Test);
      O : NATS.Options.Option;
   begin
      NATS.Options.SetReconnectWait (O, Duration (2.0));
      Assert (True, "Set_Reconnect_Wait (2s)");
   end Set_Reconnect_Wait_Positive;

   procedure Set_Reconnect_Jitter_Positive (Test : in out AUnit.Test_Cases.Test_Case'Class) is
      pragma Unreferenced (Test);
      O : NATS.Options.Option;
   begin
      NATS.Options.SetReconnectJitter (O, Duration (1.0), Duration (1.0));
      Assert (True, "Set_Reconnect_Jitter (1s, 1s)");
   end Set_Reconnect_Jitter_Positive;

   procedure Set_Reconnect_Buf_Size (Test : in out AUnit.Test_Cases.Test_Case'Class) is
      pragma Unreferenced (Test);
      O : NATS.Options.Option;
   begin
      NATS.Options.SetReconnectBufSize (O, 128000);
      Assert (True, "Set_Reconnect_Buf_Size");
   end Set_Reconnect_Buf_Size;

   procedure Set_Max_Pending_Msgs (Test : in out AUnit.Test_Cases.Test_Case'Class) is
      pragma Unreferenced (Test);
      O : NATS.Options.Option;
   begin
      NATS.Options.SetMaxPendingMsgs (O, 1024);
      Assert (True, "Set_Max_Pending_Msgs");
   end Set_Max_Pending_Msgs;

   procedure Set_Max_Pending_Bytes (Test : in out AUnit.Test_Cases.Test_Case'Class) is
      pragma Unreferenced (Test);
      O : NATS.Options.Option;
   begin
      NATS.Options.SetMaxPendingBytes (O, 8_000_000);
      Assert (True, "Set_Max_Pending_Bytes");
   end Set_Max_Pending_Bytes;

   procedure Set_Ignore_Discovered_Servers (Test : in out AUnit.Test_Cases.Test_Case'Class) is
      pragma Unreferenced (Test);
      O : NATS.Options.Option;
   begin
      NATS.Options.SetIgnoreDiscoveredServers (O, True);
      Assert (True, "Set_Ignore_Discovered_Servers");
   end Set_Ignore_Discovered_Servers;

   procedure Use_Global_Message_Delivery (Test : in out AUnit.Test_Cases.Test_Case'Class) is
      pragma Unreferenced (Test);
      O : NATS.Options.Option;
   begin
      NATS.Options.UseGlobalMessageDelivery (O, True);
      Assert (True, "Use_Global_Message_Delivery");
   end Use_Global_Message_Delivery;

   procedure IP_Resolution_Order (Test : in out AUnit.Test_Cases.Test_Case'Class) is
      pragma Unreferenced (Test);
      O : NATS.Options.Option;
   begin
      NATS.Options.IPResolutionOrder (O, 0);
      Assert (True, "IP_Resolution_Order (0)");
   end IP_Resolution_Order;

   procedure Set_Send_Asap (Test : in out AUnit.Test_Cases.Test_Case'Class) is
      pragma Unreferenced (Test);
      O : NATS.Options.Option;
   begin
      NATS.Options.SetSendAsap (O, True);
      Assert (True, "Set_Send_Asap");
   end Set_Send_Asap;

   procedure Set_Flusher_Wait_Micros_Positive (Test : in out AUnit.Test_Cases.Test_Case'Class) is
      pragma Unreferenced (Test);
      O : NATS.Options.Option;
   begin
      NATS.Options.SetFlusherWaitMicros (O, Duration (0.005));
      Assert (True, "Set_Flusher_Wait_Micros (5ms)");
   end Set_Flusher_Wait_Micros_Positive;

   procedure Use_Old_Request_Style (Test : in out AUnit.Test_Cases.Test_Case'Class) is
      pragma Unreferenced (Test);
      O : NATS.Options.Option;
   begin
      NATS.Options.UseOldRequestStyle (O, True);
      Assert (True, "Use_Old_Request_Style");
   end Use_Old_Request_Style;

   procedure Set_Fail_Requests_On_Disconnect (Test : in out AUnit.Test_Cases.Test_Case'Class) is
      pragma Unreferenced (Test);
      O : NATS.Options.Option;
   begin
      NATS.Options.SetFailRequestsOnDisconnect (O, True);
      Assert (True, "Set_Fail_Requests_On_Disconnect");
   end Set_Fail_Requests_On_Disconnect;

   procedure Set_No_Echo (Test : in out AUnit.Test_Cases.Test_Case'Class) is
      pragma Unreferenced (Test);
      O : NATS.Options.Option;
   begin
      NATS.Options.SetNoEcho (O, True);
      Assert (True, "Set_No_Echo");
   end Set_No_Echo;

   procedure Set_Write_Deadline_Positive (Test : in out AUnit.Test_Cases.Test_Case'Class) is
      pragma Unreferenced (Test);
      O : NATS.Options.Option;
   begin
      NATS.Options.SetWriteDeadline (O, Duration (10.0));
      Assert (True, "Set_Write_Deadline (10s)");
   end Set_Write_Deadline_Positive;

   procedure Disable_No_Responders (Test : in out AUnit.Test_Cases.Test_Case'Class) is
      pragma Unreferenced (Test);
      O : NATS.Options.Option;
   begin
      NATS.Options.DisableNoResponders (O, True);
      Assert (True, "Disable_No_Responders");
   end Disable_No_Responders;

   procedure Set_Custom_Inbox_Prefix (Test : in out AUnit.Test_Cases.Test_Case'Class) is
      pragma Unreferenced (Test);
      O : NATS.Options.Option;
   begin
      --  "my.prefix" matches the upstream nats.c testsuite positive case;
      --  a bare "_INBOX." is rejected because its trailing dot makes it an
      --  invalid subject (nats_IsSubjectValid returns false).
      NATS.Options.SetCustomInboxPrefix (O, "my.prefix");
      Assert (True, "Set_Custom_Inbox_Prefix");
   end Set_Custom_Inbox_Prefix;

   procedure Set_Message_Buffer_Padding (Test : in out AUnit.Test_Cases.Test_Case'Class) is
      pragma Unreferenced (Test);
      O : NATS.Options.Option;
   begin
      NATS.Options.SetMessageBufferPadding (O, 0);
      Assert (True, "Set_Message_Buffer_Padding");
   end Set_Message_Buffer_Padding;

   procedure Get_Impl_Non_Null (Test : in out AUnit.Test_Cases.Test_Case'Class) is
      pragma Unreferenced (Test);
      O : NATS.Options.Option;
   begin
      Assert (NATS.Options.GetImpl (O) /= null,
              "GetImpl returns a non-null C implementation");
   end Get_Impl_Non_Null;

   ---------------------------------------------------------------------------
   --  RAISE tests: negative Duration rejected by the C library
   ---------------------------------------------------------------------------
   procedure Set_Timeout_Negative_Raises (Test : in out AUnit.Test_Cases.Test_Case'Class) is
      pragma Unreferenced (Test);
      O      : NATS.Options.Option;
      Raised : Boolean := False;
   begin
      begin
         NATS.Options.SetTimeout (O, Duration (-0.5));
      exception
         when NATS.NATS_Error =>
            Raised := True;
      end;
      Assert (Raised, "Set_Timeout (-0.5s) raises NATS_Error");
   end Set_Timeout_Negative_Raises;

   procedure Set_Reconnect_Wait_Negative_Raises (Test : in out AUnit.Test_Cases.Test_Case'Class) is
      pragma Unreferenced (Test);
      O      : NATS.Options.Option;
      Raised : Boolean := False;
   begin
      begin
         NATS.Options.SetReconnectWait (O, Duration (-0.5));
      exception
         when NATS.NATS_Error =>
            Raised := True;
      end;
      Assert (Raised, "Set_Reconnect_Wait (-0.5s) raises NATS_Error");
   end Set_Reconnect_Wait_Negative_Raises;

   procedure Set_Reconnect_Jitter_Negative_Raises (Test : in out AUnit.Test_Cases.Test_Case'Class) is
      pragma Unreferenced (Test);
      O      : NATS.Options.Option;
      Raised : Boolean := False;
   begin
      begin
         NATS.Options.SetReconnectJitter (O, Duration (-0.5), Duration (-0.5));
      exception
         when NATS.NATS_Error =>
            Raised := True;
      end;
      Assert (Raised, "Set_Reconnect_Jitter (-0.5s, -0.5s) raises NATS_Error");
   end Set_Reconnect_Jitter_Negative_Raises;

   procedure Set_Flusher_Wait_Negative_Raises (Test : in out AUnit.Test_Cases.Test_Case'Class) is
      pragma Unreferenced (Test);
      O      : NATS.Options.Option;
      Raised : Boolean := False;
   begin
      begin
         NATS.Options.SetFlusherWaitMicros (O, Duration (-0.5));
      exception
         when NATS.NATS_Error =>
            Raised := True;
      end;
      Assert (Raised, "Set_Flusher_Wait_Micros (-0.5s) raises NATS_Error");
   end Set_Flusher_Wait_Negative_Raises;

   procedure Set_Write_Deadline_Negative_Raises (Test : in out AUnit.Test_Cases.Test_Case'Class) is
      pragma Unreferenced (Test);
      O      : NATS.Options.Option;
      Raised : Boolean := False;
   begin
      begin
         NATS.Options.SetWriteDeadline (O, Duration (-0.5));
      exception
         when NATS.NATS_Error =>
            Raised := True;
      end;
      Assert (Raised, "Set_Write_Deadline (-0.5s) raises NATS_Error");
   end Set_Write_Deadline_Negative_Raises;

   ---------------------------------------------------------------------------
   --  RAISE tests: credential / token-handler argument validation
   ---------------------------------------------------------------------------
   procedure Set_Token_Handler_Null_Raises (Test : in out AUnit.Test_Cases.Test_Case'Class) is
      pragma Unreferenced (Test);
      O      : NATS.Options.Option;
      Raised : Boolean := False;
   begin
      begin
         NATS.Options.SetTokenHandler (O, null);
      exception
         when NATS.NATS_Error =>
            Raised := True;
      end;
      Assert (Raised, "Set_Token_Handler (null) raises NATS_Error");
   end Set_Token_Handler_Null_Raises;

   procedure Set_User_Credentials_From_Files_Raises (Test : in out AUnit.Test_Cases.Test_Case'Class) is
      pragma Unreferenced (Test);
      O      : NATS.Options.Option;
      Raised : Boolean := False;
   begin
      begin
         NATS.Options.SetUserCredentialsFromFiles (O, "", "x");
      exception
         when NATS.NATS_Error =>
            Raised := True;
      end;
      Assert (Raised,
              "Set_User_Credentials_From_Files (empty, x) raises NATS_Error");
   end Set_User_Credentials_From_Files_Raises;

   procedure Set_NKey_From_Seed_Raises (Test : in out AUnit.Test_Cases.Test_Case'Class) is
      pragma Unreferenced (Test);
      O      : NATS.Options.Option;
      Raised : Boolean := False;
   begin
      begin
         NATS.Options.SetNKeyFromSeed (O, "pub", "");
      exception
         when NATS.NATS_Error =>
            Raised := True;
      end;
      Assert (Raised, "Set_NKey_From_Seed (pub, empty) raises NATS_Error");
   end Set_NKey_From_Seed_Raises;

   ---------------------------------------------------------------------------
   --  RAISE tests: TLS options present in the (TLS-off) C library
   --  These all return NATS_ILLEGAL_STATE, which the thick binding
   --  surfaces as NATS.Error.
   ---------------------------------------------------------------------------
   procedure Set_Secure_Raises (Test : in out AUnit.Test_Cases.Test_Case'Class) is
      pragma Unreferenced (Test);
      O      : NATS.Options.Option;
      Raised : Boolean := False;
   begin
      begin
         NATS.Options.SetSecure (O, True);
      exception
         when NATS.NATS_Error =>
            Raised := True;
      end;
      Assert (Raised, "Set_Secure (True) raises on TLS-off library");
   end Set_Secure_Raises;

   procedure TLS_Handshake_First_Raises (Test : in out AUnit.Test_Cases.Test_Case'Class) is
      pragma Unreferenced (Test);
      O      : NATS.Options.Option;
      Raised : Boolean := False;
   begin
      begin
         NATS.Options.TLSHandshakeFirst (O);
      exception
         when NATS.NATS_Error =>
            Raised := True;
      end;
      Assert (Raised, "TLS_Handshake_First raises on TLS-off library");
   end TLS_Handshake_First_Raises;

   procedure Allow_Concurrent_TLS_Handshakes_Raises (Test : in out AUnit.Test_Cases.Test_Case'Class) is
      pragma Unreferenced (Test);
      O      : NATS.Options.Option;
      Raised : Boolean := False;
   begin
      begin
         NATS.Options.AllowConcurrentTLSHandshakes (O);
      exception
         when NATS.NATS_Error =>
            Raised := True;
      end;
      Assert (Raised, "Allow_Concurrent_TLS_Handshakes raises on TLS-off library");
   end Allow_Concurrent_TLS_Handshakes_Raises;

   procedure Load_CA_Trusted_Certificates_Raises (Test : in out AUnit.Test_Cases.Test_Case'Class) is
      pragma Unreferenced (Test);
      O      : NATS.Options.Option;
      Raised : Boolean := False;
   begin
      begin
         NATS.Options.LoadCATrustedCertificates (O, "ca.pem");
      exception
         when NATS.NATS_Error =>
            Raised := True;
      end;
      Assert (Raised, "Load_CA_Trusted_Certificates raises on TLS-off library");
   end Load_CA_Trusted_Certificates_Raises;

   procedure Set_CA_Trusted_Certificates_Raises (Test : in out AUnit.Test_Cases.Test_Case'Class) is
      pragma Unreferenced (Test);
      O      : NATS.Options.Option;
      Raised : Boolean := False;
   begin
      begin
         NATS.Options.SetCATrustedCertificates (O, "PEM-DATA");
      exception
         when NATS.NATS_Error =>
            Raised := True;
      end;
      Assert (Raised, "Set_CA_Trusted_Certificates raises on TLS-off library");
   end Set_CA_Trusted_Certificates_Raises;

   procedure Load_Certificates_Chain_Raises (Test : in out AUnit.Test_Cases.Test_Case'Class) is
      pragma Unreferenced (Test);
      O      : NATS.Options.Option;
      Raised : Boolean := False;
   begin
      begin
         NATS.Options.LoadCertificatesChain (O, "cert.pem", "key.pem");
      exception
         when NATS.NATS_Error =>
            Raised := True;
      end;
      Assert (Raised, "Load_Certificates_Chain raises on TLS-off library");
   end Load_Certificates_Chain_Raises;

   procedure Set_Certificates_Chain_Raises (Test : in out AUnit.Test_Cases.Test_Case'Class) is
      pragma Unreferenced (Test);
      O      : NATS.Options.Option;
      Raised : Boolean := False;
   begin
      begin
         NATS.Options.SetCertificatesChain (O, "CERT", "KEY");
      exception
         when NATS.NATS_Error =>
            Raised := True;
      end;
      Assert (Raised, "Set_Certificates_Chain raises on TLS-off library");
   end Set_Certificates_Chain_Raises;

   procedure Set_Ciphers_Raises (Test : in out AUnit.Test_Cases.Test_Case'Class) is
      pragma Unreferenced (Test);
      O      : NATS.Options.Option;
      Raised : Boolean := False;
   begin
      begin
         NATS.Options.SetCiphers (O, "HIGH");
      exception
         when NATS.NATS_Error =>
            Raised := True;
      end;
      Assert (Raised, "Set_Ciphers raises on TLS-off library");
   end Set_Ciphers_Raises;

   procedure Set_Expected_Hostname_Raises (Test : in out AUnit.Test_Cases.Test_Case'Class) is
      pragma Unreferenced (Test);
      O      : NATS.Options.Option;
      Raised : Boolean := False;
   begin
      begin
         NATS.Options.SetExpectedHostname (O, "example.com");
      exception
         when NATS.NATS_Error =>
            Raised := True;
      end;
      Assert (Raised, "Set_Expected_Hostname raises on TLS-off library");
   end Set_Expected_Hostname_Raises;

   procedure Skip_Server_Verification_Raises (Test : in out AUnit.Test_Cases.Test_Case'Class) is
      pragma Unreferenced (Test);
      O      : NATS.Options.Option;
      Raised : Boolean := False;
   begin
      begin
         NATS.Options.SkipServerVerification (O);
      exception
         when NATS.NATS_Error =>
            Raised := True;
      end;
      Assert (Raised, "Skip_Server_Verification raises on TLS-off library");
   end Skip_Server_Verification_Raises;

   ---------------------------------------------------------------------------
   --  Register all test routines
   ---------------------------------------------------------------------------
   procedure Register_Tests (Test : in out Test_Case) is
      use AUnit.Test_Cases.Registration;
   begin
      Register_Routine (Test, Set_URL'Access, "Set_URL");
      Register_Routine (Test, Set_Servers'Access, "Set_Servers");
      Register_Routine (Test, Set_User_Info'Access, "Set_User_Info");
      Register_Routine (Test, Set_Token'Access, "Set_Token");
      Register_Routine (Test, Set_Token_Handler_Valid'Access, "Set_Token_Handler_Valid");
      Register_Routine (Test, Set_No_Randomize'Access, "Set_No_Randomize");
      Register_Routine (Test, Set_Timeout_Positive'Access, "Set_Timeout_Positive");
      Register_Routine (Test, Set_Name'Access, "Set_Name");
      Register_Routine (Test, Set_Verbose'Access, "Set_Verbose");
      Register_Routine (Test, Set_Pedantic'Access, "Set_Pedantic");
      Register_Routine (Test, Set_Ping_Interval'Access, "Set_Ping_Interval");
      Register_Routine (Test, Set_Max_Pings_Out'Access, "Set_Max_Pings_Out");
      Register_Routine (Test, Set_Ignore_Auth_Error_Abort'Access, "Set_Ignore_Auth_Error_Abort");
      Register_Routine (Test, Set_IO_Buf_Size'Access, "Set_IO_Buf_Size");
      Register_Routine (Test, Set_Allow_Reconnect'Access, "Set_Allow_Reconnect");
      Register_Routine (Test, Set_Reconnect_On_Protocol_Error'Access, "Set_Reconnect_On_Protocol_Error");
      Register_Routine (Test, Set_Max_Reconnect'Access, "Set_Max_Reconnect");
      Register_Routine (Test, Set_Reconnect_Wait_Positive'Access, "Set_Reconnect_Wait_Positive");
      Register_Routine (Test, Set_Reconnect_Jitter_Positive'Access, "Set_Reconnect_Jitter_Positive");
      Register_Routine (Test, Set_Reconnect_Buf_Size'Access, "Set_Reconnect_Buf_Size");
      Register_Routine (Test, Set_Max_Pending_Msgs'Access, "Set_Max_Pending_Msgs");
      Register_Routine (Test, Set_Max_Pending_Bytes'Access, "Set_Max_Pending_Bytes");
      Register_Routine (Test, Set_Ignore_Discovered_Servers'Access, "Set_Ignore_Discovered_Servers");
      Register_Routine (Test, Use_Global_Message_Delivery'Access, "Use_Global_Message_Delivery");
      Register_Routine (Test, IP_Resolution_Order'Access, "IP_Resolution_Order");
      Register_Routine (Test, Set_Send_Asap'Access, "Set_Send_Asap");
      Register_Routine (Test, Set_Flusher_Wait_Micros_Positive'Access, "Set_Flusher_Wait_Micros_Positive");
      Register_Routine (Test, Use_Old_Request_Style'Access, "Use_Old_Request_Style");
      Register_Routine (Test, Set_Fail_Requests_On_Disconnect'Access, "Set_Fail_Requests_On_Disconnect");
      Register_Routine (Test, Set_No_Echo'Access, "Set_No_Echo");
      Register_Routine (Test, Set_Write_Deadline_Positive'Access, "Set_Write_Deadline_Positive");
      Register_Routine (Test, Disable_No_Responders'Access, "Disable_No_Responders");
      Register_Routine (Test, Set_Custom_Inbox_Prefix'Access, "Set_Custom_Inbox_Prefix");
      Register_Routine (Test, Set_Message_Buffer_Padding'Access, "Set_Message_Buffer_Padding");
      Register_Routine (Test, Get_Impl_Non_Null'Access, "Get_Impl_Non_Null");
      Register_Routine (Test, Set_Timeout_Negative_Raises'Access, "Set_Timeout_Negative_Raises");
      Register_Routine (Test, Set_Reconnect_Wait_Negative_Raises'Access, "Set_Reconnect_Wait_Negative_Raises");
      Register_Routine (Test, Set_Reconnect_Jitter_Negative_Raises'Access, "Set_Reconnect_Jitter_Negative_Raises");
      Register_Routine (Test, Set_Flusher_Wait_Negative_Raises'Access, "Set_Flusher_Wait_Negative_Raises");
      Register_Routine (Test, Set_Write_Deadline_Negative_Raises'Access, "Set_Write_Deadline_Negative_Raises");
      Register_Routine (Test, Set_Token_Handler_Null_Raises'Access, "Set_Token_Handler_Null_Raises");
      Register_Routine (Test, Set_User_Credentials_From_Files_Raises'Access, "Set_User_Credentials_From_Files_Raises");
      Register_Routine (Test, Set_NKey_From_Seed_Raises'Access, "Set_NKey_From_Seed_Raises");
      Register_Routine (Test, Set_Secure_Raises'Access, "Set_Secure_Raises");
      Register_Routine (Test, TLS_Handshake_First_Raises'Access, "TLS_Handshake_First_Raises");
      Register_Routine (Test, Allow_Concurrent_TLS_Handshakes_Raises'Access, "Allow_Concurrent_TLS_Handshakes_Raises");
      Register_Routine (Test, Load_CA_Trusted_Certificates_Raises'Access, "Load_CA_Trusted_Certificates_Raises");
      Register_Routine (Test, Set_CA_Trusted_Certificates_Raises'Access, "Set_CA_Trusted_Certificates_Raises");
      Register_Routine (Test, Load_Certificates_Chain_Raises'Access, "Load_Certificates_Chain_Raises");
      Register_Routine (Test, Set_Certificates_Chain_Raises'Access, "Set_Certificates_Chain_Raises");
      Register_Routine (Test, Set_Ciphers_Raises'Access, "Set_Ciphers_Raises");
      Register_Routine (Test, Set_Expected_Hostname_Raises'Access, "Set_Expected_Hostname_Raises");
      Register_Routine (Test, Skip_Server_Verification_Raises'Access, "Skip_Server_Verification_Raises");
   end Register_Tests;

end NATS.Options.Tests;
