--  Port of nats.c/examples/getstarted/headers.c
--  Builds a header (set/append), publishes it on "foo", receives the
--  message and checks the header values.
--
--  REQUIRES (see TODO.md, library edit 1): a Nats.Connection.Publish
--  overload taking Nats.Headers.Headers - the thick API cannot attach
--  headers to a published message yet. Until then this file stays in
--  examples/pending/ and is not compiled.
--
--  The C example also Set + Delete "My-Key3"; the thick Nats.Headers has
--  no Delete yet (the same final state is reached by simply not setting
--  it). For a key that does not exist the C example expects
--  NATS_NOT_FOUND; the thick Get raises Constraint_Error, so Has guards
--  the access instead.
with Ada.Containers.String_Vectors;
with Ada.Text_IO;
with Nats;
with Nats.Connection;
with Nats.Headers;
with Nats.Messages;
with Nats.Subscriptions;

procedure Nats.Examples.Headers is
   use Ada.Text_IO;
   use NATS;

   C    : Connection.Connection;
   Sub  : Subscriptions.Subscription;
   M    : Messages.Message;
   H    : Nats.Headers.Headers;
   Rcv  : Nats.Headers.Headers;
   Vals : Ada.Containers.String_Vectors.Vector;
   Code : Status_Code;
   I    : Positive;
begin
   C.Connect;

   --  Build a header (natsMsgHeader_Set/Add)
   H := Nats.Headers.New_Header ("My-Key1", "value1");
   Nats.Headers.Set (H, "My-Key2", "value2");
   Nats.Headers.Append (H, "My-Key1", "value3");

   --  Print all key/value pairs currently set. (The C example iterates
   --  the grouped keys; thick Headers iterates the flat pairs.)
   for I in 1 .. Nats.Headers.Count (H) loop
      Put_Line
        (f"Key: '{Nats.Headers.Key (H, I)}' "
         & f"Value: '{Nats.Headers.Value (H, I)}'");
   end loop;

   Sub := C.Subscribe ("foo");
   Nats.Connection.Publish (C, "foo", "body", Headers => H);  -- edit 1
   Code := Sub.Next_Msg (M, Timeout => 1.0);
   if Code /= Ok then
      Put_Line (f"No message received: {Description (Code)}.");
      return;
   end if;

   Rcv := Nats.Messages.Headers (M);
   if Rcv.Has ("My-Key1") then
      --  All values under one key (C: natsMsgHeader_Values).
      Vals := Rcv.Get_All ("My-Key1");
      for V of Vals loop
         Put_Line (f"For key 'My-Key1', got value: '{V}'.");
      end loop;
   end if;
   if not Rcv.Has ("key-does-not-exist") then
      Put_Line ("key-does-not-exist: not found (expected).");
   end if;
end Nats.Examples.Headers;
