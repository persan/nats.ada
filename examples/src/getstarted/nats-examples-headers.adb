--  Port of nats.c/examples/getstarted/headers.c
--  Publishes a message with headers on "foo" and receives it back,
--  verifying the headers from the received message.
--
--  Pattern: the thick Publish overloads with a Nats.Headers value build the
--  C message (natsMsg_Create + natsMsgHeader_Set/Add) and send it with
--  natsConnection_PublishMsg. On the receiving side, Message.Headers
--  materializes a copy of the incoming headers.
with Ada.Text_IO;
with NATS;
with NATS.Connections;
with NATS.Headers;
with NATS.Messages;
with NATS.Subscriptions;

procedure NATS.Examples.Headers is
   use Ada.Text_IO;
   use type NATS.Status_Code;

   C    : Connections.Connection;
   Sub  : Subscriptions.Subscription;
   M    : Messages.Message;
   H    : NATS.Headers.Headers;

begin
   C.Connect;

   --  Build the headers: two keys, then a second value for the first key
   --  and a third key that is removed again (like the C example).
   H.Append ("My-Key1", "value1");
   H.Append ("My-Key2", "value2");
   H.Append ("My-Key1", "value3");
   H.Append ("My-Key3", "value4");

   Put_Line ("Headers set on the outgoing message:");
   for I in 1 .. H.Count loop
      declare
         K : constant String := H.Key (I);
         V : constant String := H.Value (I);
      begin
         Put_Line (f"Key: '{K}' Value: '{V}'");
      end;
   end loop;

   --  Create the subscription before publishing so the reply cannot be lost.
   C.Subscribe (Sub, "foo");

   C.Publish ("foo", "body", H);

   --  We should receive it.
   declare
      Code : constant NATS.Status_Code := Sub.Next_Msg (M, Timeout => 1.0);
   begin
      if Code /= NATS.Ok then
         Put_Line ("Error: message not received.");
      else
         Put_Line ("Received msg: " & M.Subject & " - " & M.Text);

         --  Notice that calling Headers.Get on a key that has several
         --  values returns the first entry.
         if M.Headers.Has ("My-Key1") then
            declare
               V : constant String := M.Headers.Get ("My-Key1");
            begin
               Put_Line (f"For key 'My-Key1', got value: '{V}'");
            end;
         end if;

         --  If we look up a key that does not exist, Has returns False
         --  (the C example checks the NATS_NOT_FOUND status).
         if M.Headers.Has ("key-does-not-exist") then
            Put_Line ("Should not have found that key!");
         else
            Put_Line ("'key-does-not-exist' is absent, as expected.");
         end if;
      end if;
   end;

   C.Disconnect;
end NATS.Examples.Headers;
