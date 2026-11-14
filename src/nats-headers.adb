with Ada.Containers;
with Ada.Exceptions;

package body Nats.Headers is

   use Ada.Containers;
   ------------------
   -- New_Header --
   ------------------

   function New_Header return Headers is
      Result : Headers;
   begin
      return Result;
   end New_Header;

   function New_Header (Key : String; Value : String) return Headers is
      Result : constant Headers := New_Header;
   begin
      --  Note: a copy is made so the caller can mutate freely.
      R : Headers := Result;
      R.Append (Key, Value);
      return R;
   end New_Header;

   ----------
   -- Append --
   ----------

   procedure Append (H : in out Headers; Key : String; Value : String) is
   begin
      H.Entries.Append (Key);
      H.Entries.Append (Value);
   end Append;

   -------
   -- Set --
   -------

   procedure Set (H : in out Headers; Key : String; Value : String) is
      Result : Headers;
   begin
      --  Keep every entry whose key differs from Key.
      for I of H.Entries loop
         if I /= Key then
            Result.Entries.Append (I);
         end if;
      end loop;
      Result.Append (Key, Value);
      H := Result;
   end Set;

   ---------
   -- Clear --
   ---------

   procedure Clear (H : in out Headers) is
   begin
      H.Entries.Clear;
   end Clear;

   ---------
   -- Count --
   ---------

   function Count (H : Headers) return Natural is
   begin
      return Natural(H.Entries.Length / 2);
   end Count;

   ------------
   -- Is_Empty --
   ------------

   function Is_Empty (H : Headers) return Boolean is
   begin
      return H.Entries.Is_Empty;
   end Is_Empty;

   -------
   -- Key --
   -------

   function Key (H : Headers; Index : Positive) return String is
   begin
      return H.Entries (2 * Index - 1);
   end Key;

   ---------
   -- Value --
   ---------

   function Value (H : Headers; Index : Positive) return String is
   begin
      return H.Entries (2 * Index);
   end Value;

   -------
   -- Has --
   -------

   function Has (H : Headers; Key : String) return Boolean is
   begin
      return Get_All (H, Key).Length > 0;
   end Has;

   -------
   -- Get --
   -------

   function Get (H : Headers; Key : String) return String is
      All_Values : constant String_Vectors.Vector := Get_All (H, Key);
   begin
      if All_Values.Is_Empty then
         raise Constraint_Error with "Nats.Headers.Get: key not present: """ & Key & """";
      end if;
      return All_Values (1);
   end Get;

   -----------
   -- Get_All --
   -----------

   function Get_All (H : Headers; Key : String) return String_Vectors.Vector is
      Result : String_Vectors.Vector;
   begin
      for I in 1 .. Count (H) loop
         if H.Entries (2 * I - 1) = Key then
            Result.append (H.Entries (2 * I));
         end if;
      end loop;
      return Result;
   end Get_All;

   --------
   -- Flat --
   --------

   function Flat (H : Headers) return String_Vectors.Vector is
   begin
      return H.Entries;
   end Flat;

end Nats.Headers;
