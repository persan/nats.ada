--  Port of nats.c/examples/publisher.c
--  Sends `count` messages on `subj` and reports throughput.
--
--  Notes:
--  * The C example prints natsStatistics (in/out message+byte counts,
--    reconnects); the thick API has no statistics object yet (see
--    TODO.md), so only the performance line is printed here.
--  * natsConnection_FlushTimeout (1000) maps to the thick Flush (blocking;
--    there is no timeout flavor yet).

with Ada.Text_IO;
with Ada.Calendar;
with NATS.Connections;

procedure NATS.Examples.Publisher is
   use Ada.Text_IO;
   C     : Connections.Connection;
   Start : Ada.Calendar.Time;
begin
   if Args.Parser.Parse then
      Put_Line
        (f"Sending {Args.Count.Get} messages to subject {Args.Subject.Get}");
      C.Connect (Args.Url.Get.To_String);
      Start := Ada.Calendar.Clock;
      for I in 1 .. Args.Count.Get loop
         C.Publish (Args.Subject.Get.To_String, Args.Payload.Get.To_String);
      end loop;
      C.Flush;
      Print_Perf ("Sent", Args.Count.Get, Start);
   end if;
end NATS.Examples.Publisher;
