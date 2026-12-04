------------------------------------------------------------------------------
--  Nats.JetStream.Tests
--
--  Test case for the Nats.JetStream package: context lifecycle, publishing
--  with acknowledgement, pull subscriptions, stream / consumer management,
--  direct message retrieval and account usage -- all against a live
--  JetStream-enabled nats-server on the default URL (localhost:4222).
------------------------------------------------------------------------------
with AUnit;
with AUnit.Test_Cases;

package NATS.JetStream.Tests is

   type Test_Case is new AUnit.Test_Cases.Test_Case with private;

   function Name (Test : Test_Case) return AUnit.Message_String;

   procedure Register_Tests (Test : in out Test_Case);

   procedure Set_Up_Case (Test : in out Test_Case);

private

   type Test_Case is new AUnit.Test_Cases.Test_Case with null record;

end NATS.JetStream.Tests;