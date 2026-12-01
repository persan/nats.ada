--  Nats.Headers -- a value type carrying a set of NATS message headers.
--
--  Storage is a flat, ordered vector of alternating key/value strings:
--      K1, V1, K2, V2, K3, V3, ...
--  This preserves wire order and supports multi-valued headers (the same
--  key may appear several times, each with its own value). The order of
--  (Key, Value) pairs is the materialized order (grouped by key, keys in
--  first-seen order) when produced from a received message.
with NATS.String_Vectors;
package NATS.Headers is

   --  A vector of header strings (also the return type of Get_All).

   type Headers is tagged private;

   --  Construction
   function New_Header return Headers;
   function New_Header (Key : String; Value : String) return Headers;

   --  Mutators
   procedure Append (H : in out Headers; Key : String; Value : String);
   --  Replace every value stored for Key with the single Value. If Key is
   --  absent it is appended.
   procedure Set (H : in out Headers; Key : String; Value : String);
   procedure Clear (H : in out Headers);

   --  Accessors
   function Count (H : Headers) return Natural;
   --  Number of (Key, Value) entries.
   function Is_Empty (H : Headers) return Boolean;

   function Key (H : Headers; Index : Positive) return String;
   function Value (H : Headers; Index : Positive) return String;
   --  Index runs 1 .. Count; Key(I) is the I-th key, Value(I) its value.

   function Has (H : Headers; Key : String) return Boolean;
   --  The first value stored for Key; raises Constraint_Error if Key is absent.
   function Get (H : Headers; Key : String) return String;
   --  Every value stored for Key (in order); empty vector if Key is absent.
   function Get_All (H : Headers; Key : String) return String_Vectors.Vector;

   --  For internal use by Nats.Message: expose the raw flat vector (K,V,...).
   function Flat (H : Headers) return String_Vectors.Vector;

private

   type Headers is tagged record
      Entries : String_Vectors.Vector;  -- flat: K1, V1, K2, V2, ...
   end record;

end NATS.Headers;
