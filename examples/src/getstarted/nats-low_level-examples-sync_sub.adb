with Ada.Text_IO; use Ada.Text_IO;
with Interfaces.C_Streams;
with NATS.Low_Level.nats_nats_h;
with NATS.Low_Level.nats_status_h;
with Interfaces.C.Strings;

procedure NATS.Low_Level.Examples.Sync_Sub is
   use NATS.Low_Level.nats_nats_h;
   use NATS.Low_Level.nats_status_h;
   use Interfaces.C.Strings;
   conn : aliased access natsConnection;
   Sub  : aliased access natsSubscription;
   Msg  : aliased access natsMsg;
   S    : natsStatus;
begin
   Put_Line ("Listening on subject 'foo'");
   S := natsConnection_ConnectTo (conn'Address, New_String (NATS_DEFAULT_URL));

   if S = NATS_OK then
      S :=
        natsConnection_SubscribeSync (Sub'Address, conn, New_String ("foo"));
   end if;

   while S = NATS_OK loop
      S := natsSubscription_NextMsg (Msg'Address, Sub, 10_000);

      if S = NATS_OK then
         Put_Line
           ("Received msg: "
            & natsMsg_GetSubject (Msg).Value
            & "  - "
            & natsMsg_GetDataLength (Msg)'Image
            & " -> "
            & natsMsg_GetData (Msg).Value);
         natsMsg_Destroy (Msg);
      end if;
   end loop;

   natsSubscription_Destroy (Sub);
   natsConnection_Destroy (conn);

   if S /= NATS_OK then
      nats_PrintLastErrorStack (Interfaces.C_Streams.stderr);
   end if;

end NATS.Low_Level.Examples.Sync_Sub;
