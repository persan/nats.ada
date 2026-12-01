--  Nats.Subscription body -- C interop for pull/pull subscriptions.
with Ada.Unchecked_Conversion;
with Interfaces;
with Interfaces.C;
with Interfaces.C.Strings;
with NATS.Status_To_Thick;
with NATS.Low_Level.nats_status_h;
with NATS.Low_Level.nats_nats_h;
with System;
pragma Warnings (Off);
with System.Bounded_Strings;
pragma Warnings (On);

package body NATS.Subscriptions is
   use NATS.Low_Level.nats_nats_h;
   use NATS.Low_Level.nats_status_h;
   use type Interfaces.C.int;
   use type Interfaces.Integer_64;
   use Interfaces.C.Strings;

   function Live (S : Subscription) return Boolean
   is (S.C_Sub /= null);

   function Subject (S : Subscription) return String is
      P : Interfaces.C.Strings.chars_ptr;
   begin
      if not Live (S) then
         return "";
      end if;
      P := natsSubscription_GetSubject (S.C_Sub);
      if P = Interfaces.C.Strings.Null_Ptr then
         return "";
      else
         return P.Value;
      end if;
   end Subject;

   function ID (S : Subscription) return Integer is
   begin
      if not S.Live then
         raise NATS_Error with "Subscription is not alive";
      end if;
      return Integer (natsSubscription_GetID (S.C_Sub));
   end ID;

   function Is_Valid (S : Subscription) return Boolean is
   begin
      if not Live (S) then
         return False;
      end if;
      return Boolean (natsSubscription_IsValid (S.C_Sub));
   end Is_Valid;

   function Next_Msg
     (S       : in out Subscription;
      Msg     : aliased out NATS.Messages.Message;
      Timeout : Duration := Duration'Last) return NATS.Status_Code
   is
      Dummy_0 : String (1 .. 100);
      Next_C  : aliased natsMsg_Access;
      Dummy   : String (1 .. 100);
   begin
      if not S.Live then
         raise NATS_Error with "Subscription is not alive";
      end if;

      if not S.Is_Valid then
         raise NATS_Error with "Subscription is not valid";

      end if;
      S.Last :=
        Status_To_Thick
          (natsSubscription_NextMsg
             (Next_C'Address, S.C_Sub, To_MS (Timeout)));

      if S.Last = Ok then
         Msg.Set (Next_C, Owned => True);
      else
         Msg.Clear;
      end if;
      return S.Last;
   end Next_Msg;

   procedure Next_Msg
     (S       : in out Subscription;
      Msg     : out NATS.Messages.Message;
      Timeout : Duration := Duration'Last) is
   begin
      Raise_On (Next_Msg (S, Msg, Timeout));
   end Next_Msg;

   procedure Unsubscribe (S : in out Subscription) is
   begin
      if not Live (S) then
         raise NATS_Error with "[Error]: subscription is null";
      end if;
      S.Last := Status_To_Thick (natsSubscription_Unsubscribe (S.C_Sub));
      Raise_On (S.Last);
   end Unsubscribe;

   procedure Auto_Unsubscribe
     (S : in out Subscription; Max_Messages : Positive) is
   begin
      if not Live (S) then
         raise NATS_Error with "[Error]: subscription is null";
      end if;
      S.Last :=
        Status_To_Thick
          (natsSubscription_AutoUnsubscribe
             (S.C_Sub, Interfaces.C.int (Max_Messages)));
      Raise_On (S.Last);
   end Auto_Unsubscribe;

   function Queued_Messages (S : Subscription) return Natural is
      Q  : aliased Interfaces.Unsigned_64;
      St : natsStatus;
   begin
      if not Live (S) then
         return 0;
      end if;
      St := natsSubscription_QueuedMsgs (S.C_Sub, Q'Access);
      if St /= NATS_OK then
         return 0;
      end if;
      return Natural (Q);
   end Queued_Messages;

   function Pending_Messages (S : Subscription) return Natural is
      Msgs  : aliased Interfaces.C.int;
      Bytes : aliased Interfaces.C.int;
      St    : natsStatus;
   begin
      if not S.Live then
         raise NATS_Error with "Subscription is not alive";
      end if;
      St := natsSubscription_GetPending (S.C_Sub, Msgs'Access, Bytes'Access);
      if St /= NATS_OK or else Msgs < 0 then
         return 0;
      end if;
      return Natural (Msgs);
   end Pending_Messages;

   function Pending_Bytes (S : Subscription) return Natural is
      Msgs  : aliased Interfaces.C.int;
      Bytes : aliased Interfaces.C.int;
      St    : natsStatus;
   begin
      if not S.Live then
         raise NATS_Error with "Subscription is not alive";
      end if;
      St := natsSubscription_GetPending (S.C_Sub, Msgs'Access, Bytes'Access);
      if St /= NATS_OK or else Bytes < 0 then
         return 0;
      end if;
      return Natural (Bytes);
   end Pending_Bytes;

   function Delivered_Messages (S : Subscription) return Natural is
      D  : aliased Interfaces.Integer_64;
      St : natsStatus;
   begin
      if not S.Live then
         raise NATS_Error with "Subscription is not alive";
      end if;
      St := natsSubscription_GetDelivered (S.C_Sub, D'Access);
      if St /= NATS_OK or else D < 0 then
         return 0;
      end if;
      return Natural (D);
   end Delivered_Messages;

   procedure Drain (S : in out Subscription) is
   begin
      if not Live (S) then
         raise NATS_Error with "[Error]: subscription is null";
      end if;
      S.Last := Status_To_Thick (natsSubscription_Drain (S.C_Sub));
      Raise_On (S.Last);
   end Drain;

   overriding
   procedure Finalize (S : in out Subscription) is
   begin
      if S.C_Sub /= null then
         natsSubscription_Destroy (S.C_Sub);
      end if;
      S.Clear;
   end Finalize;

   procedure Clear (S : in out Subscription) is
   begin
      S.Set (null);
   end Clear;

   procedure Set (S : in out Subscription; LL : NatsSubscription_Access) is
   begin
      S.C_Sub := LL;
      S.Last := Ok;
   end Set;
   function As_Address is new
     Ada.Unchecked_Conversion (NatsSubscription_Access, System.Address);
   procedure Put_Image
     (S    : in out Ada.Strings.Text_Buffers.Root_Buffer_Type'class;
      Item : Subscription)
   is
      B : System.Bounded_Strings.Bounded_String (16);
   begin
      B.Append_Address (As_Address (Item.C_Sub));
      S.Put ("(C_Sub =>" & B.To_String);
      S.Put (" Last =>" & Item.Last'Image & ")");
   end Put_Image;

end NATS.Subscriptions;
