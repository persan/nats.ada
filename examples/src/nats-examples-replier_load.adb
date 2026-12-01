--  Port of nats.c/examples/replier.c (the load-test replier). The
--  getting-started program of the same C name is Nats.Examples.Replier.
--  Replies "here's some help" to each of `count` requests on `subj` and
--  reports throughput.
--
--  Notes:
--  * The thick Handler.On_Data has no connection handle, so the C
--    async-reply-in-callback pattern cannot be expressed: both C modes
--    (async push / sync pull) are served from the pull loop here.
--  * AutoUnsubscribe(count) stops the subscription after `count` replies,
--    as in the C example.
--  * natsOptions_SetSendAsap (true) has no thick equivalent yet.
with Ada.Text_IO;
with Ada.Calendar;
with NATS.Connections;
with NATS.Messages;
with NATS.Subscriptions;

procedure NATS.Examples.Replier_Load is
   use Ada.Text_IO;

   C          : Connections.Connection;
   Sub        : Subscriptions.Subscription;
   M          : Messages.Message;
   Code       : Status_Code;
   Start      : Ada.Calendar.Time;
   Replies : Natural := 0;

begin
   if Args.Parser.Parse then
      if Args.Sync.Get then
         Put_Line (f"Listening synchronously on '{Args.Subject.Get}'.");
      else
         Put_Line (f"Listening asynchronously on '{Args.Subject.Get}'.");
      end if;
      C.Connect (Args.Url.Get.To_String);
      Sub := C.Subscribe (Args.Subject.Get.To_String);

      if Args.Count.Get > 0 then
         Sub.Auto_Unsubscribe (Args.Count.Get);
      end if;

      Start := Ada.Calendar.Clock;
      loop
         Code := Sub.Next_Msg (M, Timeout => Args.Timeout.Get);
         exit when Code /= Ok;
         if M.Has_Reply then
            if Args.Print.Get then
               Put_Line (f"Got request: {M.Subject} - {M.Text}.");
            end if;
            C.Reply (M.Reply_To, "here's some help");
            Replies := Replies + 1;
            exit when Replies = Args.Count.Get;
         end if;
      end loop;
      Print_Perf ("Replied", Replies, Start);
   end if;
end NATS.Examples.Replier_Load;
