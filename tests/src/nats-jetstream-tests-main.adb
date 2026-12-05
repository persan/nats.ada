------------------------------------------------------------------------------
--  Nats.JetStream.Tests.Main  (body)
--
--  Instantiates the framework's generic runner with a locally built
--  JetStream suite, hands it a text reporter, and maps the returned status
--  onto the process exit code.
------------------------------------------------------------------------------
with AUnit;
with AUnit.Run;
with AUnit.Reporter.Text;
with Ada.Command_Line;
with AUnit.Test_Suites;
use AUnit;

procedure NATS.JetStream.Tests.Main is

   --  Suite holding the NATS.JetStream.Tests case.
   pragma Warnings (Off, "*anonymous access type allocator");
function Jet_Suite return AUnit.Test_Suites.Access_Test_Suite is
      S : constant AUnit.Test_Suites.Access_Test_Suite
        := AUnit.Test_Suites.New_Suite;
   begin
      S.Add_Test (new NATS.JetStream.Tests.Test_Case);
      return S;
   end Jet_Suite;
   pragma Warnings (On, "*anonymous access type allocator");

   function Runner is new AUnit.Run.Test_Runner_With_Status (Jet_Suite);

   Reporter : AUnit.Reporter.Text.Text_Reporter;
   Outcome  : AUnit.Status;

begin
   Outcome := Runner (Reporter);
   if Outcome /= AUnit.Success then
      Ada.Command_Line.Set_Exit_Status (1);
   end if;
end NATS.JetStream.Tests.Main;
