------------------------------------------------------------------------------
--  NATS.Tests
--
--  Test case for the root NATS package: library initialisation, version
--  reporting, the Status_Code description table, the default URL constant,
--  and the thick-layer error-message contract.
------------------------------------------------------------------------------
with AUnit;
with AUnit.Test_Cases;

package NATS.Tests is

   type Test_Case is new AUnit.Test_Cases.Test_Case with private;

   function Name (Test : Test_Case) return AUnit.Message_String;

   procedure Register_Tests (Test : in out Test_Case);

   procedure Set_Up_Case (Test : in out Test_Case);

private

   type Test_Case is new AUnit.Test_Cases.Test_Case with null record;

end NATS.Tests;
