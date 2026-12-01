--  Nats.Message -- a NATS message (received or to be published).
--
--  A Message is a lightweight, zero-copy VIEW over the C `natsMsg` that owns
--  the payload buffer. Subject / Reply_To / Data point into that buffer and
--  are valid only while the Message is alive. If you need the data to outlive
--  the message, copy it out via Bytes / Text (the Headers accessor returns a
--  materialized copy).
--
--  Payload accessors come in the "data flavors" (design branch 5):
--    * Data_Address + Data_Length : raw zero-copy pointer (System.Address)
--    * Bytes : a copied Stream_Element_Array
--    * Text  : a copied String
--    * (typed) : the generic Nats.Typed_Data package (Encode/Decode/...)
--
--  The thin-layer types never appear in this spec: the stored handle is the
--  standard `System.Address` type.
with Ada.Streams;
with NATS.Headers;
with System;
private with Ada.Finalization;
private with Ada.Strings.Text_Buffers;

package NATS.Messages is

   type Message is tagged limited private;
   Empty_Message : constant Message;
   --  True when this view wraps a live C message (not a null/destroyed one).
   function Is_Null (M : Message) return Boolean;

   --  Subject fields.
   function Subject (M : Message) return String;
   --  The reply-to subject, "" when the message carries none.
   function Reply_To (M : Message) return String;
   function Has_Reply (M : Message) return Boolean;

   --  Data, flavor 1: zero-copy raw pointer (valid while M is alive).
   function Data_Address (M : Message) return System.Address;
   --  Number of bytes in the payload.
   function Data_Length (M : Message) return Ada.Streams.Stream_Element_Count;
   --  Data, flavor 2: a copy of the payload as a byte array.
   function Bytes (M : Message) return Ada.Streams.Stream_Element_Array;
   --  Data, flavor 3: a copy of the payload as a String.
   function Text (M : Message) return String;

   --  Headers (materialized copy). Empty when the message has none.
   function Headers (M : Message) return NATS.Headers.Headers;

   --  True when the server sent this as a "no responders" message.
   function Is_No_Responders (M : Message) return Boolean;

   --  Internal factory used by Nats.Subscription / Nats.Connection.
   --  `Handle` is a System.Address (a standard type), never a Low_Level one.
   --  Owned => True  : the Message takes ownership and frees the C msg when it
   --                   is finalized (the "pull" model).
   --  Owned => False : the C library owns the msg (the "push" model); do not
   --                 free it.

   procedure Clear (M : in out Message);
   procedure Set (M : in out Message; Value : NATSMsg_Access; Owned : Boolean);
private
   type Message is new Ada.Finalization.Limited_Controlled with record
      C_Msg : NATSMsg_Access := null;
      Owned : Boolean := False;
   end record
   with Put_Image => put_image;
   procedure Put_Image
     (S : in out Ada.Strings.Text_Buffers.Root_Buffer_Type'Class; V : Message);

   overriding
   procedure Finalize (M : in out Message);

   Empty_Message : constant Message :=
     (Ada.Finalization.Limited_Controlled with others => <>);

end NATS.Messages;
