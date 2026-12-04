--  Port of nats.c/examples/connect.c
--  Demonstrates the connection lifecycle options:
--    phase 1  blocking connect with many (re)connect attempts;
--    phase 2  asynchronous connect: the call may return
--             Nats.Not_Yet_Connected while the library keeps trying; a
--             Closed handler reports the outcome, a Connected handler the
--             final URL (print demo handlers live in NATS.Examples, like
--             the C static callbacks);
--    phase 3  retry-on-failed-connect + a subscription: once a server is
--             reachable, the pending subscription receives the message.
--
--  Notes:
--  * With a server running the phases complete immediately (the callbacks
--    for a failed connect are never invoked); stop the server to see the
--    failure paths of the C example.
--  * natsConnection_GetConnectedUrl and natsConnection_ReadLastError are
--    exposed as Connection.Connected_URL / Connection.Last_Error.
with Ada.Text_IO;
with NATS;
with NATS.Connections;
with NATS.Examples;
with NATS.Options;
with NATS.Subscriptions;

procedure NATS.Examples.Connect is
   use Ada.Text_IO;
   use type NATS.Status_Code;

begin
   --  Phase 1: set a max (re)connect attempts of 50 with a delay of 100 ms;
   --  the total blocking time is then around 5 seconds.
   declare
      Opts : NATS.Options.Option;
      C    : Connections.Connection;
   begin
      Opts.SetMaxReconnect (50);
      Opts.SetReconnectWait (0.1);
      --  Block the connect call for that long until it succeeds or fails.
      Opts.Set_Retry_On_Failed_Connect (True);

      Put_Line ("Ensure no server is running, attempt to connect...");
      Put_Line (f"natsConnection_Connect call returned: "
                & C.Connect (Opts)'Image);
   end;

   --  Phase 2: reduce the attempts and register the connected / closed
   --  handlers so the connect can complete asynchronously.
   declare
      Opts : NATS.Options.Option;
      C    : Connections.Connection;
   begin
      Opts.SetMaxReconnect (10);
      Opts.Set_Retry_On_Failed_Connect (True);
      Opts.Set_Closed_CB (NATS.Examples.Connect_Closed'Access);

      Put_Line ("");
      Put_Line ("Ensure no server is running, attempt to connect with "
                & "async connect...");
      Put_Line (f"natsConnection_Connect call returned: "
                & C.Connect (Opts)'Image);

      --  Wait for the closed handler to be invoked (only happens when the
      --  connect ultimately failed).
      delay 2.0;
      Put_Line (f"Connected URL: '{C.Connected_URL}'");
   end;

   --  Phase 3: subscribe while (re)connecting, then publish; once a server
   --  is reachable, the message is received by the delivery thread.
   declare
      Opts : NATS.Options.Option;
      C    : Connections.Connection;
      Sub  : Subscriptions.Subscription;
   begin
      Opts.SetMaxReconnect (10);
      Opts.SetReconnectWait (1.0);

      Put_Line ("");
      Put_Line ("Ensure no server is running, attempt to connect with "
                & "async connect...");
      Put_Line (f"Connect returned: " & C.Connect (Opts)'Image);

      C.Subscribe
        (S => Sub, Subject => "foo", Handler => NATS.Examples.Connect_Sub'Access);
      C.Publish ("foo", "hello");
      C.Flush;

      Put_Line ("");
      Put_Line ("Start a server now...");
      Put_Line ("(with a server already running the message is received "
                & "immediately)");

      --  Wait for the message to be received.
      while NATS.Examples.Connect_Count = 0 loop
         delay 0.2;
      end loop;

      Put_Line ("Received 1 message");
   end;
end NATS.Examples.Connect;
