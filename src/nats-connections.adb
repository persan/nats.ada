with Ada.Unchecked_Conversion;
with Interfaces;
with Interfaces.C;
with Interfaces.C.Strings;
with NATS.Status_To_Thick;
with GNATCOLL.Locks;

package body NATS.Connections is
   use type Interfaces.C.int;
   use NATS.Low_Level.nats_nats_h;
   use Interfaces.C.Strings;

   Package_Lock : aliased GNATCOLL.Locks.Mutual_Exclusion;
   type Connection_Access is access all Connection with Storage_Size => 0;
   function As_Connection_Access is new
     Ada.Unchecked_Conversion (System.Address, Connection_Access);

   --  The C natsMsg_Create binding exposes its (const void*) data parameter
   --  as a chars_ptr; both share the same representation.
   function To_Chars is new
     Ada.Unchecked_Conversion (System.Address, chars_ptr);

   function Live (C : Connection) return Boolean
   is (C.C_Conn /= null);

   --  Bridge between the C message-handler callback and the user's Handler.
   --  The heap-allocated closure carries the user's `access Handler`; it is
   --  referenced by the library for the subscription's lifetime (bounded leak
   --  of one small record per push subscription in this pass).
   procedure Connect (C : in out Connection; Options : NATS.Options.Option) is
   begin
      C.Last := Status_To_Thick (natsConnection_Connect (C.C_Conn'Address, Options.GetImpl));
      Raise_On (C.Last);
   end Connect;

   --  Function flavor: same as above but returns the outcome (the caller
   --  observes Nats.Not_Yet_Connected for an asynchronous connect).
   function Connect
     (C : in out Connection; Options : NATS.Options.Option)
      return Status_Code
   is
   begin
      C.Last :=
        Status_To_Thick (natsConnection_Connect (C.C_Conn'Address, Options.GetImpl));
      return C.Last;
   end Connect;

   procedure Connect
     (C              : in out Connection;
      Url            : String := "nats://localhost:4222";
      Name           : String := "";
      Username       : String := "";
      Password       : String := "";
      Reconnect      : Boolean := True;
      Reconnect_Wait : Duration := 2.0;
      Max_Reconnect  : Integer := -1)
   is
      Opts   : NATS.Options.Option;
      Lock   : GNATCOLL.Locks.Scoped_Lock (Package_Lock'Access)
        with Unreferenced;
   begin
      Initialize (lockSpinCount => 0);
      C.Last := Status_To_Thick (natsOptions_Create (Opts'Address));
      Raise_On (C.Last);

      if Url = "" then
         raise NATS_Error with "No server provided";
      end if;
      Opts.SetURL (Url);

      if Name /= "" then
         Opts.SetName (Name);
      end if;

      if Username /= "" then
         Opts.SetUserInfo (Username, Password);
      end if;
      Opts.SetAllowReconnect;
      Opts.SetReconnectWait (Reconnect_Wait);

      C.Connect (Opts);
      C.Last := Ok;
   end Connect;

   function Is_Valid (C : Connection) return Boolean
   is (Live (C));

   function Connected (C : Connection) return Boolean is
      Lock : GNATCOLL.Locks.Scoped_Lock (Package_Lock'Access)
        with Unreferenced;

   begin
      if not Live (C) then
         return False;
      end if;
      return
        Boolean (natsConnection_IsClosed (C.C_Conn))
        and then Boolean (natsConnection_IsReconnecting (C.C_Conn));
   end Connected;

   function Is_Reconnecting (C : Connection) return Boolean is
      Lock : GNATCOLL.Locks.Scoped_Lock (Package_Lock'Access)
        with Unreferenced;
   begin
      if not Live (C) then
         return False;
      end if;
      return Boolean (natsConnection_IsReconnecting (C.C_Conn));
   end Is_Reconnecting;

   function Client_ID (C : Connection) return Integer is
      CID  : aliased Interfaces.Unsigned_64;
      Lock : GNATCOLL.Locks.Scoped_Lock (Package_Lock'Access)
        with Unreferenced;
   begin
      if not Live (C) then
         return -1;
      end if;

      if Status_To_Thick (natsConnection_GetClientID (C.C_Conn, CID'Access))
        = Ok
      then
         return Integer (CID);
      end if;
      return -1;
   end Client_ID;

   function Name (C : Connection) return String is
      P    : Interfaces.C.Strings.chars_ptr;
      Lock : GNATCOLL.Locks.Scoped_Lock (Package_Lock'Access)
        with Unreferenced;
   begin
      if not Live (C) then
         return "";
      end if;
      P := natsConnection_GetName (C.C_Conn);
      if P = Null_Ptr then
         return "";
      else
         return Ret : constant String := Interfaces.C.Strings.Value (P) do
            P.Free;
         end return;
      end if;
   end Name;

   function Max_Payload (C : Connection) return Integer is
   begin
      if not Live (C) then
         return 0;
      end if;
      return Integer (natsConnection_GetMaxPayload (C.C_Conn));
   end Max_Payload;

   procedure Flush (C : in out Connection) is
      Lock : GNATCOLL.Locks.Scoped_Lock (Package_Lock'Access)
        with Unreferenced;
   begin
      if not Live (C) then
         raise NATS_Error with "[Error]: not connected";
      end if;
      C.Last := Status_To_Thick (natsConnection_Flush (C.C_Conn));
      Raise_On (C.Last);
   end Flush;

   procedure Publish
     (C           : in out Connection;
      Subject     : String;
      Data        : System.Address;
      Data_Length : Natural)
   is
      subj_c : Interfaces.C.Strings.chars_ptr;
   begin
      if not Live (C) then
         raise NATS_Error with "[Error]: not connected";
      end if;
      subj_c := Interfaces.C.Strings.New_String (Subject);
      C.Last :=
        Status_To_Thick
          (natsConnection_Publish
             (C.C_Conn, subj_c, Data, Interfaces.C.int (Data_Length)));
      subj_c.Free;
      Raise_On (C.Last);
   end Publish;

   procedure Publish
     (C       : in out Connection;
      Subject : String;
      Data    : Ada.Streams.Stream_Element_Array) is
   begin
      Publish (C, Subject, Data'Address, Data'Length);
   end Publish;

   procedure Publish (C : in out Connection; Subject : String; Data : String)
   is
   begin
      Publish (C, Subject, Data'Address, Data'Length);
   end Publish;

   --  Publish a message built with `natsMsg_Create` + `natsMsgHeader_Set`
   --  (the first value of a key) / `natsMsgHeader_Add` (repeated values),
   --  sent with `natsConnection_PublishMsg` and destroyed afterwards.
   procedure Publish_Msg_With_Headers
     (C       : in out Connection;
      Subject : String;
      Data    : System.Address;
      Data_Len : Natural;
      H       : Headers.Headers)
   is
      Msg_C : NATSMsg_Access := null;
      Subj  : chars_ptr := New_String (Subject);
   begin
      if not Live (C) then
         raise NATS_Error with "[Error]: not connected";
      end if;
      C.Last :=
        Status_To_Thick
          (natsMsg_Create
             (Msg_C'Address, Subj, Null_Ptr, To_Chars (Data),
              Interfaces.C.int (Data_Len)));
      Raise_On (C.Last);
      for I in 1 .. H.Count loop
         declare
            Key_C : chars_ptr := New_String (H.Key (I));
            Val_C : chars_ptr := New_String (H.Value (I));
         begin
            C.Last :=
              Status_To_Thick (natsMsgHeader_Set (Msg_C, Key_C, Val_C));
            Val_C.Free;
            Key_C.Free;
            Raise_On (C.Last);
         end;
      end loop;
      C.Last := Status_To_Thick (natsConnection_PublishMsg (C.C_Conn, Msg_C));
      Raise_On (C.Last);
      natsMsg_Destroy (Msg_C);
      Subj.Free;
   exception
      when others =>
         if Msg_C /= null then
            natsMsg_Destroy (Msg_C);
         end if;
         Subj.Free;
         raise;
   end Publish_Msg_With_Headers;

   procedure Publish
     (C       : in out Connection;
      Subject : String;
      Data    : String;
      H       : Headers.Headers)
   is
   begin
      Publish_Msg_With_Headers
        (C, Subject, Data'Address, Data'Length, H);
   end Publish;

   procedure Publish
     (C       : in out Connection;
      Subject : String;
      Data    : Ada.Streams.Stream_Element_Array;
      H       : Headers.Headers)
   is
   begin
      Publish_Msg_With_Headers
        (C, Subject, Data'Address, Data'Length, H);
   end Publish;

   procedure Subscribe
     (C           : in out Connection;
      S           : in out Subscriptions.Subscription;
      Subject     : String;
      Queue_Group : String := "")
   is
      Sub_C   : NATSSubscription_Access;
      subj_c  : Interfaces.C.Strings.chars_ptr;
      queue_c : Interfaces.C.Strings.chars_ptr;

   begin
      if not C.Live then
         raise NATS_Error with "[Error]: not connected";
      end if;

      subj_c := Interfaces.C.Strings.New_String (Subject);
      if Queue_Group = "" then
         C.Last :=
           Status_To_Thick
             (natsConnection_SubscribeSync (Sub_C'Address, C.C_Conn, subj_c));
         S.Set (Sub_C);
      else
         queue_c := Interfaces.C.Strings.New_String (Queue_Group);
         C.Last :=
           Status_To_Thick
             (natsConnection_QueueSubscribeSync
                (Sub_C'Address, C.C_Conn, subj_c, queue_c));
         S.Set (Sub_C);
         queue_c.Free;
      end if;
      subj_c.Free;

      Raise_On (C.Last);
   end Subscribe;

   procedure MsgHandler
     (C_Connection   : access NATS.Low_Level.nats_nats_h.natsConnection;
      C_Subscription : access NATS.Low_Level.nats_nats_h.natsSubscription;
      C_Mag          : access NATS.Low_Level.nats_nats_h.natsMsg;
      Ada_Connection : System.Address)
   is
      pragma Unreferenced (C_Connection, C_Subscription);
      Connection : constant Connection_Access :=
        As_Connection_Access (Ada_Connection);
      Msg        : Messages.Message;
   begin
      Msg.Set (NATSMsg_Access (C_Mag), True);
      Connection.Handler.On_Data (Msg);
   end MsgHandler;

   procedure Subscribe
     (C           : aliased in out Connection;
      S           : in out Subscriptions.Subscription;
      Subject     : String;
      Handler     : Handler_Access;
      Queue_Group : String := "")
   is
      Sub_C   : aliased NATSSubscription_Access;
      subj_c  : Interfaces.C.Strings.chars_ptr;
      queue_c : Interfaces.C.Strings.chars_ptr;

   begin
      if not Live (C) then
         raise NATS_Error with "[Error]: not connected";
      end if;
      subj_c := Interfaces.C.Strings.New_String (Subject);
      if Queue_Group = "" then
         C.Last :=
           Status_To_Thick
             (natsConnection_Subscribe
                (Sub_C'Address,
                 C.C_Conn,
                 subj_c,
                 MsgHandler'Access,
                 C'Address));
      else
         queue_c := Interfaces.C.Strings.New_String (Queue_Group);
         C.Last :=
           Status_To_Thick
             (natsConnection_QueueSubscribe
                (Sub_C'Address,
                 C.C_Conn,
                 subj_c,
                 queue_c,
                 MsgHandler'Access,
                 C'Address));
         queue_c.Free;
      end if;
      C.Handler := Handler;
      subj_c.Free;
      S.Set (Sub_C);
   end Subscribe;

   --  The timeout variant: the C library invokes the same callback with a
   --  NULL message when the subscription times out; dispatch that to
   --  Handler.On_Error (Timeout) instead of dereferencing a null message.
   procedure MsgHandler_Timeout
     (C_Connection   : access NATS.Low_Level.nats_nats_h.natsConnection;
      C_Subscription : access NATS.Low_Level.nats_nats_h.natsSubscription;
      C_Mag          : access NATS.Low_Level.nats_nats_h.natsMsg;
      Ada_Connection : System.Address)
   is
      pragma Unreferenced (C_Connection, C_Subscription);
      Connection : constant Connection_Access :=
        As_Connection_Access (Ada_Connection);
      Msg        : Messages.Message;
   begin
      if C_Mag = null then
         Connection.Handler.On_Error
           (Timeout, "subscription timed out");
      else
         Msg.Set (NATSMsg_Access (C_Mag), True);
         Connection.Handler.On_Data (Msg);
      end if;
   end MsgHandler_Timeout;

   procedure Subscribe
     (C           : aliased in out Connection;
      S           : in out Subscriptions.Subscription;
      Subject     : String;
      Handler     : Handler_Access;
      Timeout     : Duration;
      Queue_Group : String := "")
   is
      Sub_C   : aliased NATSSubscription_Access;
      subj_c  : Interfaces.C.Strings.chars_ptr;
      queue_c : Interfaces.C.Strings.chars_ptr;

   begin
      if not Live (C) then
         raise NATS_Error with "[Error]: not connected";
      end if;
      subj_c := Interfaces.C.Strings.New_String (Subject);
      if Queue_Group = "" then
         C.Last :=
           Status_To_Thick
             (natsConnection_SubscribeTimeout
                (Sub_C'Address,
                 C.C_Conn,
                 subj_c,
                 To_MS (Timeout),
                 MsgHandler_Timeout'Access,
                 C'Address));
      else
         queue_c := Interfaces.C.Strings.New_String (Queue_Group);
         C.Last :=
           Status_To_Thick
             (natsConnection_QueueSubscribeTimeout
                (Sub_C'Address,
                 C.C_Conn,
                 subj_c,
                 queue_c,
                 To_MS (Timeout),
                 MsgHandler_Timeout'Access,
                 C'Address));
         queue_c.Free;
      end if;
      C.Handler := Handler;
      subj_c.Free;
      S.Set (Sub_C);
      Raise_On (C.Last);
   end Subscribe;

   function Request
     (C           : in out Connection;
      Subject     : String;
      Data        : System.Address;
      Data_Length : Natural;
      Timeout     : Duration;
      Reply       : out Messages.Message) return NATS.Status_Code
   is
      Reply_C : aliased NATSMsg_Access;
      subj_c  : Interfaces.C.Strings.chars_ptr;
   begin
      if not Live (C) then
         Reply.Clear;
         return Error;
      end if;
      subj_c := Interfaces.C.Strings.New_String (Subject);
      C.Last :=
        Status_To_Thick
          (natsConnection_Request
             (Reply_C'Address,
              C.C_Conn,
              subj_c,
              Data,
              Interfaces.C.int (Data_Length),
              To_MS (Timeout)));
      subj_c.Free;
      if C.Last = Ok then
         Reply.Set (Reply_C, True);
      end if;
      return C.Last;
   end Request;

   function Request
     (C       : in out Connection;
      Subject : String;
      Data    : Ada.Streams.Stream_Element_Array;
      Timeout : Duration;
      Reply   : out Messages.Message) return NATS.Status_Code
   is (Request (C, Subject, Data'Address, Data'Length, Timeout, Reply));

   function Request
     (C       : in out Connection;
      Subject : String;
      Data    : String;
      Timeout : Duration;
      Reply   : out Messages.Message) return NATS.Status_Code
   is (Request (C, Subject, Data'Address, Data'Length, Timeout, Reply));

   procedure Request
     (C           : in out Connection;
      Subject     : String;
      Data        : System.Address;
      Data_Length : Natural;
      Timeout     : Duration;
      Reply       : out Messages.Message) is
   begin
      Raise_On (Request (C, Subject, Data, Data_Length, Timeout, Reply));
   end Request;

   procedure Request
     (C       : in out Connection;
      Subject : String;
      Data    : Ada.Streams.Stream_Element_Array;
      Timeout : Duration;
      Reply   : out Messages.Message) is
   begin
      Raise_On (Request (C, Subject, Data, Timeout, Reply));
   end Request;

   procedure Request
     (C       : in out Connection;
      Subject : String;
      Data    : String;
      Timeout : Duration;
      Reply   : out Messages.Message) is
   begin
      Raise_On (Request (C, Subject, Data, Timeout, Reply));
   end Request;

   function PublishRequest
     (C         : in out Connection;
      Subject   : String;
      Data      : Ada.Streams.Stream_Element_Array;
      Reply_Sub : out Subscriptions.Subscription) return NATS.Status_Code
   is
      Sub_C   : aliased NATSSubscription_Access;
      subj_c  : Interfaces.C.Strings.chars_ptr;
      inbox_c : Interfaces.C.Strings.chars_ptr;
   begin
      if not Live (C) then
         return Error;
      end if;

      --  1. Create the inbox.
      C.Last := Status_To_Thick (natsInbox_Create (inbox_c'Address));
      if C.Last /= Ok then
         Reply_Sub.Clear;
         return C.Last;
      end if;

      --  2. Subscribe to the inbox BEFORE publishing, so a fast reply is not
      --     lost.
      C.Last :=
        Status_To_Thick
          (natsConnection_SubscribeSync (Sub_C'Address, C.C_Conn, inbox_c));
      if C.Last /= Ok then
         Reply_Sub.Clear;
         return C.Last;
      end if;

      --  3. Publish the request, expecting the reply on the inbox.
      subj_c := Interfaces.C.Strings.New_String (Subject);
      C.Last :=
        Status_To_Thick
          (natsConnection_PublishRequest
             (C.C_Conn,
              subj_c,
              inbox_c,
              Data'Address,
              Interfaces.C.int (Data'Length)));
      subj_c.Free;
      Reply_Sub.Set (Sub_C);
      return C.Last;
   end PublishRequest;

   procedure PublishRequest
     (C         : in out Connection;
      Subject   : String;
      Data      : Ada.Streams.Stream_Element_Array;
      Reply_Sub : out Subscriptions.Subscription) is
   begin
      Raise_On (PublishRequest (C, Subject, Data, Reply_Sub));
   end PublishRequest;

   procedure Reply (C : in out Connection; To : String; Data : String) is
   begin
      Publish (C, To, Data);
   end Reply;

   procedure Reply
     (C    : in out Connection;
      To   : String;
      Data : Ada.Streams.Stream_Element_Array) is
   begin
      Publish (C, To, Data);
   end Reply;

   procedure Disconnect (C : in out Connection) is
      Lock : GNATCOLL.Locks.Scoped_Lock (Package_Lock'Access)
        with Unreferenced;
   begin
      if not Live (C) then
         return;
      end if;
      natsConnection_Close (C.C_Conn);
   end Disconnect;

   function Last_Status (C : Connection) return NATS.Status_Code
   is (C.Last);

   --  The URL of the server this connection is established with.
   function Connected_URL (C : Connection) return String is
      Buffer : aliased String (1 .. 256) := (others => Character'Val (0));
      function As_Chars is new
        Ada.Unchecked_Conversion (System.Address, chars_ptr);
      Lock : GNATCOLL.Locks.Scoped_Lock (Package_Lock'Access)
        with Unreferenced;
      St : Status_Code;
   begin
      if not Live (C) then
         return "";
      end if;
      St :=
        Status_To_Thick
          (natsConnection_GetConnectedUrl
             (C.C_Conn, As_Chars (Buffer'Address), Interfaces.C.size_t (Buffer'Length - 1)));
      if St /= Ok then
         return "";
      end if;
      return As_Chars (Buffer'Address).Value;
   end Connected_URL;

   --  The last I/O or protocol error on this connection.
   function Last_Error (C : Connection) return String is
      Buffer : aliased String (1 .. 1024) := (others => Character'Val (0));
      function As_Chars is new
        Ada.Unchecked_Conversion (System.Address, chars_ptr);
      Lock : GNATCOLL.Locks.Scoped_Lock (Package_Lock'Access)
        with Unreferenced;
      St : Status_Code;
   begin
      if not Live (C) then
         return "";
      end if;
      St :=
        Status_To_Thick
          (natsConnection_ReadLastError
             (C.C_Conn, As_Chars (Buffer'Address), Interfaces.C.size_t (Buffer'Length - 1)));
      if St /= Ok then
         return "";
      end if;
      return As_Chars (Buffer'Address).Value;
   end Last_Error;

   overriding
   procedure Finalize (C : in out Connection) is
      Lock : GNATCOLL.Locks.Scoped_Lock (Package_Lock'Access)
        with Unreferenced;
   begin
      if C.C_Conn /= null then
         --          C.Disconnect;
         natsConnection_Destroy (C.C_Conn);
      end if;
      C.C_Conn := null;
      C.Last := Ok;
   end Finalize;

end NATS.Connections;
