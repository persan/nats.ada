------------------------------------------------------------------------------
--  NATS.Test_Harness.Suits  (body)
--
--  Each builder heap-allocates a fresh suite via AUnit.Test_Suites.New_Suite
--  and adds concrete test-case instances. The returned suite (and its test
--  cases) live on the heap for the life of the program, which is exactly what
--  AUnit.Test_Suites expects (it stores access values in its container).
------------------------------------------------------------------------------
with NATS.Tests;
with NATS.Options.Tests;

package body NATS.Test_Harness.Suits is

   pragma Warnings (Off, "*anonymous access type allocator");
   --  The allocator warnings are deliberate here: AUnit owns the test
   --  cases for the life of the program, so the anonymous allocators
   --  passed to Add_Test are exactly the intended pattern.


   function Root_Suite return AUnit.Test_Suites.Access_Test_Suite is
      S : constant AUnit.Test_Suites.Access_Test_Suite
        := AUnit.Test_Suites.New_Suite;
   begin
      S.Add_Test (new NATS.Tests.Test_Case);
      return S;
   end Root_Suite;

   function Options_Suite return AUnit.Test_Suites.Access_Test_Suite is
      S : constant AUnit.Test_Suites.Access_Test_Suite
        := AUnit.Test_Suites.New_Suite;
   begin
      S.Add_Test (new NATS.Options.Tests.Test_Case);
      return S;
   end Options_Suite;

   function All_Suites return AUnit.Test_Suites.Access_Test_Suite is
      S : constant AUnit.Test_Suites.Access_Test_Suite
        := AUnit.Test_Suites.New_Suite;
   begin
      S.Add_Test (new NATS.Tests.Test_Case);
      S.Add_Test (new NATS.Options.Tests.Test_Case);
      return S;
   end All_Suites;

   pragma Warnings (On, "*anonymous access type allocator");

end NATS.Test_Harness.Suits;
