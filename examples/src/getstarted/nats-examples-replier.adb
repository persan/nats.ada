--  Port of nats.c/examples/getstarted/replier.c
--  Serves requests on "help" by replying to each message's reply-to.
--
--  Pattern note: the C example does this in the async callback, but the
--  thick Handler.On_Data has no connection handle, so a push handler cannot
--  publish a reply. The pull model is used instead: poll Next_Msg and call
--  Reply for every request. (If push request/reply is wanted, the Handler
--  interface needs a reply capability.)
with Ada.Text_IO;
with NATS.Connections;
with NATS.Messages;
with NATS.Subscriptions;

procedure NATS.Examples.Replier is
   use Ada.Text_IO;
   C    : Connections.Connection;
   Sub  : Subscriptions.Subscription;
   M    : Messages.Message;
   Code : Status_Code;
begin
   Put_Line ("Listening for requests on subject 'help'");
   C.Connect;
   Sub := C.Subscribe ("help");
   loop
      Code := Sub.Next_Msg (M, Timeout => 5.0);
      exit when Code /= NATS.Ok;
      if M.Has_Reply then
         Put_Line ("Got request: " & M.Text);
         C.Reply (M.Reply_To, "here's some help");
      end if;
   end loop;
   Put_Line ("Stopped (no requests for 5 s).");
   C.Disconnect;

end NATS.Examples.Replier;
