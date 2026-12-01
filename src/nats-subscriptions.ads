--  Nats.Subscription -- a subscription (pull or push).
--
--  A Subscription is a controlled type: when the last reference dies, Finalize
--  releases the C subscription (RAII). Call Unsubscribe to stop receiving
--  early; the object is still destroyed by Finalize.
--
--  Pull model: create via Connection.Subscribe (no handler) and poll with
--  Next_Msg. Push model: create via Connection.Subscribe (handler) and let the
--  library thread invoke Handler.On_Data.
--
--  The two Next_Msg flavors (design branch 3): the function flavor returns the
--  status code and never raises; the procedure flavor raises Nats.Error on any
--  non-Ok outcome (including Timeout, for the "pull with deadline" case).
with Ada.Strings;
with Ada.Strings.Text_Buffers;
with NATS.Messages;
private with Ada.Finalization;
package NATS.Subscriptions is

   type Subscription is tagged limited private;

   --  The subject this subscription listens on.
   function Subject (S : Subscription) return String;
   --  The server-assigned subscription id (-1 if unknown).
   function ID (S : Subscription) return Integer;
   function Is_Valid (S : Subscription) return Boolean;

   --  Pull model: block up to `Timeout` for the next message.
   --    Duration'Last blocks until a message arrives.
   --  Function flavor: returns the outcome (Ok, Timeout, No_Responders, ...).
   --  `Msg` is set only on Ok. Never raises.
   function Next_Msg
     (S       : in out Subscription;
      Msg     : aliased out Messages.Message;
      Timeout : Duration := Duration'Last) return NATS.Status_Code;
   --  Procedure flavor: raises Nats.Error on any non-Ok outcome.
   procedure Next_Msg
     (S       : in out Subscription;
      Msg     : out Messages.Message;
      Timeout : Duration := Duration'Last);

   --  Stop receiving new messages (queued ones may still be delivered).
   procedure Unsubscribe (S : in out Subscription);
   --  Deliver at most Max_Messages, then unsubscribe automatically.
   procedure Auto_Unsubscribe
     (S : in out Subscription; Max_Messages : Positive);

   --  Counters.
   function Queued_Messages (S : Subscription) return Natural;
   function Pending_Messages (S : Subscription) return Natural;
   function Pending_Bytes (S : Subscription) return Natural;
   function Delivered_Messages (S : Subscription) return Natural;

   --  Block until all queued messages are processed, then unsubscribe.
   procedure Drain (S : in out Subscription);

   --  Outcome of the most recent operation on this subscription.
   function Last_Status (S : Subscription) return NATS.Status_Code;

   procedure Clear (S : in out Subscription);
   procedure Set (S : in out Subscription; LL : NATSSubscription_Access);

private

   type Subscription is new Ada.Finalization.Limited_Controlled with record
      C_Sub : NATSSubscription_Access;
      Last  : NATS.Status_Code := Ok;
   end record
   with Put_Image => Put_Image;
   procedure Put_Image
     (S    : in out Ada.Strings.Text_Buffers.Root_Buffer_Type'class;
      Item : Subscription);
   overriding
   procedure Finalize (S : in out Subscription);

   function Last_Status (S : Subscription) return NATS.Status_Code
   is (S.Last);

end NATS.Subscriptions;
