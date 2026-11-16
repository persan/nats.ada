--  Port of nats.c/examples/getstarted/syncsub.c
--  Subscribes (pull model) on "foo" and waits up to 5 s for one message.
--
--  Pattern: Subscribe (no handler) returns a Subscription to poll with
--  Next_Msg. The function flavor returns the Status_Code so a timeout is
--  distinguishable from a real error (branch 3).
with Ada.Text_IO;
with Nats.Connection;
with Nats.Messages;
with Nats.Subscriptions;

procedure Nats.Examples.Sync_Sub is
   use Ada.Text_IO;

   C    : Connection.Connection;
   Sub  : Subscriptions.Subscription;
   M    : Messages.Message;
   Code : Status_Code;

begin
   Put_Line ("Listening on subject 'foo'");
   C.Connect;
   Sub := C.Subscribe ("foo");
   Code := Sub.Next_Msg (M, Timeout => 5.0);
   if Code /= Nats.Ok then
    Put_Line
        ("No message received within 5 s: " & Nats.Description (Code));
   else
    Put_Line
        ("Received msg: " & Nats.Messages.Subject (M)
         & " - " & Nats.Messages.Text (M));
   end if;
   C.Disconnect;
end Nats.Examples.Sync_Sub;
