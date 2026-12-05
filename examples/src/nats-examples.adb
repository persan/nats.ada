with Ada.Text_IO;

package body NATS.Examples is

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

   protected body Results_Queue is
      procedure Push
        (Key : String; Revision : Interfaces.Unsigned_64; Val : String;
         Code : Status_Code)
      is
      begin
         if Tail < Slots'Length then
            Slots (Tail + 1) :=
              (Valid => True,
               Key   => Ada.Strings.Unbounded.To_Unbounded_String (Key),
               Rev   => Revision,
               Value => Ada.Strings.Unbounded.To_Unbounded_String (Val),
               Code  => Code);
            Tail    := Tail + 1;
            Pending := Pending + 1;
         end if;
      end Push;

      entry Pop (Out_It : out KV_Get_Result) when Pending > 0 is
      begin
         Out_It := Slots (Head + 1);
         Slots (Head + 1).Valid := False;
         Head    := Head + 1;
         Pending := Pending - 1;
      end Pop;
   end Results_Queue;

   overriding
   procedure On_Get
     (This     : in out KV_Get_Handler;
      Key      : String;
      E        : NATS.KV.Kv_Entry;
      Code     : Status_Code)
   is
      pragma Unreferenced (This);
   begin
      if not NATS.KV.Is_Null (E) then
         Results_Queue.Push
           (Key, NATS.KV.Revision (E), NATS.KV.Text (E), Code);
      else
         Results_Queue.Push (Key, 0, "", Code);
      end if;
   end On_Get;

end NATS.Examples;
