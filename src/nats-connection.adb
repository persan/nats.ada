--  Nats.Connection body -- C interop for the connection + options + callbacks.
with Ada.Unchecked_Conversion;
with Interfaces;
with Interfaces.C;
with Interfaces.C.Strings;
with Interfaces.C.Extensions;
with Nats.Messages;
with Nats.Subscriptions;
with Nats.Status_To_Thick;
with NATS.Low_Level.nats_nats_h;
with NATS.Low_Level.nats_status_h;

package body Nats.Connection is
   use type Interfaces.C.int;
   use NATS.Low_Level.Nats_Nats_H;
   use Interfaces.C.Extensions;
   use Interfaces.C.Strings;

   type Connetion_Access is access all Connection with Storage_Size => 0;
   function As_Connetion_Access is new
     Ada.Unchecked_Conversion (System.Address, Connetion_Access);
   procedure C_Free (Ptr : System.Address)
   with Import => True, Convention => C, External_Name => "free";

   function Live (C : Connection) return Boolean
   is (C.C_Conn /= null);

   --  Bridge between the C message-handler callback and the user's Handler.
   --  The heap-allocated closure carries the user's `access Handler`; it is
   --  referenced by the library for the subscription's lifetime (bounded leak
   --  of one small record per push subscription in this pass).
   type Handler_Closure is record
      H : Handler_Access;
   end record;

   type Handler_Closure_Access is access all Handler_Closure;
   function As_Handler_Closure_Access is new
     Ada.Unchecked_Conversion (System.Address, Handler_Closure_Access);

   procedure Msg_Stub
     (NC      : access natsConnection;
      Sub     : access natsSubscription;
      Msg     : access natsMsg;
      Closure : System.Address)
   is
      Cl : constant Handler_Closure_Access :=
        As_Handler_Closure_Access (Closure);
      M  : Messages.Message;
   begin
      if Cl /= null and then Cl.H /= null then
         if Msg = null then
            Cl.H.On_Error
              (Connection_Disconnected,
               "message handler invoked with NULL (timeout or error)");
         else
            Cl.H.On_Data (M);
         end if;
      end if;
   end Msg_Stub;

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
      Opts   : aliased access natsOptions;
      Conn   : aliased NatsConnection_Access;
      URL_C  : Interfaces.C.Strings.chars_ptr;
      Name_C : Interfaces.C.Strings.chars_ptr;
      User_C : Interfaces.C.Strings.chars_ptr;
      Pass_C : Interfaces.C.Strings.chars_ptr;
   begin
      Initialize (LockSpinCount => 0);
      C.Last := Status_To_Thick (natsOptions_Create (Opts'Address));
      Raise_On (C.Last);

      URL_C := Interfaces.C.Strings.New_String (Url);
      C.Last := Status_To_Thick (NatsOptions_SetURL (Opts, URL_C));
      URL_C.Free;

      if Name /= "" then
         Name_C := Interfaces.C.Strings.New_String (Name);
         C.Last := Status_To_Thick (natsOptions_SetName (Opts, Name_C));
         Name_C.free;
         Raise_On (C.Last);
      end if;

      if Username /= "" then
         User_C := Interfaces.C.Strings.New_String (Username);
         Pass_C := Interfaces.C.Strings.New_String (Password);
         C.Last := Status_To_Thick (natsOptions_SetUserInfo (Opts, User_C, Pass_C));
         User_C.Free;
         Pass_C.Free;
         Raise_On (C.Last);

      end if;

      C.Last :=
        Status_To_Thick (NatsOptions_SetAllowReconnect (Opts, Bool (Reconnect)));
      Raise_On (C.Last);
      C.Last :=
        Status_To_Thick (natsOptions_SetReconnectWait (Opts, To_MS (Reconnect_Wait)));
      Raise_On (C.Last);
      C.Last :=
        Status_To_Thick
          (natsOptions_SetMaxReconnect
             (Opts, Interfaces.C.int (Max_Reconnect)));
      Raise_On (C.Last);

      C.Last := Status_To_Thick (NatsConnection_Connect (Conn'Address, Opts));
      Raise_On (C.Last);
      C.C_Conn := Conn;
      C.Last := Ok;
   end Connect;

   function Is_Valid (C : Connection) return Boolean
   is (Live (C));

   function Connected (C : Connection) return Boolean is
   begin
      if not Live (C) then
         return False;
      end if;
      return
        Boolean (natsConnection_IsClosed (C.C_Conn))
        and then Boolean (natsConnection_IsReconnecting (C.C_Conn));
   end Connected;

   function Is_Reconnecting (C : Connection) return Boolean is
   begin
      if not Live (C) then
         return False;
      end if;
      return Boolean (NatsConnection_IsReconnecting (C.C_Conn));
   end Is_Reconnecting;

   function Client_ID (C : Connection) return Integer is
      CID : aliased Interfaces.Unsigned_64;
      St  : Status_Code;
   begin
      if not Live (C) then
         return -1;
      end if;

      if Status_To_Thick (NatsConnection_GetClientID (C.C_Conn, CID'Access)) = OK then
         return Integer (CID);
      end if;
      return -1;
   end Client_ID;

   function Name (C : Connection) return String is
      P : Interfaces.C.Strings.chars_ptr;
   begin
      if not Live (C) then
         return "";
      end if;
      P := natsConnection_GetName (C.C_Conn);
      if P = Null_Ptr then
         return "";
      else
         return Ret : STring := Interfaces.C.Strings.Value (P) do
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
   begin
      if not Live (C) then
         raise Nats_Error with "[Error]: not connected";
      end if;
      C.Last :=
        Status_To_Thick (natsConnection_Flush (C.C_Conn));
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
         raise Nats_Error with "[Error]: not connected";
      end if;
      subj_c := Interfaces.C.Strings.New_String (Subject);
      C.Last :=
        Status_To_Thick
          (NatsConnection_Publish
             (C.C_Conn, subj_c, Data, Interfaces.C.int (Data_Length)));
      Subj_C.free;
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

   function Subscribe
     (C : in out Connection; Subject : String; Queue_Group : String := "")
      return Subscriptions.Subscription
   is
      Sub_C   : aliased access natsSubscription;
      subj_c  : Interfaces.C.Strings.chars_ptr;
      queue_c : Interfaces.C.Strings.chars_ptr;

   begin
      return Result : Subscriptions.Subscription do
         if not Live (C) then
            raise Nats_Error with "[Error]: not connected";
         end if;

         subj_c := Interfaces.C.Strings.New_String (Subject);
         if Queue_Group = "" then
            C.Last :=
              Status_To_Thick
                (NatsConnection_SubscribeSync
                   (Sub_C'Address, C.C_Conn, subj_c));
         else
            queue_c := Interfaces.C.Strings.New_String (Queue_Group);
            C.Last :=
              Status_To_Thick
                (natsConnection_QueueSubscribeSync
                   (Sub_C'Address, C.C_Conn, subj_c, queue_c));
            Queue_C.Free;
         end if;
         Subj_C.Free;

         Raise_On (C.Last);
      end return;
   end Subscribe;

   procedure MsgHandler
     (C_Connection : access Nats.Low_Level.Nats_Nats_H.natsConnection;
      C_Subscription : access Nats.Low_Level.Nats_Nats_H.natsSubscription;
      C_Mag : access Nats.Low_Level.Nats_Nats_H.natsMsg;
      Ada_Connection : System.Address) is
      Connection : Connetion_Access := As_Connetion_Access (Ada_Connection);
   begin
      -- Connection.Handler.On_Data (Msg : Messages.Message)
      null;
   end;

   function Subscribe
     (C           : in out Connection;
      Subject     : String;
      Handler     : Handler_Access;
      Queue_Group : String := "") return Subscriptions.Subscription
   is
      Sub_C   : aliased NatsSubscription_Access;
      subj_c  : Interfaces.C.Strings.chars_ptr;
      queue_c : Interfaces.C.Strings.chars_ptr;

   begin
      return Result : Subscriptions.Subscription do
         if not Live (C) then
            raise Nats_Error with "[Error]: not connected";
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
            Queue_C.Free;
         end if;
         Subj_C.Free;
         Result.Set (Sub_C);
      end return;
   end Subscribe;

   function Request
     (C           : in out Connection;
      Subject     : String;
      Data        : System.Address;
      Data_Length : Natural;
      Timeout     : Duration;
      Reply       : out Messages.Message) return Nats.Status_Code
   is
      Reply_C : aliased natsMsg_Access;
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
      Subj_C.Free;
      if C.Last = OK then
         Reply.Set (Reply_C, True);
      end if;
      return C.Last;
   end Request;

   function Request
     (C       : in out Connection;
      Subject : String;
      Data    : Ada.Streams.Stream_Element_Array;
      Timeout : Duration;
      Reply   : out Messages.Message) return Nats.Status_Code
   is (Request (C, Subject, Data'Address, Data'Length, Timeout, Reply));

   function Request
     (C       : in out Connection;
      Subject : String;
      Data    : String;
      Timeout : Duration;
      Reply   : out Messages.Message) return Nats.Status_Code
   is (Request (C, Subject, Data'Address, Data'Length, Timeout, Reply));

   procedure Request
     (C           : in out Connection;
      Subject     : String;
      Data        : System.Address;
      Data_Length : Natural;
      Timeout     : Duration;
      Reply       : out Messages.Message)
   is
      Code : constant Nats.Status_Code :=
        Request (C, Subject, Data, Data_Length, Timeout, Reply);
   begin
      Raise_On (Code);
   end Request;

   procedure Request
     (C       : in out Connection;
      Subject : String;
      Data    : Ada.Streams.Stream_Element_Array;
      Timeout : Duration;
      Reply   : out Messages.Message)
   is
      Code : constant Nats.Status_Code :=
        Request (C, Subject, Data, Timeout, Reply);
   begin
      Raise_On (Code);
   end Request;

   procedure Request
     (C       : in out Connection;
      Subject : String;
      Data    : String;
      Timeout : Duration;
      Reply   : out Messages.Message)
   is
      Code : constant Nats.Status_Code :=
        Request (C, Subject, Data, Timeout, Reply);
   begin
      Raise_On (Code);
   end Request;

   function PublishRequest
     (C         : in out Connection;
      Subject   : String;
      Data      : Ada.Streams.Stream_Element_Array;
      Reply_Sub : out Subscriptions.Subscription) return Nats.Status_Code
   is
      Inbox   : aliased System.Address;
      Sub_C   : aliased NatsSubscription_Access;
      subj_c  : Interfaces.C.Strings.chars_ptr;
      inbox_c : Interfaces.C.Strings.chars_ptr;
   begin
      if not Live (C) then
         return Error;
      end if;

      --  1. Create the inbox.
      C.Last := Status_To_Thick (natsInbox_Create (inbox_c'Address));
      if C.Last /= OK then
         Reply_Sub.Clear;
         return C.Last;
      end if;

      --  2. Subscribe to the inbox BEFORE publishing, so a fast reply is not
      --     lost.
      C.Last :=
        Status_To_Thick (natsConnection_SubscribeSync (Sub_C'Address, C.C_Conn, inbox_c));
      if C.Last /= OK then
         Reply_Sub.clear;
         return C.Last;
      end if;

      --  3. Publish the request, expecting the reply on the inbox.
      subj_c := Interfaces.C.Strings.New_String (Subject);
      C.Last :=
        Status_To_Thick
          (NatsConnection_PublishRequest
             (C.C_Conn,
              subj_c,
              inbox_c,
              Data'Address,
              Interfaces.C.int (Data'Length)));
      Subj_C.Free;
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
   begin
      if not Live (C) then
         return;
      end if;
      NatsConnection_Close (C.C_Conn);
   end Disconnect;

   function Last_Status (C : Connection) return Nats.Status_Code
   is (C.Last);

   overriding
   procedure Finalize (C : in out Connection) is
   begin
      if C.C_Conn /= null then
         NatsConnection_Destroy (C.C_Conn);
      end if;
      C.C_Conn := null;
      C.Last := Ok;
   end Finalize;

end Nats.Connection;
