--  Port of nats.c/examples/getstarted/pubmsg.c
--  Creates a message (subject "foo", raw byte payload) and publishes it.
--
--  Pattern: the thick API has no message object to build a message for
--  publishing; the Stream_Element_Array flavor of Publish is the "bytes"
--  data flavor and covers the natsMsg_Create + natsConnection_PublishMsg
--  pair.
with Ada.Text_IO;
with Ada.Streams;
with Nats.Connection;

procedure Nats.Examples.Pub_Msg is
   use Ada.Text_IO;
   C    : Connection.Connection;
   Data : constant Ada.Streams.Stream_Element_Array :=
     [104, 101, 108, 108, 111, 33];  --  "hello!"
begin
   Put_Line ("Publishes a message on subject 'foo'");
   C.Connect;
   C.Publish ("foo", Data);
   C.Disconnect;
end Nats.Examples.Pub_Msg;
