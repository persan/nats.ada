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
with Nats.Connection;
with Nats.Examples.Utils;
with Nats.Messages;
with Nats.Subscriptions;
with Nats.Examples.Args;

procedure Nats.Examples.Replier_Load is
   use Ada.Text_IO;

   C          : Connection.Connection;
   Sub        : Subscriptions.Subscription;
   M          : Messages.Message;
   Code       : Status_Code;
   Start      : Ada.Calendar.Time;
   Replies : Natural := 0;

begin
   if Args.Parser.Parse Then
      if Args.Sync.get then
         Put_Line (f"Listening synchronously on '{Args.Subject.get}'.");
      else
         Put_Line (f"Listening asynchronously on '{Args.Subject.get}'.");
      end if;
      C.Connect (Args.Url.Get.To_String);
      Sub := C.Subscribe (Args.Subject.Get.To_String);

      if Args.Count.get > 0 then
         Sub.Auto_Unsubscribe ( Args.Count.get);
      end if;

      Start := Ada.Calendar.Clock;
      loop
         Code := Sub.Next_Msg (M, Timeout => Args.Timeout.get);
         exit when Code /= Ok;
         if M.Has_Reply then
            if Args.Print.get then
               Put_Line (f"Got request: {M.Subject} - {M.Text}.");
            end if;
            C.Reply (M.Reply_To, "here's some help");
            Replies := Replies + 1;
            exit when Replies = Args.Count.get;
         end if;
      end loop;
      Utils.Print_Perf ("Replied", Replies, Start);
   end if;
end Nats.Examples.Replier_Load;
