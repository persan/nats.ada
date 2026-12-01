--  Port of nats.c/examples/getstarted/pubstr.c
--  Connects to the default URL and publishes a string on subject "foo".
--
--  Pattern: the thick API hides the C options object behind Connect's named
--  parameters (all defaulted), and the raising Publish flavors do the
--  publish-or-raise dance (any NATS failure becomes Nats.NATS_Error).
with Ada.Text_IO;
with GNAT;
with GNAT.Exception_Traces;
with GNAT.Traceback;
with GNAT.Traceback.Symbolic;
with NATS.Connections;
with NATS.Messages;
with NATS.Subscriptions;

procedure NATS.Examples.Pub_Sub is
   task Sub is
      entry Start;
   end Sub;
   task Pub is
      entry Start;
   end Pub;
   use Ada.Text_IO;
   task body Sub is
      C    : Connections.Connection;
      Sub  : Subscriptions.Subscription;
      M    : Messages.Message;

   begin
      accept Start;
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
   end Sub;
   task body Pub is
      C : Connections.Connection;
   begin
      accept Start;
      Put_Line ("Publishes a message on subject 'foo'");
      C.Connect;
      C.Publish ("foo", "hello!");
      C.Disconnect;
   end Pub;
begin
   GNAT.Exception_Traces.Trace_On (GNAT.Exception_Traces.Every_Raise);
   GNAT.Exception_Traces.Set_Trace_Decorator
     (GNAT.Traceback.Symbolic.Symbolic_Traceback_No_Hex'Access);
   Sub.Start;
   Pub.Start;
end NATS.Examples.Pub_Sub;
