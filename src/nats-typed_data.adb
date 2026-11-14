--  Nats.Typed_Data body -- typed publish / request via the generic codec.
with Nats.Messages;
with Nats.Status_To_Thick;

package body Nats.Typed_Data is

   function Encode (Value : Data_Type) return Ada.Streams.Stream_Element_Array is
      Buf : Ada.Streams.Stream_Element_Array (1 .. Max_Size);
      last : Ada.Streams.Stream_Element_Offset;
   begin
      Serialize (Value, Buf, last);
      return Buf (Buf'First .. last);
   end Encode;

   function Decode (Data : Ada.Streams.Stream_Element_Array) return Data_Type is
      Value : Data_Type;
   begin
      Deserialize (Value, Data);
      return Value;
   end Decode;

   procedure Publish (C : in out Nats.Connection.Connection;
                      Subject : String; Value : Data_Type) is
      Enc : constant Ada.Streams.Stream_Element_Array := Encode (Value);
   begin
      Nats.Connection.Publish (C, Subject, Enc);
   end Publish;

   function Request (C : in out Nats.Connection.Connection;
                     Subject : String; Value : Data_Type; Timeout : Duration;
                     Reply : out Data_Type) return Nats.Status_Code is
      Enc  : constant Ada.Streams.Stream_Element_Array := Encode (Value);
      M    : Nats.Messages.Message;
      Code : Nats.Status_Code;
   begin
      Code := Nats.Connection.Request (C, Subject, Enc, Timeout, M);
      if Code = OK then
         Reply := Decode (M.Bytes);
      end if;
      return Code;
   end Request;

   procedure Request (C : in out Nats.Connection.Connection;
                      Subject : String; Value : Data_Type; Timeout : Duration;
                      Reply : out Data_Type) is

   begin
         Nats.Raise_On (Request (C, Subject, Value, Timeout, Reply));
   end Request;

end Nats.Typed_Data;
