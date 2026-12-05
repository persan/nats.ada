------------------------------------------------------------------------------
--  NATS.Tests (body)
--
--  Test routines for the root NATS package.
------------------------------------------------------------------------------
with Ada.Exceptions;
with AUnit.Assertions;  use AUnit.Assertions;
with GNAT.Source_Info;
with NATS.Options;

package body NATS.Tests is

   Test_Case_Name : constant String := GNAT.Source_Info.Enclosing_Entity;

   function Name (Test : Test_Case) return AUnit.Message_String is
   begin
      return AUnit.Format (Test_Case_Name);
   end Name;

   procedure Set_Up_Case (Test : in out Test_Case) is
   begin
      --  Open the C library once before the case's tests; idempotent.
      NATS.Initialize (0);
   end Set_Up_Case;

   procedure Initialize_Succeeds (Test : in out AUnit.Test_Cases.Test_Case'Class);
   procedure Version_Strings     (Test : in out AUnit.Test_Cases.Test_Case'Class);
   procedure Version_Number      (Test : in out AUnit.Test_Cases.Test_Case'Class);
   procedure Description_Values  (Test : in out AUnit.Test_Cases.Test_Case'Class);
   procedure Description_Table   (Test : in out AUnit.Test_Cases.Test_Case'Class);
   procedure Default_Url         (Test : in out AUnit.Test_Cases.Test_Case'Class);
   procedure Error_Format        (Test : in out AUnit.Test_Cases.Test_Case'Class);

   procedure Register_Tests (Test : in out Test_Case) is
   begin
      AUnit.Test_Cases.Registration.Register_Routine
        (Test, Initialize_Succeeds'Access, "Initialize_Succeeds");
      AUnit.Test_Cases.Registration.Register_Routine
        (Test, Version_Strings'Access, "Version_Strings");
      AUnit.Test_Cases.Registration.Register_Routine
        (Test, Version_Number'Access, "Version_Number");
      AUnit.Test_Cases.Registration.Register_Routine
        (Test, Description_Values'Access, "Description_Values");
      AUnit.Test_Cases.Registration.Register_Routine
        (Test, Description_Table'Access, "Description_Table");
      AUnit.Test_Cases.Registration.Register_Routine
        (Test, Default_Url'Access, "Default_Url");
      AUnit.Test_Cases.Registration.Register_Routine
        (Test, Error_Format'Access, "Error_Format");
   end Register_Tests;

   ----------------------
   -- Initialize_Succeeds --
   ----------------------
   procedure Initialize_Succeeds (Test : in out AUnit.Test_Cases.Test_Case'Class) is
      pragma Unreferenced (Test);
   begin
      --  Must not raise; the C library initialises cleanly on a fresh process.
      NATS.Initialize (0);
   end Initialize_Succeeds;

   -------------------
   -- Version_Strings --
   -------------------
   procedure Version_Strings (Test : in out AUnit.Test_Cases.Test_Case'Class) is
      pragma Unreferenced (Test);
      V : constant String := NATS.Get_Version;
   begin
      Assert (V'Length > 0,
              "Get_Version returns a non-empty string (got """ & V & """)");
      pragma Warnings (Off, "condition is always True");
      Assert (NATS.Version = "3.15.0",
              "Version constant is ""3.15.0"" (got """ & NATS.Version & """)");
      pragma Warnings (On, "condition is always True");
   end Version_Strings;

   --------------------
   -- Version_Number --
   --------------------
   procedure Version_Number (Test : in out AUnit.Test_Cases.Test_Case'Class) is
      pragma Unreferenced (Test);
      N : constant Long_Integer := NATS.Get_Version_Number;
   begin
      Assert (N > 0, "Get_Version_Number > 0 (got " & Long_Integer'Image (N) & ")");
      pragma Warnings (Off, "condition is always True");
      Assert (NATS.VersionNumber = 16#03_0F_00#,
              "VersionNumber constant = 16#03_0F_00# (got "
              & Long_Integer'Image (NATS.VersionNumber) & ")");
      pragma Warnings (On, "condition is always True");
   end Version_Number;

   ----------------------
   -- Description_Values --
   ----------------------
   procedure Description_Values (Test : in out AUnit.Test_Cases.Test_Case'Class) is
      pragma Unreferenced (Test);
   begin
      Assert (NATS.Description (NATS.Ok) = "OK",
              "Description(Ok) = ""OK"" (got """ & NATS.Description (NATS.Ok) & """)");
      Assert (NATS.Description (NATS.Timeout) = "Timeout",
              "Description(Timeout) = ""Timeout"" (got """
              & NATS.Description (NATS.Timeout) & """)");
   end Description_Values;

   ---------------------
   -- Description_Table --
   ---------------------
   procedure Description_Table (Test : in out AUnit.Test_Cases.Test_Case'Class) is
      pragma Unreferenced (Test);
   begin
      --  Every real status code maps to a non-empty NATS-supplied text.
      --  Max_Status_Value is the enum sentinel (not a real status) and has
      --  no text entry in the C library, so it is excluded from the loop.
      for I in 0 .. NATS.Status_Code'Pos (NATS.Max_Status_Value) - 1 loop
         declare
            C : constant NATS.Status_Code := NATS.Status_Code'Val (I);
         begin
            Assert (NATS.Description (C)'Length > 0,
                    "Description (" & NATS.Status_Code'Image (C)
                    & ") is non-empty");
         end;
      end loop;
   end Description_Table;

   -----------------
   -- Default_Url --
   -----------------
   procedure Default_Url (Test : in out AUnit.Test_Cases.Test_Case'Class) is
      pragma Unreferenced (Test);
   begin
      pragma Warnings (Off, "condition is always True");
      Assert (NATS.NATS_DEFAULT_URL = "nats://localhost:4222",
              "NATS_DEFAULT_URL = ""nats://localhost:4222"" (got """
              & NATS.NATS_DEFAULT_URL & """)");
      pragma Warnings (On, "condition is always True");
   end Default_Url;

   ----------------
   -- Error_Format --
   ----------------
   procedure Error_Format (Test : in out AUnit.Test_Cases.Test_Case'Class) is
      pragma Unreferenced (Test);
      Opts : NATS.Options.Option;
      Msg  : String (1 .. 512);
      Len  : Natural := 0;
      Err  : Boolean := False;
   begin
      --  With a TLS-off C library, SetSecure raises NATS_Error. The message
      --  must follow the thick-layer contract "[<Code>]: <description>".
      begin
         NATS.Options.SetSecure (Opts, True);
      exception
         when E : NATS.NATS_Error =>
            Err := True;
            declare
               T : constant String := Ada.Exceptions.Exception_Message (E);
            begin
               Len := T'Length;
               Msg (1 .. Len) := T;
            end;
      end;

      Assert (Err, "SetSecure on a TLS-off library raised NATS_Error");
      if Err then
         declare
            Got : constant String := Msg (1 .. Len);
            Exp : constant String :=
              "[" & NATS.Status_Code'Image (NATS.Illegal_State)
              & "]: " & NATS.Description (NATS.Illegal_State);
         begin
            Assert (Got = Exp,
                    "NATS_Error message follows ""[<Code>]: <desc>"" "
                    & "(got """ & Got & """, expected """ & Exp & """)");
         end;
      end if;
   end Error_Format;

end NATS.Tests;
