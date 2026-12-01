with Ada.Text_IO;

package body NATS.Examples is
   use Ada.Calendar;

   procedure Print_Perf
     (Label : String; Count : Natural; Start : Ada.Calendar.Time)
   is
      MS   : constant Duration := Ada.Calendar.Clock - Start;
      Rate : Natural := 0;
   begin
      if MS > 0.0 then
         Rate := Integer (Long_Float (Count) / Long_Float (MS));
      end if;

      Ada.Text_IO.Put_Line
        (f"{Label} {Count} messages in {MS} seconds ({Rate} msgs/sec)");
   end Print_Perf;

end NATS.Examples;
