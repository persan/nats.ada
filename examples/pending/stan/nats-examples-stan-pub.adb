--  Port of nats.c/examples/stan/pub.c
--  Sends `count` messages to a STAN channel (asynchronously by default,
--  -sync for synchronous publish) and reports the ack outcome.
--
--  REQUIRES Nats.Streaming (see TODO.md, library edit 4). Until then this
--  file stays in examples/pending/ and is not compiled.
with Ada.Text_IO;
with Nats;
with Nats.Examples.Utils;
with Nats.Streaming;

procedure Nats.Examples.STAN.Pub is
   use Ada.Text_IO;
   use NATS;

   SC         : Nats.Streaming.Stan_Connection;
   Url        : String := "nats://localhost:4222";
   Subject    : String := "foo";
   Payload    : String := "hello";
   Count      : Natural := 1_000_000;
   Name       : String := "worker";
   Print      : Boolean;
   Sync       : Boolean;
   Timeout_Ms : Natural;
   Cluster    : String := "test-cluster";
   Client_ID  : String := "client";
   Lost       : aliased Boolean := False;
   Acks       : aliased Natural := 0;
   Ack_Errs   : aliased Natural := 0;

   package Callbacks is
      type Lost_Handler is new Nats.Streaming.Connection_Lost_Handler
        with null record;
      overriding
      procedure On_Lost (This : in out Lost_Handler; Error : String);
      type Ack_Handler is new Nats.Streaming.Pub_Ack_Handler
        with null record;
      overriding
      procedure On_Ack (This : in out Ack_Handler; Guid : String; Error : String);
   end Callbacks;

   package body Callbacks is
      overriding
      procedure On_Lost (This : in out Lost_Handler; Error : String) is
      begin
         Lost := True;
         Put_Line (f"Connection lost: {Error}.");
      end On_Lost;
      overriding
      procedure On_Ack
        (This : in out Ack_Handler; Guid : String; Error : String) is
      begin
         Acks := Acks + 1;
         if Error /= "" then
            Ack_Errs := Ack_Errs + 1;
         end if;
      end On_Ack;
   end Callbacks;
   LH : aliased Callbacks.Lost_Handler;
   AH : aliased Callbacks.Ack_Handler;
begin
   Utils.Parse (Url, Subject, Payload, Count, Name, Print, Sync, Timeout_Ms);
   Put_Line (f"Sending {Count} messages to channel '{Subject}'");
   SC := Nats.Streaming.Connect
     (Cluster, Client_ID, Url, Ping_Interval => 1.0, Ping_Max => 5,
      Conn_Lost_CB => LH'Unchecked_Access);
   for I in 1 .. Count loop
      if Sync then
         Nats.Streaming.Publish (SC, Subject, Payload);
      else
         Nats.Streaming.Publish_Async
           (SC, Subject, Payload, Ack_CB => AH'Unchecked_Access);
      end if;
   end loop;
   if not Sync then
      --  Wait for all async acks (the C example waits on the ack closure).
      while Acks < Count and then not Lost loop
         delay 0.015;
      end loop;
   end if;
   if Lost then
      Put_Line ("Connection lost, stopping.");
   else
      if Sync then
         Put_Line ("All messages sent (sync).");
      else
         Put_Line (f"Publish acks: {Acks} - with error: {Ack_Errs}.");
      end if;
      Nats.Streaming.Close (SC);
   end if;
end Nats.Examples.STAN.Pub;
