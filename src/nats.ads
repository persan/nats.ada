--  Nats -- umbrella for the thick (high-level) NATS bindings.
--
--  The public surface lives in the child packages (one per C class, plus a
--  generic codec):
--     Nats.Connection     connect / publish / subscribe / request / reply
--     Nats.Subscription   pull + push subscriptions (Next_Msg, Unsubscribe, ...)
--     Nats.Message        a received message (subject, reply-to, payload, headers)
--     Nats.Headers        message headers (key/value pairs)
--     Nats.Status         status codes + text
--     Nats.Typed_Data     generic typed publish / request
--
--  Every raising operation in the thick layer raises `Nats.Error`, whose
--  message is "[<Status_Code>]: <description>".
wIth Ada.Strings.Text_Buffers;
limited private  with Nats.Low_Level.Nats_Nats_H;
prIvate with Interfaces;

package Nats is

   --  The single exception for the thick layer (design branch 3).
   NATS_Error : exception;

   --  Version of the NATS C library these bindings were generated against.
   --  Get_Version / Get_Version_Number report the RUNTIME library's values.
   Version       : constant String := "3.15.0";
   VersionNumber : constant := 16#03_0F_00#;

   function Get_Version return String;
   function Get_Version_Number return Long_Integer;

   type Status_Code is
     (Ok,
      Error,
      Protocol_Error,
      Io_Error,
      Line_Too_Long,
      Connection_Closed,
      No_Server,
      Stale_Connection,
      Secure_Connection_Wanted,
      Secure_Connection_Required,
      Connection_Disconnected,
      Connection_Auth_Failed,
      Not_Permitted,
      Not_Found,
      Address_Missing,
      Invalid_Subject,
      Invalid_Arg,
      Invalid_Subscription,
      Invalid_Timeout,
      Illegal_State,
      Slow_Consumer,
      Max_Payload,
      Max_Delivered_Msgs,
      Insufficient_Buffer,
      No_Memory,
      Sys_Error,
      Timeout,
      Failed_To_Initialize,
      Not_Initialized,
      Ssl_Error,
      No_Server_Support,
      Not_Yet_Connected,
      Draining,
      Invalid_Queue_Name,
      No_Responders,
      Mismatch,
      Missed_Heartbeat,
      Limit_Reached,
      Pin_Id_Mismatch,
      Invalid_Config,
      Max_Status_Value)
     with Put_Image => Put_Image;

   procedure Put_Image
     (S : in out Ada.Strings.Text_Buffers.Root_Buffer_Type'Class;
      C : Status_Code);

   --  The NATS-supplied description for the code (wraps natsStatus_GetText).
   function Description (C : Status_Code) return String;

   --  True when the code indicates a successful outcome.


   procedure Initialize (lockSpinCount : natural);



   type natsMsg_Access is private;
   type NatsSubscription_Access is private;
   type NatsConnection_Access is private;
   type natsHeader_Access is private;

private
   type natsMsg_Access is access all Nats.Low_Level.Nats_Nats_H.uu_NatsMsg
     with Storage_Size => 0;
   type NatsConnection_Access is
     access all Nats.Low_Level.Nats_Nats_H.uu_NatsConnection
       with Storage_Size => 0;
   type NatsSubscription_Access is
     access all Low_Level.Nats_Nats_H.uu_NatsSubscription
       with Storage_Size => 0;
   type NatsHeader_Access is
     access all Low_Level.Nats_Nats_H.Uu_NatsHeader
       with Storage_Size => 0;

   function To_MS (D : Duration) return Interfaces.Integer_64;
   procedure Raise_On (Code : Status_Code);

end Nats;
