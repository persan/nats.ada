--  Nats.KV (body) -- C interop for the KeyValue buckets.
--
--  Same recipe as the other thick packages: raw System.Address handles in
--  the spec records, Low_Level calls confined here, statuses mapped via
--  Nats.Status_To_Thick and raised with the standard message. The
--  JetStream context's private jsCtx pointer is reached through the
--  tagged-record layout (the same confined trick Nats.JetStream uses to
--  reach the connection), and the KV test suite validates it end-to-end.
with Ada.Strings.Unbounded;
with Ada.Unchecked_Conversion;
with Interfaces.C;
with Interfaces.C.Strings;
with NATS.Low_Level.nats_nats_h;
with NATS.Low_Level.nats_status_h;
with NATS.Status_To_Thick;
with System.Storage_Elements;

package body NATS.KV is

   package LL  renames NATS.Low_Level.nats_nats_h;
   package LST renames NATS.Low_Level.nats_status_h;

   use Ada.Strings.Unbounded;
   use type LST.natsStatus;
   use type Interfaces.C.int;
   use type System.Address;

   use Interfaces.C.Strings;

   ---------------------------------------------------------------
   --  Error handling
   ---------------------------------------------------------------

   procedure Check (B : in out Bucket; St : LST.natsStatus) is
      Code : constant Status_Code := NATS.Status_To_Thick (St);
   begin
      B.Last := Code;
      if Code /= Ok then
         declare
            Text : constant String :=
              "[" & Code'Image & "]: " & Code.Description;
            Err_St2 : aliased LST.natsStatus := LST.NATS_OK;
            Err     : constant chars_ptr :=
              LL.nats_GetLastError (Err_St2'Access);
            Detail  : constant String :=
              (if Err = Null_Ptr then "" else Err.Value);
            Full    : constant String :=
              (if Detail = "" or Detail = Text
               then Text else Text & ": " & Detail);
         begin
            raise NATS_Error with Full;
         end;
      end if;
   end Check;

   procedure Check_Open (B : Bucket) is
   begin
      if not B.Is_Open then
         raise NATS_Error with "KeyValue bucket is not open";
      end if;
   end Check_Open;

   ---------------------------------------------------------------
   --  C-side plumbing
   ---------------------------------------------------------------

   --  The C kvStore/kvEntry handles as access values.
   type C_KvStore_Access is access all LL.kvStore
   with Storage_Size => 0;
   type C_KvEntry_Access is access all LL.kvEntry
   with Storage_Size => 0;
   function To_Kv is new
     Ada.Unchecked_Conversion (System.Address, C_KvStore_Access);
   function To_Entry is new
     Ada.Unchecked_Conversion (System.Address, C_KvEntry_Access);
   function As_Adr is new
     Ada.Unchecked_Conversion (C_KvEntry_Access, System.Address);

   --  The JetStream context pointer as a typed handle.
   type C_JsCtx_Access is access all LL.jsCtx with Storage_Size => 0;
   function To_Js_Ctx is new
     Ada.Unchecked_Conversion (System.Address, C_JsCtx_Access);

   ---------------------------------------------------------------
   --  Access to the JetStream context's jsCtx pointer.
   --
   --  Nats.KV is not a child of Nats.JetStream and cannot reach that
   --  Context's private record by name; as in Nats.JetStream (for the
   --  connection), the tagged-record layout is used: offset 0 is the tag
   --  slot and the context pointer immediately follows it. The KV test
   --  suite validates this end-to-end.
   ---------------------------------------------------------------

   type Js_Cell_Access is access all System.Address
   with Storage_Size => 0;
   function As_Js_Cell is new
     Ada.Unchecked_Conversion (System.Address, Js_Cell_Access);

   function Js_Of (Ctx : in out JetStream.Context) return System.Address is
      use type System.Storage_Elements.Integer_Address;
      Tag_Slot : constant System.Storage_Elements.Integer_Address :=
        System.Storage_Elements.Integer_Address
          (System.Address'Size / System.Storage_Unit);
      P : constant System.Storage_Elements.Integer_Address :=
        System.Storage_Elements.To_Integer (Ctx'Address) + Tag_Slot;
   begin
      if not Ctx.Is_Open then
         raise NATS_Error with "JetStream context is not open";
      end if;
      return As_Js_Cell (System.Storage_Elements.To_Address (P)).all;
   end Js_Of;

   --  Read one byte out of a raw C buffer.
   function Char_Ptr_To_U8
     (Data : System.Address; Off : Natural) return Interfaces.Unsigned_8
   is
      use type System.Storage_Elements.Integer_Address;
      type U8_Ptr is access all Interfaces.Unsigned_8
      with Storage_Size => 0;
      function Cast is new Ada.Unchecked_Conversion
        (System.Address, U8_Ptr);
   begin
      return Cast (System.Storage_Elements.To_Address
                     (System.Storage_Elements.To_Integer (Data)
                        + System.Storage_Elements.Integer_Address (Off))).all;
   end Char_Ptr_To_U8;

   ---------------------------------------------------------------
   --  Async-get handler bridging (closure box pool).
   ---------------------------------------------------------------

   type Get_Box is record
      Handler : Get_Handler_Access;
      Key     : Ada.Strings.Unbounded.Unbounded_String;
   end record;

   Get_Boxes : array (1 .. 32) of Get_Box;

   type Get_Box_Access is access all Get_Box;
   function As_Box is new
     Ada.Unchecked_Conversion (System.Address, Get_Box_Access);

   procedure Get_Bridge
     (KV      : access LL.kvStore;
      E       : access LL.kvEntry;
      St      : LST.natsStatus;
      Closure : System.Address)
   with Convention => C;

   procedure Get_Bridge
     (KV      : access LL.kvStore;
      E       : access LL.kvEntry;
      St      : LST.natsStatus;
      Closure : System.Address)
   is
      pragma Unreferenced (KV);
      Code   : constant Status_Code := NATS.Status_To_Thick (St);
      Actual : Kv_Entry;
   begin
      if As_Box (Closure).Handler /= null then
         if E /= null then
            Actual.Value := As_Adr (C_KvEntry_Access (E));
         end if;
         --  The requested key travels with the closure box, so a failed
         --  async get still reports which key it was for.
         As_Box (Closure).Handler.On_Get
           (To_String (As_Box (Closure).Key), Actual, Code);
      end if;
      --  The C example gives the entry ownership to the callback: destroy
      --  it here, after the handler had its (transient) look.
      LL.kvEntry_Destroy (E);
   end Get_Bridge;

   ---------------------------------------------------------------
   --  Kv_Entry bodies
   ---------------------------------------------------------------

   procedure Destroy_Entry (E : in out Kv_Entry) is
   begin
      if E.Value /= System.Null_Address then
         LL.kvEntry_Destroy (To_Entry (E.Value));
         E.Value := System.Null_Address;
      end if;
   end Destroy_Entry;

   function Is_Null (E : Kv_Entry) return Boolean is
     (E.Value = System.Null_Address);

   function Key (E : Kv_Entry) return String is
   begin
      if not Is_Null (E) then
         declare
            P : constant chars_ptr := LL.kvEntry_Key (To_Entry (E.Value));
         begin
            if P /= Null_Ptr then
               return P.Value;
            end if;
         end;
      end if;
      return "";
   end Key;

   function Revision (E : Kv_Entry) return Interfaces.Unsigned_64 is
   begin
      if not Is_Null (E) then
         return LL.kvEntry_Revision (To_Entry (E.Value));
      end if;
      return 0;
   end Revision;

   function Bytes (E : Kv_Entry) return Ada.Streams.Stream_Element_Array is
   begin
      if not Is_Null (E) then
         declare
            Data : constant System.Address := LL.kvEntry_Value (To_Entry (E.Value));
            Len  : constant Interfaces.C.int := LL.kvEntry_ValueLen (To_Entry (E.Value));
         begin
            if Data /= System.Null_Address and then Len > 0 then
               return R : Ada.Streams.Stream_Element_Array
                               (1 .. Ada.Streams.
                                      Stream_Element_Offset (Len))
               do
                  for J in R'Range loop
                     R (J) :=
                       Ada.Streams.Stream_Element
                         (Char_Ptr_To_U8
                            (Data, Natural (J) - Natural (R'First)));
                  end loop;
               end return;
            end if;
         end;
      end if;
      return [1 .. 0 => 0];
   end Bytes;

   function Text (E : Kv_Entry) return String is
   begin
      if not Is_Null (E) then
         declare
            P : constant chars_ptr := LL.kvEntry_ValueString (To_Entry (E.Value));
         begin
            if P /= Null_Ptr then
               return P.Value;
            end if;
         end;
      end if;
      return "";
   end Text;

   ---------------------------------------------------------------
   --  Bucket bodies
   ---------------------------------------------------------------

   function Is_Open (B : Bucket) return Boolean is
     (B.Value /= System.Null_Address);

   --  Bind to an existing bucket (js_KeyValue store pointer-out).
   procedure Open
     (B    : in out Bucket;
      Ctx  : in out JetStream.Context;
      Name : String)
   is
      KV_Cell : System.Address := System.Null_Address;
      Name_C  : chars_ptr := New_String (Name);
   begin
      Close (B);
      Check
        (B,
         LL.js_KeyValue (KV_Cell'Address, To_Js_Ctx (Js_Of (Ctx)), Name_C));
      B.Value := KV_Cell;
      Name_C.Free;
   end Open;

   procedure Create
     (B             : in out Bucket;
      Ctx           : in out JetStream.Context;
      Name          : String;
      Description   : String := "";
      History_Count : Interfaces.Unsigned_8 := 1;
      Max_Bytes     : Interfaces.Integer_64 := -1;
      Memory        : Boolean := False)
   is
      KV_Cell : System.Address := System.Null_Address;
      Cfg_LL  : aliased LL.kvConfig;
      Name_C  : chars_ptr := New_String (Name);
      Desc_C  : chars_ptr := Null_Ptr;
   begin
      Close (B);
      Check (B, LL.kvConfig_Init (Cfg_LL'Access));
      Cfg_LL.Bucket := Name_C;
      if Description /= "" then
         Desc_C := New_String (Description);
         Cfg_LL.Description := Desc_C;
      end if;
      Cfg_LL.History := History_Count;
      Cfg_LL.MaxBytes := Max_Bytes;
      Cfg_LL.StorageType :=
        (if Memory then LL.js_MemoryStorage else LL.js_FileStorage);
      Check
        (B,
         LL.js_CreateKeyValue
           (KV_Cell'Address, To_Js_Ctx (Js_Of (Ctx)), Cfg_LL'Access));
      B.Value := KV_Cell;
      Name_C.Free;
      Free (Desc_C);
   end Create;

   procedure Close (B : in out Bucket) is
   begin
      if B.Is_Open then
         LL.kvStore_Destroy (To_Kv (B.Value));
         B.Value := System.Null_Address;
      end if;
      B.Last := Ok;
   end Close;

   overriding
   procedure Finalize (B : in out Bucket) is
   begin
      Close (B);
   end Finalize;

   function Last_Status (B : Bucket) return Status_Code is (B.Last);

   procedure Delete_Bucket
     (Ctx  : in out JetStream.Context;
      Name : String)
   is
      Code   : Status_Code;
      Name_C : chars_ptr := New_String (Name);
   begin
      Code := NATS.Status_To_Thick
        (LL.js_DeleteKeyValue (To_Js_Ctx (Js_Of (Ctx)), Name_C));
      Name_C.Free;
      if Code /= Ok then
         raise NATS_Error
           with "[" & Code'Image & "]: " & Code.Description;
      end if;
   end Delete_Bucket;

   procedure Put (B : in out Bucket; Key : String; Value : String) is
      Rev    : aliased Interfaces.Unsigned_64 := 0;
      Key_C  : chars_ptr := New_String (Key);
      Data_C : chars_ptr := New_String (Value);
   begin
      Check_Open (B);
      Check
        (B,
         LL.kvStore_PutString
           (Rev'Access, To_Kv (B.Value), Key_C, Data_C));
      Key_C.Free;
      Data_C.Free;
   end Put;

   procedure Put
     (B     : in out Bucket;
      Key   : String;
      Value : Ada.Streams.Stream_Element_Array)
   is
      Rev   : aliased Interfaces.Unsigned_64 := 0;
      Key_C : chars_ptr := New_String (Key);
   begin
      Check_Open (B);
      Check
        (B,
         LL.kvStore_Put
           (Rev'Access,
            To_Kv (B.Value),
            Key_C,
            Value'Address,
            Interfaces.C.int (Value'Length)));
      Key_C.Free;
   end Put;

   function Get
     (B    : in out Bucket;
      Key  : String;
      E    : in out Kv_Entry) return Status_Code
   is
      Entry_Cell : System.Address := System.Null_Address;
      Key_C      : chars_ptr := New_String (Key);
      Code       : Status_Code;
   begin
      Check_Open (B);
      --  Destroy any previously held entry before overwriting E.
      Destroy_Entry (E);
      Code := NATS.Status_To_Thick
        (LL.kvStore_Get (Entry_Cell'Address, To_Kv (B.Value), Key_C));
      B.Last := Code;
      if Code = Ok and then Entry_Cell /= System.Null_Address then
         E.Value := Entry_Cell;
      end if;
      Key_C.Free;
      return Code;
   end Get;

   function Get (B : in out Bucket; Key : String) return Kv_Entry is
      U    : Kv_Entry;
      Code : Status_Code;
   begin
      Code := Get (B, Key, U);
      if Code /= Ok then
         Destroy_Entry (U);
         raise NATS_Error
           with "[" & Code'Image & "]: " & Code.Description;
      end if;
      return R : Kv_Entry do
         R.Value := U.Value;
         U.Value := System.Null_Address;  -- ownership transfer
      end return;
   end Get;

   procedure Get_Async
     (B       : in out Bucket;
      Key     : String;
      Handler : Get_Handler_Access)
   is
      Key_C : chars_ptr := New_String (Key);
      Index : Natural := 0;
   begin
      Check_Open (B);
      if Handler = null then
         raise NATS_Error with "null KeyValue get handler";
      end if;
      for I in Get_Boxes'Range loop
         if Get_Boxes (I).Handler = null then
            Index := I;
            exit;
         end if;
      end loop;
      if Index = 0 then
         raise NATS_Error
           with "no free KeyValue get handler slot (maximum "
           & Integer'Image (Get_Boxes'Length) & ")";
      end if;
      Get_Boxes (Index).Handler := Handler;
      Get_Boxes (Index).Key := To_Unbounded_String (Key);
      Check
        (B,
         LL.kvStore_GetAsync
           (To_Kv (B.Value), Key_C, Get_Bridge'Access,
            Get_Boxes (Index)'Address));
      Key_C.Free;
   end Get_Async;

end NATS.KV;
