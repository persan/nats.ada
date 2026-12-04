------------------------------------------------------------------------------
--  NATS.Tests (Register_Tests subunit)
------------------------------------------------------------------------------
separate (NATS.Tests)
procedure Register_Tests (Test : in out Test_Case) is
   use AUnit.Test_Cases.Registration;
begin
   Register_Routine (Test, Initialize_Succeeds'Access,
                     "Initialize_Succeeds");
   Register_Routine (Test, Version_Strings'Access,
                     "Version_Strings");
   Register_Routine (Test, Version_Number'Access,
                     "Version_Number");
   Register_Routine (Test, Description_Values'Access,
                     "Description_Values");
   Register_Routine (Test, Description_Table'Access,
                     "Description_Table");
   Register_Routine (Test, Default_Url'Access,
                     "Default_Url");
   Register_Routine (Test, Error_Format'Access,
                     "Error_Format");
end Register_Tests;
