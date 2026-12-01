--  Nats.Typed_Data body -- typed publish / request via the generic codec.
with NATS.Messages;

package body NATS.Typed_Data is

   function Encode (Value : Data_Type) return Ada.Streams.Stream_Element_Array
   is
      Buf  : Ada.Streams.Stream_Element_Array (1 .. Max_Size);
      last : Ada.Streams.Stream_Element_Offset;
   begin
      Serialize (Value, Buf, last);
      return Buf (Buf'First .. last);
   end Encode;

   function Decode (Data : Ada.Streams.Stream_Element_Array) return Data_Type
   is
      Value : Data_Type;
   begin
      Deserialize (Value, Data);
      return Value;
   end Decode;

   procedure Publish
     (C       : in out NATS.Connections.Connection;
      Subject : String;
      Value   : Data_Type)
   is
      Enc : constant Ada.Streams.Stream_Element_Array := Encode (Value);
   begin
      C.Publish (Subject, Enc);
   end Publish;

   function Request
     (C       : in out NATS.Connections.Connection;
      Subject : String;
      Value   : Data_Type;
      Timeout : Duration;
      Reply   : out Data_Type) return NATS.Status_Code
   is
      Enc  : constant Ada.Streams.Stream_Element_Array := Encode (Value);
      M    : NATS.Messages.Message;
      Code : NATS.Status_Code;
   begin
      Code := C.Request (Subject, Enc, Timeout, M);
      if Code = Ok then
         Reply := Decode (M.Bytes);
      end if;
      return Code;
   end Request;

   procedure Request
     (C       : in out NATS.Connections.Connection;
      Subject : String;
      Value   : Data_Type;
      Timeout : Duration;
      Reply   : out Data_Type) is

   begin
      --  Raise_On
      --    (C.Request
      --       (Subject     => Subject,
      --        Data        => Value'Address,
      --        Data_Length => Value'Size / Ada.Streams.Stream_Element'Size,
      --        Timeout     => Timeout,
      --        Reply       => Reply));
      null;
   end Request;

end NATS.Typed_Data;
