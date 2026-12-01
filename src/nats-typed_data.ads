--  Nats.Typed_Data -- generic: typed publish / request over a user codec.
--
--  Instantiate with your payload type and two codec operations:
--    * Serialize  : fill a buffer (at least Max_Size elements) and report the
--                   number of bytes used (<= Max_Size).
--    * Deserialize: read `Length` bytes from a buffer into a value.
--
--  All buffer handling uses fixed-size storage bounded by Max_Size, so no
--  dynamic sizing is needed at the call sites. The published / requested wire
--  form is exactly the bytes your codec produces.
with Ada.Streams;
with NATS.Connections;

generic
   type Data_Type is private;
   --  Maximum size, in bytes, of a serialized `Data_Type`.
   Max_Size : Ada.Streams.Stream_Element_Offset;
   --  Serialize `Value` into `Buffer` and set `Length` to the bytes used.
   with
     procedure Serialize
       (Value  : Data_Type;
        Buffer : in out Ada.Streams.Stream_Element_Array;
        Last : out Ada.Streams.Stream_Element_Offset) is <>;
   --  Deserialize `Length` bytes from `Buffer` into `Value`.
   with
     procedure Deserialize
       (Value  : out Data_Type;
        Buffer : Ada.Streams.Stream_Element_Array) is <>;

package NATS.Typed_Data
is

   --  Round-trip helpers (thin wrappers over the codec).
   function Encode (Value : Data_Type) return Ada.Streams.Stream_Element_Array;
   function Decode (Data : Ada.Streams.Stream_Element_Array) return Data_Type;

   --  Typed publish: Encode(Value) is published on `Subject`.
   procedure Publish
     (C       : in out NATS.Connections.Connection;
      Subject : String;
      Value   : Data_Type);

   --  Typed request: Encode(Value) is sent to `Subject`; the reply payload is
   --  Decode'd into `Reply`. Function flavor never raises; procedure flavor
   --  raises Nats.Error on any non-Ok outcome.
   function Request
     (C       : in out NATS.Connections.Connection;
      Subject : String;
      Value   : Data_Type;
      Timeout : Duration;
      Reply   : out Data_Type) return NATS.Status_Code;
   procedure Request
     (C       : in out NATS.Connections.Connection;
      Subject : String;
      Value   : Data_Type;
      Timeout : Duration;
      Reply   : out Data_Type);

end NATS.Typed_Data;
