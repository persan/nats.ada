--  Port of nats.c/examples/stan/pub-async.c
--  Sends one message asynchronously and reports the ack through the
--  pub-ack handler. The C example uses the ack closure to correlate the
--  "xyz:234" message id with its GUID; the thick Ack_Handler receives the
--  GUID and the error text, and the correlation state lives on the handler
--  object.
--
--  REQUIRES Nats.Streaming (see TODO.md, library edit 4). Until then this
--  file stays in examples/pending/ and is not compiled.
with Ada.Text_IO;
with Nats;
with Nats.Streaming;

procedure Nats.Examples.STAN.Pub_Async is
   use Ada.Text_IO;
   use NATS;

   SC        : Nats.Streaming.Stan_Connection;
   Url       : String := "nats://localhost:4222";
   Subject   : String := "foo";
   Payload   : String := "hello";
   Cluster   : String := "test-cluster";
   Client_ID : String := "client";
   Done      : aliased Boolean := False;

   package Callbacks is
      type Ack_State is new Nats.Streaming.Pub_Ack_Handler with null record;
      overriding
      procedure On_Ack (This : in out Ack_State; Guid : String; Error : String);
   end Callbacks;

   package body Callbacks is
      overriding
      procedure On_Ack
        (This : in out Ack_State; Guid : String; Error : String) is
      begin
         Put_Line
           (f"Ack handler for message ID=xyz:234 Data={Payload} "
            & f"GUID={Guid} - "
            & (if Error = "" then "Success!" else f"Error={Error}."));
         Done := True;
      end On_Ack;
   end Callbacks;
   AH : aliased Callbacks.Ack_State;
begin
   SC := Nats.Streaming.Connect (Cluster, Client_ID, Url);
   Nats.Streaming.Publish_Async (SC, Subject, Payload, Ack_CB => AH'Unchecked_Access);
   while not Done loop
      delay 0.015;
   end loop;
   Nats.Streaming.Close (SC);
end Nats.Examples.STAN.Pub_Async;
