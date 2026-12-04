--  Port of nats.c/examples/asynctimeout.c
--  Listens asynchronously on a subject with a subscription timeout: the C
--  library invokes the handler with a NULL message when no message arrived
--  within the timeout; the thick bridge dispatches that to
--  Handler.On_Error (Code => Nats.Timeout).
--
--  Notes:
--  * The C -queue option maps to the thick Queue_Group parameter; this
--    port uses a plain subscriber (no queue group).
--  * The C callback destroys the subscription from the handler; the port
--    unsubscribes from the main thread after the timeout or the count.
with Ada.Text_IO;
with NATS;
with NATS.Connections;
with NATS.Examples;
with NATS.Subscriptions;

procedure NATS.Examples.Async_Timeout is
   use Ada.Text_IO;
   use type NATS.Status_Code;

   Total : constant Natural := 10;
   --  The C default for -count.

   C   : Connections.Connection;
   Sub : Subscriptions.Subscription;

begin
   Put_Line ("Listening asynchronously on 'foo' with a timeout of 10 s.");
   C.Connect;

   C.Subscribe (S       => Sub,
                Subject => "foo",
                Handler => NATS.Examples.AT_Events'Access,
                Timeout => 10.0);

   --  Check every half a second for the end of the test.
   while not NATS.Examples.AT_State.Done (Total) loop
      delay 0.5;
   end loop;

   Sub.Unsubscribe;
   C.Disconnect;
end NATS.Examples.Async_Timeout;
