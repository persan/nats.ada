------------------------------------------------------------------------------
--  NATS.Options.Tests
--
--  Test case for the NATS.Options package: every public option setter, the
--  token handler, and the argument-validation / TLS-off error paths.
------------------------------------------------------------------------------
with AUnit;
with AUnit.Test_Cases;

package NATS.Options.Tests is

   type Test_Case is new AUnit.Test_Cases.Test_Case with private;

   function Name (Test : Test_Case) return AUnit.Message_String;

   procedure Register_Tests (Test : in out Test_Case);

   procedure Set_Up_Case (Test : in out Test_Case);

private

   type Test_Case is new AUnit.Test_Cases.Test_Case with null record;

end NATS.Options.Tests;
