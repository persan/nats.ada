with NATS.Low_Level.nats_nats_h;
with Interfaces.C.Strings;
with GNAT.Strings;
with NATS.Low_Level.nats_nats_h;
with NATS.Low_Level.nats_status_h;
with Interfaces.C.Strings; use Interfaces.C.Strings;
with Nats.Status_To_Thick;
package body Nats is
   use Low_Level.nats_nats_h;
   use Low_Level.Nats_Status_H;
   use Interfaces;
   ----------------
   -- GetVersion --
   ----------------

   function Get_Version return String is
   begin
      return Nats_GetVersion.Value;
   end Get_Version;

   ----------------
   -- GetVersion --
   ----------------

   function Get_Version_Number return Long_Integer is
   begin
      return Long_Integer (Nats_GetVersionNumber);
   end Get_Version_Number;

   Status_Code_2_NatsStatus_Maping :
     constant array (Status_Code) of Low_Level.nats_status_h.natsStatus :=
       (Ok                         => NATS_OK,
        Error                      => NATS_ERR,
        Protocol_Error             => NATS_PROTOCOL_ERROR,
        Io_Error                   => NATS_IO_ERROR,
        Line_Too_Long              => NATS_LINE_TOO_LONG,
        Connection_Closed          => NATS_CONNECTION_CLOSED,
        No_Server                  => NATS_NO_SERVER,
        Stale_Connection           => NATS_STALE_CONNECTION,
        Secure_Connection_Wanted   => NATS_SECURE_CONNECTION_WANTED,
        Secure_Connection_Required => NATS_SECURE_CONNECTION_REQUIRED,
        Connection_Disconnected    => NATS_CONNECTION_DISCONNECTED,
        Connection_Auth_Failed     => NATS_CONNECTION_AUTH_FAILED,
        Not_Permitted              => NATS_NOT_PERMITTED,
        Not_Found                  => NATS_NOT_FOUND,
        Address_Missing            => NATS_ADDRESS_MISSING,
        Invalid_Subject            => NATS_INVALID_SUBJECT,
        Invalid_Arg                => NATS_INVALID_ARG,
        Invalid_Subscription       => NATS_INVALID_SUBSCRIPTION,
        Invalid_Timeout            => NATS_INVALID_TIMEOUT,
        Illegal_State              => NATS_ILLEGAL_STATE,
        Slow_Consumer              => NATS_SLOW_CONSUMER,
        Max_Payload                => NATS_MAX_PAYLOAD,
        Max_Delivered_Msgs         => NATS_MAX_DELIVERED_MSGS,
        Insufficient_Buffer        => NATS_INSUFFICIENT_BUFFER,
        No_Memory                  => NATS_NO_MEMORY,
        Sys_Error                  => NATS_SYS_ERROR,
        Timeout                    => NATS_TIMEOUT,
        Failed_To_Initialize       => NATS_FAILED_TO_INITIALIZE,
        Not_Initialized            => NATS_NOT_INITIALIZED,
        Ssl_Error                  => NATS_SSL_ERROR,
        No_Server_Support          => NATS_NO_SERVER_SUPPORT,
        Not_Yet_Connected          => NATS_NOT_YET_CONNECTED,
        Draining                   => NATS_DRAINING,
        Invalid_Queue_Name         => NATS_INVALID_QUEUE_NAME,
        No_Responders              => NATS_NO_RESPONDERS,
        Mismatch                   => NATS_MISMATCH,
        Missed_Heartbeat           => NATS_MISSED_HEARTBEAT,
        Limit_Reached              => NATS_LIMIT_REACHED,
        Pin_Id_Mismatch            => NATS_PIN_ID_MISMATCH,
        Invalid_Config             => NATS_INVALID_CONFIG,
        Max_Status_Value           => NATS_MAX_STATUS_VALUE);
   ----------------
   -- Description --
   ----------------

   function Description (C : Status_Code) return String is
      P :  Interfaces.C.Strings.chars_ptr :=
        Low_Level.nats_nats_h.natsStatus_GetText
          (Status_Code_2_NatsStatus_Maping (C));
      Ret : constant String :=
        (if
            P = Interfaces.C.Strings.Null_Ptr
         then
              "(no description for " & C'Image & ")"
         else
              P.Value);
   begin
      P.Free;
      return Ret;
   end Description;

   ----------
   -- Image --
   ----------

   procedure Put_Image
     (S : in out Ada.Strings.Text_Buffers.Root_Buffer_Type'Class;
      C : Status_Code) is
   begin
      case C is
         when Ok                         =>
            S.Put ("Ok");

         when Error                      =>
            S.Put ("Error");

         when Protocol_Error             =>
            S.Put ("Protocol_Error");

         when Io_Error                   =>
            S.Put ("Io_Error");

         when Line_Too_Long              =>
            S.Put ("Line_Too_Long");

         when Connection_Closed          =>
            S.Put ("Connection_Closed");

         when No_Server                  =>
            S.Put ("No_Server");

         when Stale_Connection           =>
            S.Put ("Stale_Connection");

         when Secure_Connection_Wanted   =>
            S.Put ("Secure_Connection_Wanted");

         when Secure_Connection_Required =>
            S.Put ("Secure_Connection_Required");

         when Connection_Disconnected    =>
            S.Put ("Connection_Disconnected");

         when Connection_Auth_Failed     =>
            S.Put ("Connection_Auth_Failed");

         when Not_Permitted              =>
            S.Put ("Not_Permitted");

         when Not_Found                  =>
            S.Put ("Not_Found");

         when Address_Missing            =>
            S.Put ("Address_Missing");

         when Invalid_Subject            =>
            S.Put ("Invalid_Subject");

         when Invalid_Arg                =>
            S.Put ("Invalid_Arg");

         when Invalid_Subscription       =>
            S.Put ("Invalid_Subscription");

         when Invalid_Timeout            =>
            S.Put ("Invalid_Timeout");

         when Illegal_State              =>
            S.Put ("Illegal_State");

         when Slow_Consumer              =>
            S.Put ("Slow_Consumer");

         when Max_Payload                =>
            S.Put ("Max_Payload");

         when Max_Delivered_Msgs         =>
            S.Put ("Max_Delivered_Msgs");

         when Insufficient_Buffer        =>
            S.Put ("Insufficient_Buffer");

         when No_Memory                  =>
            S.Put ("No_Memory");

         when Sys_Error                  =>
            S.Put ("Sys_Error");

         when Timeout                    =>
            S.Put ("Timeout");

         when Failed_To_Initialize       =>
            S.Put ("Failed_To_Initialize");

         when Not_Initialized            =>
            S.Put ("Not_Initialized");

         when Ssl_Error                  =>
            S.Put ("Ssl_Error");

         when No_Server_Support          =>
            S.Put ("No_Server_Support");

         when Not_Yet_Connected          =>
            S.Put ("Not_Yet_Connected");

         when Draining                   =>
            S.Put ("Draining");

         when Invalid_Queue_Name         =>
            S.Put ("Invalid_Queue_Name");

         when No_Responders              =>
            S.Put ("No_Responders");

         when Mismatch                   =>
            S.Put ("Mismatch");

         when Missed_Heartbeat           =>
            S.Put ("Missed_Heartbeat");

         when Limit_Reached              =>
            S.Put ("Limit_Reached");

         when Pin_Id_Mismatch            =>
            S.Put ("Pin_Id_Mismatch");

         when Invalid_Config             =>
            S.Put ("Invalid_Config");

         when Max_Status_Value           =>
            S.Put ("Max_Status_Value");
      end case;
   end Put_Image;



   procedure Raise_On (Code : Status_Code) is
   begin
      if Code /= OK then
         raise Nats_Error
           with "[" & Code'Image
           & "]: " & Code.Description;
      end if;
   end Raise_On;

      function To_MS (D : Duration) return Interfaces.Integer_64 is
   begin
      if D < 0.0 then
         return -1;
      else
         return Interfaces.Integer_64 (D * 1000.0);
      end if;
   end To_MS;
   Library_Initialized : Boolean := False;
   procedure Initialize (lockSpinCount : natural) is
   begin
      if not Library_Initialized then
         Raise_On (Status_To_Thick (nats_Open (0)));
         Library_Initialized := True;
      end if;


   end;
end Nats;
