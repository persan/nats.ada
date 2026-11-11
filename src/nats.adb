with NATS.Low_Level.nats_nats_h;
with Interfaces.C.Strings;

package body Nats is
   use NATS.Low_Level.nats_nats_h;
   ----------------
   -- GetVersion --
   ----------------

   function GetVersion return String is
   begin
      return Nats_GetVersion.Value;
   end GetVersion;

   ----------------
   -- GetVersion --
   ----------------

   function GetVersionNumber return Long_Integer is
   begin
      return Long_Integer (Nats_GetVersionNumber);
   end GetVersionNumber;
begin

end Nats;
