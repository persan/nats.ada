with Ada.Text_IO;
with NATS;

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

   ---------------------------------------------------------------------
   --  Demo handler objects (see the package spec).
   ---------------------------------------------------------------------

   protected body AT_State is
      procedure Msg is
      begin
         Count := Count + 1;
      end Msg;

      procedure Timed_Out is
      begin
         Expired := True;
      end Timed_Out;

      function Done (Total : Natural) return Boolean is
        (Expired or else Count >= Total);
   end AT_State;

   overriding
   procedure On_Data (This : in out AT_Handler; Msg : Messages.Message) is
      pragma Unreferenced (This);
   begin
      Ada.Text_IO.Put_Line (f"Received msg: {Msg.Subject} - '{Msg.Text}'");
      AT_State.Msg;
   end On_Data;

   overriding
   procedure On_Error
     (This : in out AT_Handler; Code : Status_Code; Text : String)
   is
      pragma Unreferenced (This);
   begin
      Ada.Text_IO.Put_Line (f"Handler error: {Code'Image} - {Text}");
      if Code = NATS.Timeout then
         Ada.Text_IO.Put_Line
           ("Subscription timed-out, destroying subscription");
         AT_State.Timed_Out;
      end if;
   end On_Error;

   overriding
   procedure On_Closed
     (This : in out Connect_Closed_Handler; Error : String)
   is
      pragma Unreferenced (This);
   begin
      Ada.Text_IO.Put_Line (f"Connect failed: {Error}");
   end On_Closed;

   Connect_Count_Value : Natural := 0;

   overriding
   procedure On_Data
     (This : in out Connect_Sub_Handler; Msg : Messages.Message)
   is
      pragma Unreferenced (This);
   begin
      Ada.Text_IO.Put_Line (f"Received msg: {Msg.Subject} - '{Msg.Text}'");
      Connect_Count_Value := Connect_Count_Value + 1;
   end On_Data;

   function Connect_Count return Natural is (Connect_Count_Value);

end NATS.Examples;
