with Ada.Long_Integer_Text_IO;
with Ada.Text_IO; use Ada.Text_IO;

procedure Nats.Tests.Main is
begin
   Put_Line (GetVersion);
   Ada.Long_Integer_Text_IO.Put (GetVersionNumber, Base => 16);
   New_Line;

end Nats.Tests.Main;
