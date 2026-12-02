--  Port of nats.c/examples/getstarted/asyncsub.c
--  Subscribes (push model) on "foo" with a handler, and blocks until the
--  handler reports a message.
--
--  Pattern: a concrete Handler carries its own completion flag (a limited
--  Connection cannot be stored in the object, so state lives on the handler).
--  Subscribe with a Handler_Access switches the subscription to push; the
--  C library invokes On_Data on its own thread.
with Ada.Text_IO;
with NATS.Connections;
with NATS.Messages;
with NATS.Subscriptions;

procedure NATS.Examples.Async_Sub is
   use Ada.Text_IO;

   C   : NATS.Connections.Connection;
   C2   : NATS.Connections.Connection;

   package Handlers is
      type Msg_Handler is new NATS.Connections.Handler with record
         Count : Integer := 0;
      end record;
      overriding
      procedure On_Data (This : in out Msg_Handler; Msg : NATS.Messages.Message);

   end Handlers;

   package body Handlers is

      overriding
      procedure On_Data
        (This : in out Msg_Handler; Msg : NATS.Messages.Message) is
      begin
         Put_Line (f"Received msg:{Msg.Subject} - {Msg.Text}.");
         This.Count := This.Count + 1;
      end On_Data;
   end Handlers;

   H : aliased Handlers.Msg_Handler;
   Sub : aliased Subscriptions.Subscription;
begin
   C.Connect;
   C2.Connect;
   Put_Line ("Listening on subject 'foo'");
   --  Using Unchecked_Access since The handler lives in the current stack frame.
   C.Subscribe (Sub, "foo", H'Unchecked_Access);

      Put_Line ("-------------");
   while H.Count < 10 loop
      Put_Line ("Publish");
      C.Publish ("foo", "fupp");
      delay (0.1);
   end loop;
   C.Disconnect;

end NATS.Examples.Async_Sub;
