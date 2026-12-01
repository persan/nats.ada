--  Port of nats.c/examples/getstarted/pubstr.c
--  Connects to the default URL and publishes a string on subject "foo".
--
--  Pattern: the thick API hides the C options object behind Connect's named
--  parameters (all defaulted), and the raising Publish flavors do the
--  publish-or-raise dance (any NATS failure becomes Nats.NATS_Error).
with Ada.Text_IO;
with NATS.Connections;

procedure NATS.Examples.Pub_Str is
   use Ada.Text_IO;
   C : Connections.Connection;
begin
   Put_Line ("Publishes a message on subject 'foo'");
   C.Connect;
   C.Publish ("foo", "hello!");
   C.Disconnect;
end NATS.Examples.Pub_Str;
