------------------------------------------------------------------------------
--  NATS.Tests.Main  (body)
--
--  Canonical AUnit driver: instantiate the framework's generic runner with
--  our suite builder, hand it a text reporter, and map the returned status
--  onto the process exit code.
------------------------------------------------------------------------------
with AUnit;
with AUnit.Run;
with AUnit.Reporter.Text;
with Ada.Command_Line;
with NATS.Test_Harness.Suits;
use AUnit;
use NATS.Test_Harness.Suits;

procedure NATS.Tests.Main is

   function Runner is new AUnit.Run.Test_Runner_With_Status (Root_Suite);

   Reporter : AUnit.Reporter.Text.Text_Reporter;
   Outcome  : AUnit.Status;

begin
   Outcome := Runner (Reporter);
   if Outcome /= AUnit.Success then
      Ada.Command_Line.Set_Exit_Status (1);
   end if;
end NATS.Tests.Main;
