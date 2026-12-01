--  Port of nats.c/examples/connect.c
--  Demonstrates retry-on-failed-connect: (1) a blocking connect against a
--  non-existent server, (2) an async connect that reports the final
--  failure through the closed callback, and (3) a connect that succeeds
--  once a server comes up - start nats-server while the program is in
--  phase 3 to see it connect and deliver the buffered "hello" publish.
--
--  REQUIRES (see TODO.md, library edit 3): a function flavor of
--  Nats.Connection.Connect returning the Status_Code (so
--  Nats.Not_Yet_Connected is observable instead of raised), the
--  Retry_On_Failed_Connect option, Connected/Closed handler interfaces,
--  plus Connected_URL and Read_Last_Error. Until then this file stays in
--  examples/pending/ and is not compiled.
with Ada.Text_IO;
with Ada.Calendar;
with Nats;
with Nats.Connection;
with Nats.Messages;
with Nats.Subscriptions;

procedure Nats.Examples.Connect is
   use Ada.Text_IO;
   use NATS;

   C1     : Connection.Connection;  --  phase 1 (blocking)
   C2     : Connection.Connection;  --  phase 2 (closed callback)
   C3     : Connection.Connection;  --  phase 3 (server comes up)
   Sub    : Subscriptions.Subscription;
   Url    : String := "nats://localhost:4222";
   Subject := "foo";
   Code   : Status_Code;
   Start  : Ada.Calendar.Time;
   Closed : aliased Boolean := False;

   type Closed_H is new Connection.Closed_Handler with null record;
   CH : aliased Closed_H;

   package Closed_Body is
      overriding
      procedure On_Closed (This : in out Closed_H; Error : String);
   end Closed_Body;

   package body Closed_Body is
      overriding
      procedure On_Closed (This : in out Closed_H; Error : String) is
      begin
         Put_Line (f"Connect failed: {Error}.");
         Closed := True;
      end On_Closed;
   end Closed_Body;

   type Msg_H is new Connection.Handler with record
      Got : aliased Boolean := False;
   end record;
   MH : aliased Msg_H;

   package Msg_Body is
      overriding
      procedure On_Data (This : in out Msg_H; Msg : Messages.Message);
   end Msg_Body;

   package body Msg_Body is
      overriding
      procedure On_Data (This : in out Msg_H; Msg : Messages.Message) is
      begin
         Put_Line (f"Received msg: {Msg.Subject} - {Msg.Text}.");
         This.Got := True;
      end On_Data;
   end Msg_Body;
begin
   --  1. Retry-on-failed-connect without a connected callback: the connect
   --     blocks until it gives up (max reconnects reached) and returns the
   --     last error.
   Start := Ada.Calendar.Clock;
   Code := Connection.Connect
     (C1, Url, Max_Reconnect => 50, Reconnect_Wait => 0.1,
      Retry_On_Failed_Connect => True);  -- edit 3
   Put_Line
     (f"Connection established in "
      & Ada.Float'Image (Ada.Calendar.Clock - Start));
   Put_Line (f"Connection status: {Description (Code)}");

   --  2. Retry-on-failed-connect with a closed callback: the connect
   --     returns Not_Yet_Connected immediately; the outcome is reported
   --     asynchronously.
   Code := Connection.Connect
     (C2, Url, Max_Reconnect => 10, Retry_On_Failed_Connect => True,
      Closed_CB => CH'Unchecked_Access);  -- edit 3
   Put_Line ("Connection not yet established. Waiting...");
   if Code = Nats.Not_Yet_Connected then
      Put_Line (f"Status: {Description (Code)}");
      while not Closed loop
         delay 0.5;
      end loop;
   else
      Put_Line (f"Unexpected status: {Description (Code)}.");
   end if;

   --  3. The client can proceed while the connection is still being
   --     established: subscribe and publish; both take effect once the
   --     server comes up.
   Code := Connection.Connect
     (C3, Url, Max_Reconnect => 10, Reconnect_Wait => 1.0,
      Retry_On_Failed_Connect => True);  -- edit 3
   if Code = Nats.Not_Yet_Connected then
      Put_Line
        (f"Status: {Description (Code)} - Connected to: "
         & f"{Connection.Connected_URL (C3)}.");  -- edit 3
      Sub := C3.Subscribe (Subject, MH'Unchecked_Access);
      C3.Publish ("foo", "hello");
      Put_Line ("Start a server now... (nats-server)");
      while not MH.Got loop
         delay 0.5;
      end loop;
      Put_Line
        (f"Server started: Connected to: {Connection.Connected_URL (C3)}.");
   else
      Put_Line (f"Unexpected status: {Description (Code)}.");
   end if;
end Nats.Examples.Connect;
