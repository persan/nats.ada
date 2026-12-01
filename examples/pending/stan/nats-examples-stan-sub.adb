--  Port of nats.c/examples/stan/sub.c
--  Receives `count` messages from a STAN channel.
--
--  REQUIRES Nats.Streaming (see TODO.md, library edit 4). Until then this
--  file stays in examples/pending/ and is not compiled.
--
--  The C example closes/unsubscribes the subscription from the message
--  callback; the thick Msg_Handler has no subscription handle, so the
--  handler only counts and the main loop performs the Close.
--  The C example traps SIGINT (Ctrl-C); the Ada port just runs until
--  `count` messages are received.
with Ada.Command_Line;
with Ada.Text_IO;
with Nats;
with Nats.Examples.Utils;
with Nats.Streaming;

procedure Nats.Examples.STAN.Sub is
   use Ada.Text_IO;
   use NATS;

   SC         : Nats.Streaming.Stan_Connection;
   Sub        : Nats.Streaming.Stan_Subscription;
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
   Durable    : String := "";
   QGroup     : String := "";
   All_Available : Boolean := False;
   Seq        : Natural := 0;
   Unsub      : Boolean := False;
   Pos        : Nats.Streaming.Deliver_Position;

   package Handler_Pkg is
      type Sub_Handler is new Nats.Streaming.Msg_Handler with record
         Count : Natural := 0;
      end record;
      overriding
      procedure On_Data
        (This : in out Sub_Handler; Channel : String;
         Msg : Nats.Streaming.Stan_Message);
   end Handler_Pkg;

   package body Handler_Pkg is
      overriding
      procedure On_Data
        (This : in out Sub_Handler; Channel : String;
         Msg : Nats.Streaming.Stan_Message) is
      begin
         if Print then
            Put_Line
              (f"Received on [{Channel}]: sequence:"
               & Nats.Streaming.Sequence (Msg)'Image
               & f" data:{Nats.Streaming.Text (Msg)} "
               & "redelivered: "
               & (if Nats.Streaming.Is_Redelivered (Msg)
                  then "yes" else "no"));
         end if;
         This.Count := This.Count + 1;
      end On_Data;
   end Handler_Pkg;
   H : aliased Handler_Pkg.Sub_Handler;
begin
   Utils.Parse (Url, Subject, Payload, Count, Name, Print, Sync, Timeout_Ms);
   --  STAN-specific options (not shared by the core C examples):
   for A in 1 .. Ada.Command_Line.Argument_Count loop
      case Ada.Command_Line.Argument (A) is
         when "-c" =>
            A := A + 1;
            Cluster := Ada.Command_Line.Argument (A);
         when "-id" =>
            A := A + 1;
            Client_ID := Ada.Command_Line.Argument (A);
         when "-durable" =>
            A := A + 1;
            Durable := Ada.Command_Line.Argument (A);
         when "-qgroup" =>
            A := A + 1;
            QGroup := Ada.Command_Line.Argument (A);
         when "-seq" =>
            A := A + 1;
            Seq := Natural'Value (Ada.Command_Line.Argument (A));
         when "-all" =>
            All_Available := True;
         when "-last" =>
            null;  --  the default position
         when "-unsubscribe" =>
            Unsub := True;
         when others =>
            null;  --  shared options are handled by Utils.Parse
      end case;
   end loop;
   if All_Available then
      Pos := Nats.Streaming.From_All;
   elsif Seq > 0 then
      Pos := Nats.Streaming.From_Sequence;
   else
      Pos := Nats.Streaming.From_Last;
   end if;
   Put_Line (f"Listening on '{Subject}'");
   SC := Nats.Streaming.Connect (Cluster, Client_ID, Url);
   Sub := Nats.Streaming.Subscribe
     (SC, Subject, H'Unchecked_Access, Queue_Group => QGroup,
      Durable_Name => Durable, Position => Pos,
      Start_Sequence => Nats.Streaming.Unsigned_64 (Seq));
   if Unsub then
      Nats.Streaming.Unsubscribe (Sub);
   end if;
   while H.Count < Count loop
      delay 0.015;
   end loop;
   Put_Line (f"Got {H.Count} messages, closing subscription.");
   Nats.Streaming.Close (Sub);
   Nats.Streaming.Close (SC);
end Nats.Examples.STAN.Sub;
