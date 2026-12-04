------------------------------------------------------------------------------
--  NATS.Test_Harness.Suits
--
--  Test-suite builders for the NATS Ada bindings. Each function returns a
--  fresh heap-allocated AUnit suite containing the named test case(s). The
--  AUnit framework auto-registers the test routines when the suite is run
--  (AUnit.Test_Cases.Run calls Register_Tests), so the builders only have to
--  allocate the concrete cases and add them.
------------------------------------------------------------------------------
with AUnit.Test_Suites;

package NATS.Test_Harness.Suits is

   function Root_Suite return AUnit.Test_Suites.Access_Test_Suite;
   --  Suite holding the root NATS.Tests case.

   function Options_Suite return AUnit.Test_Suites.Access_Test_Suite;
   --  Suite holding the NATS.Options.Tests case.

   function All_Suites return AUnit.Test_Suites.Access_Test_Suite;
   --  Suite holding every test case (root + options).

end NATS.Test_Harness.Suits;
