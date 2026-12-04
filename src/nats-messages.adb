--  Nats.Message body -- C interop for the zero-copy message view.
--
--  This body is where the thin layer is touched (body-only `with`s, per the
--  "no Low_Level visibility in user-facing specs" rule). The spec above only
--  ever shows the standard `System.Address` type.
with Ada.Text_IO;
with Ada.Unchecked_Conversion;
with Interfaces.C;
with Interfaces.C.Strings;
with Interfaces.C.Extensions;
with NATS.Low_Level.nats_nats_h;
with NATS.Status_To_Thick;
with System.CRTL;

package body NATS.Messages is
   use type Interfaces.C.int;
   use NATS.Low_Level.nats_nats_h;
   use Interfaces.C.Strings;
   use Ada.Streams;
   use System;
   use type Interfaces.C.size_t;

   --  Raw C memory helpers (renamed to avoid clashing with Ada identifiers).
   function C_Memcpy
     (Dst : System.Address; Src : System.Address; N : Interfaces.C.size_t)
      return System.Address;
   pragma Import (C, C_Memcpy, "memcpy");

   function Live (M : Message) return Boolean
   is (M.C_Msg /= null);

   function Is_Null (M : Message) return Boolean
   is (M.C_Msg = null);

   function Subject (M : Message) return String is
      P : Interfaces.C.Strings.chars_ptr;
   begin
      if not Live (M) then
         return "";
      end if;
      P := natsMsg_GetSubject (M.C_Msg);
      if P = Interfaces.C.Strings.Null_Ptr then
         return "";
      else
         return P.Value;
      end if;
   end Subject;

   function Reply_To (M : Message) return String is
      P : Interfaces.C.Strings.chars_ptr;
   begin
      if not Live (M) then
         return "";
      end if;
      P := natsMsg_GetReply (M.C_Msg);
      if P = Interfaces.C.Strings.Null_Ptr then
         return "";
      else
         return P.Value;
      end if;
   end Reply_To;

   function Has_Reply (M : Message) return Boolean
   is (Reply_To (M) /= "");
   function As_System_Address is new
     Ada.Unchecked_Conversion (Interfaces.C.Strings.chars_ptr, System.Address);

   function Data_Address (M : Message) return System.Address is
      P : Interfaces.C.Strings.chars_ptr;
   begin
      if not Live (M) then
         return System.Null_Address;
      end if;
      P := natsMsg_GetData (M.C_Msg);
      if P = Interfaces.C.Strings.Null_Ptr then
         return System.Null_Address;
      else
         return As_System_Address (P);
      end if;
   end Data_Address;

   function Data_Length (M : Message) return Ada.Streams.Stream_Element_Count
   is
      L : Interfaces.C.int;
   begin
      if not Live (M) then
         return 0;
      end if;
      L := natsMsg_GetDataLength (M.C_Msg);
      if L < 0 then
         return 0;
      else
         return Ada.Streams.Stream_Element_Count (L);
      end if;
   end Data_Length;

   function Bytes (M : Message) return Stream_Element_Array is
      Len   : constant Ada.Streams.Stream_Element_Count := Data_Length (M);
      Src   : constant System.Address := Data_Address (M);
      Dummy : System.Address;
   begin
      if Len > 0 and then Src /= System.Null_Address then

         return Data : Ada.Streams.Stream_Element_Array (1 .. Len) do
            Dummy := C_Memcpy (Data'Address, Src, Interfaces.C.size_t (Len));
         end return;
      else
         return Ada.Streams.Stream_Element_Array'(1 .. 0 => 0);
      end if;
   end Bytes;

   function Text (M : Message) return String is
      Len   : constant Natural := Natural (Data_Length (M));
      Src   : constant System.Address := Data_Address (M);
      Data  : String (1 .. Len);
      Dummy : System.Address;
   begin
      if Len > 0 and then Src /= System.Null_Address then
         Dummy := C_Memcpy (Data'Address, Src, Interfaces.C.size_t (Len));
      end if;
      return Data;
   end Text;

   --  Materialize the C header map into a value-copied Nats.Headers.
   function Headers (M : Message) return NATS.Headers.Headers is
      KeysAdr          : aliased System.Address;
      ValAdr           : aliased System.Address;
      NKeys            : aliased Interfaces.C.int;
      NVals            : aliased Interfaces.C.int;
      Max_K            : constant Interfaces.C.int := 512;
      Max_V            : constant Interfaces.C.int := 64;
      type C_Str_Array is
        array (Interfaces.C.int range <>) of Interfaces.C.Strings.chars_ptr;
      Ptr_Size         : constant Interfaces.C.size_t :=
        Interfaces.C.size_t (Interfaces.C.size_t'Size / 8);
      Key_Buf          : C_Str_Array (1 .. Max_K);
      Val_Buf          : C_Str_Array (1 .. Max_V);
      K, V             : Interfaces.C.int;
      Key_Str, Val_Str : String (1 .. 256);
      Key_C            : Interfaces.C.Strings.chars_ptr;
      St : Status_Code;
      Dummy : System.Address;
   begin
      return Result : NATS.Headers.Headers do
         if Live (M) then
            St :=
              Status_To_Thick
                (natsMsgHeader_Keys (M.C_Msg, KeysAdr'Address, NKeys'Access));

            if St = Ok and then NKeys > 0 then

               K := Interfaces.C.int'Min (NKeys, Max_K);
               Dummy := C_Memcpy
                 (Key_Buf'Address,
                  KeysAdr,
                  Interfaces.C.size_t (K) * Ptr_Size);
               for I in 1 .. K loop
                  if Key_Buf (I) = Null_Ptr then
                     null;
                  else
                     declare
                        KS : constant String :=
                          Interfaces.C.Strings.Value
                            (Key_Buf (I),
                             Interfaces.C.size_t (128));
                     begin
                        Key_Str (1 .. KS'Length) := KS;
                        Key_C := Interfaces.C.Strings.New_String (KS);
                     end;
                     Key_C := Interfaces.C.Strings.New_String (Key_Str);
                     St :=
                       Status_To_Thick
                         (natsMsgHeader_Values
                            (M.C_Msg, Key_C, ValAdr'Address, NVals'Access));
                     if St = Ok and then NVals > 0 then
                        V := Interfaces.C.int'Min (NVals, Max_V);
                        Dummy :=
                          C_Memcpy
                          (Val_Buf'Address,
                           ValAdr,
                           Interfaces.C.size_t (V) * Ptr_Size);
                        for J in 1 .. V loop
                           if Val_Buf (J) /= Null_Ptr then
                              declare
                                 VS : constant String :=
                                   Interfaces.C.Strings.Value
                                     (Val_Buf (J),
                                      Interfaces.C.size_t (128));
                              begin
                                 NATS.Headers.Append (Result, Key_Str, VS);
                              end;
                           end if;
                        end loop;
                        System.CRTL.free (ValAdr);
                     end if;
                     Key_C.Free;
                  end if;
               end loop;
               System.CRTL.free (KeysAdr);
            end if;

         end if;
      end return;
   end Headers;

   function Is_No_Responders (M : Message) return Boolean is
      B : Interfaces.C.Extensions.bool;
   begin
      if not Live (M) then
         return False;
      end if;
      B := natsMsg_IsNoResponders (M.C_Msg);
      return Boolean (B);
   end Is_No_Responders;

   overriding

     procedure Finalize (M : in out Message) is
   begin
      if M.Owned and then M.C_Msg /= null then
         natsMsg_Destroy (M.C_Msg);
      end if;
      M.C_Msg := null;
      M.Owned := False;
   end Finalize;

   procedure Clear (M : in out Message) is
   begin
      M.Finalize;
   end Clear;

   procedure Set (M : in out Message; Value : NATSMsg_Access; Owned : Boolean)
   is
   begin
      M.C_Msg := Value;
      M.Owned := Owned;
   end Set;
   procedure Put_Image
     (S : in out Ada.Strings.Text_Buffers.Root_Buffer_Type'Class; V : Message) is
   begin
      S.Put (V.Subject);
      S.Put ("=>");
      S.Put (V.Text);
   end Put_Image;

end NATS.Messages;
