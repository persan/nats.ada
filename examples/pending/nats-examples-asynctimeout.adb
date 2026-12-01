--  Port of nats.c/examples/asynctimeout.c
--  Subscribes (push) on `subj` with a timeout; on timeout the subscription
--  reports Nats.Timeout and the program ends.
--
--  REQUIRES (see TODO.md, library edit 2): a Nats.Connection.Subscribe
--  overload taking a Timeout (natsConnection_SubscribeTimeout /
--  natsConnection_QueueSubscribeTimeout). Until then this file stays in
--  examples/pending/ and is not compiled.
--
--  The C callback receives a NULL message on timeout; the thick layer
--  delivers the timeout as On_Error (Code => Nats.Timeout). The C example
--  destroys the subscription from the callback; here the subscription
--  lives on the main stack and is finalized there.
--
--  Like the C example (which keeps the default `name = "worker"`), this
--  port always subscribes in queue group `name`.
with Ada.Text_IO;
with Nats;
with Nats.Connection;
with Nats.Examples.Utils;
with Nats.Messages;
with Nats.Subscriptions;

procedure Nats.Examples.Async_Timeout is
   use Ada.Text_IO;
   use NATS;

   C          : Connection.Connection;
   Sub        : Subscriptions.Subscription;
   Url        : String := "nats://localhost:4222";
   Subject    : String := "foo";
   Payload    : String := "hello";
   Count      : Natural := 1_000_000;
   Name       : String := "worker";
   Print      : Boolean;
   Sync       : Boolean;
   Timeout_Ms : Natural;

   package Handler_Pkg is
      type Sub_Handler is new Connection.Handler with record
         Count : Natural := 0;
         Done  : aliased Boolean := False;
      end record;
      overriding
      procedure On_Data (This : in out Sub_Handler; Msg : Messages.Message);
      overriding
      procedure On_Error
        (This : in out Sub_Handler; Code : Nats.Status_Code; Text : String);
   end Handler_Pkg;

   package body Handler_Pkg is
      overriding
      procedure On_Data
        (This : in out Sub_Handler; Msg : Messages.Message) is
      begin
         if Print then
            Put_Line (f"Received msg: {Msg.Subject} - {Msg.Text}.");
         end if;
         This.Count := This.Count + 1;
         if This.Count = Count then
            Put_Line ("All messages received, destroying subscription.");
            This.Done := True;
         end if;
      end On_Data;

      overriding
      procedure On_Error
        (This : in out Sub_Handler; Code : Nats.Status_Code; Text : String) is
      begin
         if Code = Nats.Timeout then
            Put_Line ("Subscription timed-out, destroying subscription.");
         else
            Put_Line (f"Async error: {Nats.Description (Code)} - {Text}.");
         end if;
         This.Done := True;
      end On_Error;
   end Handler_Pkg;
   H : aliased Handler_Pkg.Sub_Handler;
begin
   Utils.Parse (Url, Subject, Payload, Count, Name, Print, Sync, Timeout_Ms);
   Put_Line
     (f"Listening asynchronously on '{Subject}' with a timeout of "
      & Timeout_Ms'Image & " ms.");
   C.Connect (Url);
   Sub := C.Subscribe
     (Subject, H'Unchecked_Access, Queue_Group => Name,
      Timeout => Utils.To_Duration (Timeout_Ms));  -- edit 2
   while not H.Done loop
      delay 0.5;
   end loop;
end Nats.Examples.Async_Timeout;
