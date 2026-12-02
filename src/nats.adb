with GNAT.Threads;
with Interfaces.C.Extensions;
with NATS.Low_Level.nats_nats_h;
with Interfaces.C.Strings;
with NATS.Low_Level.nats_status_h;
use Interfaces.C.Strings;
with NATS.Status_To_Thick;
with System;

package body NATS is
   use Low_Level.nats_nats_h;
   use Low_Level.nats_status_h;
   use Interfaces;
   ----------------
   -- GetVersion --
   ----------------

   function Get_Version return String is
   begin
      return nats_GetVersion.Value;
   end Get_Version;

   ----------------
   -- GetVersion --
   ----------------

   function Get_Version_Number return Long_Integer is
   begin
      return Long_Integer (nats_GetVersionNumber);
   end Get_Version_Number;

   Status_Code_2_NatsStatus_Maping :
     constant array (Status_Code) of Low_Level.nats_status_h.natsStatus :=
       [Ok                         => NATS_OK,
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
        Max_Status_Value           => NATS_MAX_STATUS_VALUE];
   ----------------
   -- Description --
   ----------------

   function Description (C : Status_Code) return String is
      P   : constant Interfaces.C.Strings.chars_ptr :=
        Low_Level.nats_nats_h.natsStatus_GetText
          (Status_Code_2_NatsStatus_Maping (C));
      Ret : constant String :=
        (if P = Interfaces.C.Strings.Null_Ptr
         then "(no description for " & C'Image & ")"
         else P.Value);
   begin
      return Ret;
   end Description;

   procedure Raise_On (Code : Status_Code) is
   begin
      if Code /= Ok then
         raise NATS_Error with "[" & Code'Image & "]: " & Code.Description;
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
   function To_US (D : Duration) return Interfaces.Integer_64 is
   begin
      if D < 0.0 then
         return -1;
      else
         return Interfaces.Integer_64 (D * 1_000_000.0);
      end if;
   end To_US;
   Library_Initialized : Boolean := False;

   procedure ThreadStartedHandler (Closure : System.Address)
   with Convention => C;
   procedure ThreadStartedHandler (Closure : System.Address) is
      pragma Unreferenced (Closure);
      Dummy : System.Address;
   begin
      Dummy := GNAT.Threads.Register_Thread;
   end ThreadStartedHandler;

   procedure Initialize (lockSpinCount : Natural) is
      Conf : aliased natsClientConfig;
      use Interfaces.C.Extensions;

   begin
      if not Library_Initialized then
         Conf :=
           (DefaultWriteDeadline        => 100,
            LockSpinCount               =>
              Interfaces.Integer_64 (lockSpinCount),
            DefaultToThreadPool         => bool (True),
            ThreadPoolMax               => 10,
            DefaultRepliesToThreadPool  => bool (False),
            UseSeparatePoolForReplies   => bool (True),
            ReplyThreadPoolMax          => 10,
            ThreadStartedHandler        => ThreadStartedHandler'Access,
            ThreadStartedHandlerClosure => System.Null_Address);
         Raise_On (Status_To_Thick (nats_OpenWithConfig (Conf'Access)));
         Library_Initialized := True;
      end if;
   end Initialize;

end NATS;
