--  Port of nats.c/examples/requestor.c (the load-test requestor). The
--  getting-started program of the same C name is Nats.Examples.Requestor.
--  Sends `count` requests on `subj`, waiting up to 1 s for each reply,
--  and reports throughput. Stops early on the first non-Ok outcome.
with Ada.Text_IO;
with Ada.Calendar;
with Nats.Connection;
with Nats.Examples.Utils;
with Nats.Messages;
with Nats.Examples.Args;

procedure Nats.Examples.Requestor_Load is
   use Ada.Text_IO;
   C     : Connection.Connection;
   Reply : Messages.Message;
   Code  : Status_Code;
   Start : Ada.Calendar.Time;
   Done : constant Natural := 0;
begin
   if Args.Parser.Parse then
      Put_Line
        (f"Sending {Args.Count.get} requests to subject '{Args.Subject.get}'");

      C.Connect (Args.Url.Get.To_String);

      Start := Ada.Calendar.Clock;
      loop
         Code :=
           C.Request
             (Args.Subject.Get.To_String,
              Args.Payload.Get.To_String,
              Timeout => 1.0,
              Reply   => Reply);
         exit when Code /= Ok;
         if Args.Print.Get then
            Put_Line (f"Received reply: {Reply.Subject} - {Reply.Text}.");
         end if;
      end loop;
      if Code /= Ok then
         Put_Line (f"Stopped after {Done} requests: {Description (Code)}.");
      else
         C.Flush;
         Utils.Print_Perf ("Sent", Done, Start);
      end if;
   end if;
end Nats.Examples.Requestor_Load;
