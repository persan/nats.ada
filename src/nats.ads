package Nats is
   Version       : constant String := "3.15.0-beta";
   VersionNumber : constant := 16#03_0F_00#;

   function GetVersion return String;
   function GetVersionNumber return Long_Integer;

end Nats;
