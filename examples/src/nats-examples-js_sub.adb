--  Port of nats.c/examples/js-sub.c (the pull branch).
--  Ensures the stream exists, creates (or binds) a durable pull consumer on
--  --subject and fetches --count messages one at a time, printing them.
--
--  Notes:
--  * The C example supports four subscription modes (async push, sync push,
--    pull and async pull with handlers/flow control). The thick layer
--    exposes pull (JetStream.Fetch) and synchronous push (Subscribe_Sync +
--    Next_Msg); this port runs the pull mode only.
--  * natsSubscription_NextMsg is not applicable to pull subscriptions in
--    nats.c 3.x; the port uses the fetching API, which is also what the C
--    simple-pull loop does.
with Ada.Calendar;
with Ada.Exceptions;
with Ada.Text_IO;
with NATS.Connections;
with NATS.JetStream;
with NATS.Messages;

procedure NATS.Examples.Js_Sub is
   use Ada.Text_IO;
   use Ada.Strings.Unbounded;

   C        : Connections.Connection;
   Ctx      : JetStream.Context;
   Stream   : Unbounded_String;
   Durable  : Unbounded_String;
   Subject  : Unbounded_String;
   Total    : Natural := 0;
   Created  : Boolean := False;
   Received : Natural := 0;

begin
   if NATS.Examples.Args.Parser.Parse then
      Stream  := NATS.Examples.Args.Stream.Get;
      Durable := NATS.Examples.Args.Durable.Get;
      Subject := NATS.Examples.Args.Subject.Get;
      Total   := NATS.Examples.Args.Count.Get;
      Put_Line
        (f"Creating a pull subscription on '{To_String (Stream)}'");
      Put_Line (f"(durable '{To_String (Durable)}').");

      C.Connect (To_String (NATS.Examples.Args.Url.Get));
      JetStream.Open (Ctx, C);

      --  First check if the stream already exists; create a memory stream
      --  on the subject when missing (and delete it at the end).
      declare
         Info : JetStream.Stream_Info;
      begin
         Info := JetStream.Get_Stream_Info (Ctx, To_String (Stream));
         Put_Line
           (f"Stream {To_String (Info.Name)} has {Info.State.Msgs} message(s)"
            & f" ({Info.State.Bytes} bytes)");
      exception
         when NATS.NATS_Error =>
            declare
               Cfg : JetStream.Stream_Config;
            begin
               Cfg.Name := Stream;
               Cfg.Storage := JetStream.Memory;
               JetStream.Add_Stream (Ctx, Cfg, Subject => To_String (Subject));
               Created := True;
               Put_Line (f"Created stream '{To_String (Stream)}' "
                         & f"on '{To_String (Subject)}'.");
            end;
      end;

      JetStream.Pull_Subscribe
        (Ctx, Subject => To_String (Subject), Durable => To_String (Durable));

      --  Pull mode, simple fetch loop: fetch one message at a time until
      --  --count messages were received. A timeout (empty stream) stops
      --  the loop gracefully with a hint.
      declare
         use Ada.Calendar;
         Start : constant Time := Clock;
      begin
         while Received < Total loop
            declare
               M : constant NATS.Messages.Message :=
                 JetStream.Fetch (Ctx, Timeout => 5.0);
            begin
               if not M.Is_Null then
                  if NATS.Examples.Args.Print.Get then
                     Put_Line (f"Received msg: {M.Subject} - '{M.Text}'");
                  end if;
                  Received := Received + 1;
               end if;
            end;
         end loop;
         NATS.Examples.Print_Perf ("Received", Received, Start);
      exception
         when N : NATS.NATS_Error =>
            Put_Line (Ada.Exceptions.Exception_Message (N));
            if Received = 0 then
               Put_Line
                 ("No message arrived within 5 s: run "
                  & "nats-examples-js_pub (subject must match) to publish.");
            end if;
      end;

      --  Cleanup: close the pull subscription first, then remove the
      --  durable consumer, then the stream when we created it.
      JetStream.Pull_Close (Ctx);
      begin
         JetStream.Delete_Consumer
           (Ctx, To_String (Stream), To_String (Durable));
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
end NATS.Examples.Js_Sub;
