with Ada.Long_Integer_Text_IO;
with Ada.Text_IO; use Ada.Text_IO;

procedure Nats.Tests.Main is
begin

   Put_Line (Get_Version);
   Ada.Long_Integer_Text_IO.Put (Get_Version_Number, Base => 16);
   New_Line;

end Nats.Tests.Main;
