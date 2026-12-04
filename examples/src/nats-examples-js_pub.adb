--  Port of nats.c/examples/js-pub.c
--  Opens a JetStream context on the default (or --url) server, makes sure
--  the stream exists (creates a memory stream on --subject when missing),
--  publishes --count messages synchronously (each acknowledged), reports
--  the stream state and perf like the C example, and deletes the stream it
--  created.
--
--  Notes:
--  * The C example can also publish asynchronously (js_PublishAsync /
--    js_PublishAsyncComplete with an error handler); the thick layer has no
--    async-publish API yet, so this port is synchronous only.
--  * The acknowledgement (Pub_Ack) of every message is available; the
--    duplicate flag is reported like the C example does.
with Ada.Calendar;
with Ada.Exceptions;
with Ada.Text_IO;
with NATS.Connections;
with NATS.JetStream;

procedure NATS.Examples.Js_Pub is
   use Ada.Text_IO;
   use Ada.Strings.Unbounded;

   C        : Connections.Connection;
   Ctx      : JetStream.Context;
   Stream   : Unbounded_String;
   Subject  : Unbounded_String;
   Payload  : Unbounded_String;
   Total    : Natural := 0;
   Created  : Boolean := False;

begin
   if NATS.Examples.Args.Parser.Parse then
      Stream   := NATS.Examples.Args.Stream.Get;
      Subject  := NATS.Examples.Args.Subject.Get;
      Payload  := NATS.Examples.Args.Payload.Get;
      Total    := NATS.Examples.Args.Count.Get;
      Put_Line (f"Publishing to stream '{To_String (Stream)}'.");
      C.Connect (To_String (NATS.Examples.Args.Url.Get));
      JetStream.Open (Ctx, C);
      Put_Line (f"Opened the JetStream context.");

      --  First check if the stream already exists; fall through when it
      --  does (Get_Stream_Info raises Nats.NATS_Error on Not_Found).
      declare
         Info : JetStream.Stream_Info;
      begin
         Info := JetStream.Get_Stream_Info (Ctx, To_String (Stream));
         Put_Line
           (f"Stream {To_String (Info.Name)} has {Info.State.Msgs} message(s)"
            & f" ({Info.State.Bytes} bytes)");
      exception
         when NATS.NATS_Error =>
            --  Since we are the one creating this stream, we delete it at
            --  the end (delStream in the C example).
            declare
               Cfg : JetStream.Stream_Config;
            begin
               Cfg.Name := Stream;
               --  Make it a memory stream like the C example.
               Cfg.Storage := JetStream.Memory;
               JetStream.Add_Stream (Ctx, Cfg, Subject => To_String (Subject));
               Created := True;
               Put_Line (f"Created stream '{To_String (Stream)}' "
                         & f"on '{To_String (Subject)}'.");
            end;
      end;

      Put_Line (f"Sending {Total} messages to subject "
                & f"'{To_String (Subject)}'");

      declare
         use Ada.Calendar;
         Start : constant Time := Clock;
      begin
         for The_Count in 1 .. Total loop
            declare
               Ack : constant JetStream.Pub_Ack :=
                 JetStream.Publish
                   (Ctx, To_String (Subject), To_String (Payload));
            begin
               if Ack.Duplicate then
                  Put_Line
                    (f"Got a duplicate message! Sequence={Ack.Sequence}");
               end if;
            end;
         end loop;
         NATS.Examples.Print_Perf ("Sent", Total, Start);
      exception
         when N : NATS.NATS_Error =>
            Put_Line (Ada.Exceptions.Exception_Message (N));
            Put_Line
              ("Publishing failed: the messages were not captured by the "
               & "stream. Verify with --stream/--subject that the stream "
               & "exists and captures this subject.");
      end;

      --  Let's report some stats after the run.
      declare
         Info : constant JetStream.Stream_Info :=
           JetStream.Get_Stream_Info (Ctx, To_String (Stream));
      begin
         Put_Line
           (f"Stream {To_String (Info.Name)} has {Info.State.Msgs} message(s)"
            & f" ({Info.State.Bytes} bytes)");
      exception
         when others =>
            null;
      end;

      if Created then
         Put_Line (f"Deleting stream {To_String (Stream)} ...");
         JetStream.Delete_Stream (Ctx, To_String (Stream));
         Put_Line ("OK!");
      end if;

      C.Disconnect;
   end if;
end NATS.Examples.Js_Pub;
