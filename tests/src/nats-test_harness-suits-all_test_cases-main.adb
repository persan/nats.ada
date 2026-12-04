------------------------------------------------------------------------------
--  NATS.Test_Harness.Suits.All_Test_Cases.Main  (body)
--
--  Canonical AUnit driver for the full suite.
------------------------------------------------------------------------------
with AUnit;
with AUnit.Run;
with AUnit.Reporter.Text;
with Ada.Command_Line;
use AUnit;

procedure NATS.Test_Harness.Suits.All_Test_Cases.Main is

   function Runner is new AUnit.Run.Test_Runner_With_Status (All_Suites);

   Reporter : AUnit.Reporter.Text.Text_Reporter;
   Outcome  : AUnit.Status;

begin
   Outcome := Runner (Reporter);
   if Outcome /= AUnit.Success then
      Ada.Command_Line.Set_Exit_Status (1);
   end if;
end NATS.Test_Harness.Suits.All_Test_Cases.Main;
