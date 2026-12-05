--  Nats.KV -- a KeyValue bucket view over JetStream.
--
--  A Bucket wraps the C `kvStore` handle created from a live
--  Nats.JetStream.Context (which itself wraps the connection). Keep the
--  Context (and the Connection) alive for the whole life of the Bucket;
--  close the Bucket before the context.
--
--  As everywhere in the thick layer, the raising flavors raise Nats.Error
--  with the "[<Status_Code>]: <description>" contract; the async-get
--  callbacks are invoked from library threads (possibly before Get_Async
--  returns, and not serialized), so the handler object must be thread-safe
--  and must stay alive until the context is closed.
with Ada.Finalization;
with Ada.Streams;
with Interfaces;
use type Interfaces.Integer_64;
with NATS.JetStream;
with System;

package NATS.KV is

   ---------------------------------------------------------------
   --  Entries (read-only views over the C kvEntry; RAII).
   ---------------------------------------------------------------

   type Kv_Entry is limited private;

   --  True when this view wraps a live C entry (not a failed get).
   function Is_Null (E : Kv_Entry) return Boolean;

   function Key (E : Kv_Entry) return String;
   function Revision (E : Kv_Entry) return Interfaces.Unsigned_64;
   function Text (E : Kv_Entry) return String;
   --  The value as a byte array (copy). Use Value_Text for ASCII values.
   function Bytes (E : Kv_Entry) return Ada.Streams.Stream_Element_Array;

   ---------------------------------------------------------------
   --  A KeyValue bucket (wraps the C kvStore; RAII).
   ---------------------------------------------------------------

   type Bucket is new Ada.Finalization.Limited_Controlled with private;

   --  Binds to an existing bucket. Raises on failure (including
   --  Not_Found; use Create for a missing bucket, like the C example).
   procedure Open
     (B    : in out Bucket;
      Ctx  : in out JetStream.Context;
      Name : String);

   --  Creates a bucket (History_Count = number of values kept per key).
   --  Raises on failure (including the bucket already existing).
   procedure Create
     (B             : in out Bucket;
      Ctx           : in out JetStream.Context;
      Name          : String;
      Description   : String := "";
      History_Count : Interfaces.Unsigned_8 := 1;
      Max_Bytes     : Interfaces.Integer_64 := -1;
      Memory        : Boolean := False);

   function Is_Open (B : Bucket) return Boolean;

   --  Destroy the C store handle (also called by Finalize; unlike
   --  Connections.Disconnect this does NOT touch the server data).
   procedure Close (B : in out Bucket);

   ---------------------------------------------------------------
   --  Writing.
   ---------------------------------------------------------------

   --  Put a value for Key (string / byte-array flavors); raises on
   --  failure.
   procedure Put (B : in out Bucket; Key : String; Value : String);
   procedure Put
     (B     : in out Bucket;
      Key   : String;
      Value : Ada.Streams.Stream_Element_Array);

   ---------------------------------------------------------------
   --  Reading.
   ---------------------------------------------------------------

   --  Synchronous get. On Ok, the entry is transferred into `E` (null
   --  entry when the key does not exist -- check Is_Null). This flavor
   --  never raises. The previous content of E, if any, is destroyed.
   function Get
     (B    : in out Bucket;
      Key  : String;
      E    : in out Kv_Entry) return Status_Code;

   --  Synchronous get that raises on any failure (including Not_Found);
   --  the returned entry (possibly null) must be destroyed with
   --  Destroy_Entry.
   function Get (B : in out Bucket; Key : String) return Kv_Entry;

   ---------------------------------------------------------------
   --  Asynchronous get.
   ---------------------------------------------------------------

   type Get_Handler is limited interface;
   --  Invoked once per Get_Async call: with E set when the get succeeded
   --  (E is transient: copy out Text / Bytes inside the call), or E null
   --  with Code = Not_Found / Timeout / whatever the failure was (then Key
   --  is the requested key, as recorded at the Get_Async call).
   procedure On_Get
     (This : in out Get_Handler;
      Key  : String;
      E    : Kv_Entry;
      Code : Status_Code) is null;
   type Get_Handler_Access is access all Get_Handler'Class;

   --  Start an asynchronous get; the handler is invoked exactly once.
   --  The handler object must stay alive until the context is closed.
   procedure Get_Async
     (B       : in out Bucket;
      Key     : String;
      Handler : Get_Handler_Access);

   --  Delete the bucket (kv_DeleteKeyValue; the underlying JetStream
   --  stream and all its data are removed).
   procedure Delete_Bucket
     (Ctx  : in out JetStream.Context;
      Name : String);

   --  Outcome of the most recent operation on this bucket.
   function Last_Status (B : Bucket) return Status_Code;

private

   --  A transient view of one C kvEntry, owned by the caller. Limited (no
   --  implicit copy) and NOT controlled: it must be destroyed explicitly
   --  with Destroy_Entry (kvEntry_Destroy in the C API accepts NULL).
   type Kv_Entry is limited record
      Value : System.Address := System.Null_Address;
      Last  : Status_Code := Ok;
   end record;

   procedure Destroy_Entry (E : in out Kv_Entry);
   --  Destroy the C entry held by E, if any.

   type Bucket is new Ada.Finalization.Limited_Controlled with record
      --  The C kvStore pointer (or Null_Address).
      Value : System.Address := System.Null_Address;
      Last  : Status_Code := Ok;
   end record;
   overriding
   procedure Finalize (B : in out Bucket);

end NATS.KV;
