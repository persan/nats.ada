--  Port of nats.c/examples/queuegroup.c
--  Receives `count` messages from the queue group `name` on `subj` -
--  asynchronously (push handler, default) or synchronously (-sync, pull)
--  - and reports throughput.
--
--  Notes: same pattern as Nats.Examples.Subscriber (shared helpers), with
--  Queue_Subscribe instead of Subscribe. natsStatistics has no thick
--  equivalent yet (see TODO.md), so the subscription counters are printed.
with Ada.Text_IO;
with Ada.Calendar;
with NATS.Connections;
with NATS.Messages;
with NATS.Subscriptions;

procedure NATS.Examples.Queue_Group is
   use Ada.Text_IO;

   C     : Connections.Connection;
   Sub   : Subscriptions.Subscription;
   M     : Messages.Message;
   Code  : Status_Code;
   Start : Ada.Calendar.Time;

   package Handler_Pkg is
      type Msg_Handler is new Connections.Handler with record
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
         Put_Line
           (f"Listening synchronously to queue group '{Args.Name.Get}'.");
      else
         Put_Line
           (f"Listening asynchronously to queue group '{Args.Name.Get}'.");
      end if;
      C.Connect (Args.Url.Get.To_String);
      if Args.Sync.Get then
         Sub :=
           C.Subscribe
             (Args.Subject.Get.To_String,
              Queue_Group => Args.Name.Get.To_String);
      else
         Sub :=
           C.Subscribe
             (Args.Subject.Get.To_String,
              H'Unchecked_Access,
              Queue_Group => Args.Name.Get.To_String);
      end if;

      if Args.Count.Get > 0 then
         NATS.Subscriptions.Auto_Unsubscribe (Sub, Args.Count.Get);
      end if;

      Start := Ada.Calendar.Clock;
      if Args.Sync.Get then
         for I in 1 .. Args.Count.Get loop
            Code := Sub.Next_Msg (M, Timeout => Args.Timeout.Get);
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
        (f"In Msgs: {NATS.Subscriptions.Delivered_Messages (Sub)} - "
         & f"Pending Msgs: {NATS.Subscriptions.Pending_Messages (Sub)}");
      Print_Perf ("Received", Args.Count.Get, Start);
   end if;
end NATS.Examples.Queue_Group;
