--  Port of nats.c/examples/getstarted/requestor.c
--  Sends a request on "help" and waits up to 5 s for a reply.
--
--  Pattern: Request returns the Status_Code (branch 3), so NATS_TIMEOUT and
--  NATS_NO_RESPONDERS are handled as values rather than exceptions.
with Ada.Text_IO;
with NATS.Connections;
with NATS.Messages;

procedure NATS.Examples.Requestor is
   use Ada.Text_IO;

   C     : Connections.Connection;
   Reply : Messages.Message;
   Code  : Status_Code;
begin
   Put_Line ("Publishes a request on subject 'help'");
   C.Connect;
   Code :=
     C.Request ("help", "really need some", Timeout => 5.0, Reply => Reply);
   if Code /= NATS.Ok then
      Put_Line ("No reply: " & Code.Description);
   else
      Put_Line ("Received reply: " & Reply.Text);
   end if;
   C.Disconnect;

end NATS.Examples.Requestor;
