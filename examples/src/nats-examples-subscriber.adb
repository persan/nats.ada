--  Port of nats.c/examples/subscriber.c
--  Receives `count` messages on `subj` - asynchronously (push handler,
--  default) or synchronously (-sync, pull) - and reports throughput.
--
--  Notes:
--  * AutoUnsubscribe(count) stops the subscription after `count`
--    deliveries, as in the C example.
--  * The C example prints natsStatistics (in/out message+byte counts);
--    the thick API exposes the subscription counters instead, so
--    Delivered_Messages is printed at the end (see TODO.md for the
--    statistics object).
--  * natsSubscription_SetPendingLimits (-1,-1) has no thick equivalent
--    yet; the server default pending limits apply.
with Ada.Text_IO;
with Ada.Calendar;
with Nats.Connection;
with Nats.Examples.Utils;
with Nats.Messages;
with Nats.Subscriptions;
with Nats.Examples.Args;

procedure Nats.Examples.Subscriber is
   use Ada.Text_IO;

   C     : Connection.Connection;
   Sub   : Subscriptions.Subscription;
   M     : Messages.Message;
   Code  : Status_Code;
   Start : Ada.Calendar.Time;

   package Handler_Pkg is
      type Msg_Handler is new Connection.Handler with record
         Count : Natural := 0;
      end record;
      overriding
      procedure On_Data (This : in out Msg_Handler; Msg : Messages.Message);
   end Handler_Pkg;

   package body Handler_Pkg is
      overriding
      procedure On_Data (This : in out Msg_Handler; Msg : Messages.Message) is
      begin
         if Args.Print.Get then
            Put_Line (f"Received msg: {Msg.Subject} - {Msg.Text}.");
         end if;
         This.Count := This.Count + 1;
      end On_Data;
   end Handler_Pkg;

   H : aliased Handler_Pkg.Msg_Handler;

begin
   if Args.Parser.Parse then
      if Args.Sync.Get then
         Put_Line (f"Listening synchronously on {Args.Subject.get}.");
      else
         Put_Line (f"Listening asynchronously on {Args.Subject.get}.");
      end if;
      C.Connect (Args.Url.Get.To_String);
      if Args.Sync.Get then
         Sub := C.Subscribe (Args.Subject.Get.To_String);
      else
         Sub := C.Subscribe (Args.Subject.Get.To_String, H'Unchecked_Access);
      end if;

      if Args.Count.Get > 0 then
         Nats.Subscriptions.Auto_Unsubscribe (Sub, Args.Count.Get);
      end if;
      Start := Ada.Calendar.Clock;
      if Args.Sync.Get then
         for I in 1 .. Args.Count.Get loop
            Code :=
              Sub.Next_Msg (M, Timeout => Args.Timeout.Get);
            exit when Code /= Ok;
            if Args.Print.Get then
               Put_Line (f"Received msg: {M.Subject} - {M.Text}.");
            end if;
         end loop;
         if Code /= Ok then
            Put_Line (f"No message received: {Description (Code)}.");
         end if;
      else
         while H.Count < Args.Count.Get loop
            delay 0.1;
         end loop;
      end if;
      Put_Line
        (f"In Msgs: {Nats.Subscriptions.Delivered_Messages (Sub)} - "
         & f"Pending Msgs: {Nats.Subscriptions.Pending_Messages (Sub)}");
      Utils.Print_Perf ("Received", Args.Count.Get, Start);
   end if;
end Nats.Examples.Subscriber;
