--  Port of nats.c/examples/getstarted/syncsub.c
--  Subscribes (pull model) on "foo" and waits up to 5 s for one message.
--
--  Pattern: Subscribe (no handler) returns a Subscription to poll with
--  Next_Msg. The function flavor returns the Status_Code so a timeout is
--  distinguishable from a real error (branch 3).
with Ada.Text_IO;
with NATS.Connections;
with NATS.Messages;
with NATS.Subscriptions;

procedure NATS.Examples.Sync_Sub is
   use Ada.Text_IO;

   C    : Connections.Connection;
   Sub  : Subscriptions.Subscription;
   M    : Messages.Message;

begin
   Put_Line ("Listening on subject 'foo'");
   C.Connect;
   Sub := C.Subscribe ("foo");

   while Sub.Next_Msg (M, Timeout => 5.0) = NATS.Ok loop
      Put_Line
        ("Received msg: " & NATS.Messages.Subject (M)
         & " - " & NATS.Messages.Text (M));
   end loop;
   Put_Line ("No message received within 5 s: ");
   C.Disconnect;
end NATS.Examples.Sync_Sub;
