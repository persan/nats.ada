--  Port of nats.c/examples/getstarted/pubbytes.c
--  Publishes a raw byte array (the "hello!" bytes) on subject "foo".
--
--  Pattern: the Stream_Element_Array flavor of Publish is the "bytes" data
--  flavor (branch 5). The payload is a copied, fixed-size Ada array.
with Ada.Text_IO;
with Ada.Streams;
with NATS.Connections;

procedure NATS.Examples.Pub_Bytes is
   use Ada.Text_IO;
   C    : Connections.Connection;
   Data : constant Ada.Streams.Stream_Element_Array :=
     [104, 101, 108, 108, 111, 33];  --  "hello!"
begin
   Put_Line ("Publishes a message on subject 'foo'");
   C.Connect;
   C.Publish ("foo", Data);
   C.Disconnect;
end NATS.Examples.Pub_Bytes;
