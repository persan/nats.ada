--  Nats.Connection -- a connection to a NATS server.
--
--  A Connection is a controlled type: when the last reference dies, Finalize
--  releases the C connection (RAII). Call Disconnect for a graceful close.
--
--  The library is auto-initialized on the first Connect (design branch 7);
--  there is no user-visible Initialize/Close for the library itself in this
--  pass. Connect hides the C options object behind named parameters with
--  sensible defaults (design branch 1).
--
--  Push subscriptions deliver through the abstract `Handler` interface; its
--  On_Data / On_Error are invoked on the NATS library's delivery thread, NOT
--  on the task that created the subscription.
with Ada.Finalization;
with Ada.Streams;
with NATS.Headers;
with NATS.Messages;
with NATS.Subscriptions;
with NATS.Options;
with System;
private with NATS.Low_Level.nats_nats_h;

package NATS.Connections is

   --  Callback interface for push (asynchronous) subscriptions (branch 4C).
   type Handler is limited interface;
   type Handler_Access is access all Handler'Class;
   --  A message arrived. `Msg` is a transient zero-copy view, valid only for
   --  the duration of this call; copy the payload out if you need it later.

   procedure On_Data (This : in out Handler; Msg : Messages.Message) is null;
   --  An error or termination event occurred on the subscription.
   procedure On_Error
     (This : in out Handler; Code : NATS.Status_Code; Text : String)
   is null;

   type Connection is tagged limited private;

   --  Establish the connection (auto-initializes the library on first use).
   --  Raises Nats.Error on failure.
   procedure Connect
     (C              : in out Connection;
      Url            : String := "nats://localhost:4222";
      Name           : String := "";
      Username       : String := "";
      Password       : String := "";
      Reconnect      : Boolean := True;
      Reconnect_Wait : Duration := 2.0;
      Max_Reconnect  : Integer := -1);

   procedure Connect (C : in out Connection; Options : NATS.Options.Option);

   --  Function flavor: returns the outcome instead of raising, so that
   --  Nats.Not_Yet_Connected (retry-on-failed-connect with a connected
   --  callback) is observable as a value.
   function Connect
     (C : in out Connection; Options : NATS.Options.Option)
      return Status_Code;

   --  Status / introspection.
   function Is_Valid (C : Connection) return Boolean;
   --  True when connected to a server (not closed, not reconnecting).
   function Connected (C : Connection) return Boolean;
   function Is_Reconnecting (C : Connection) return Boolean;
   function Client_ID (C : Connection) return Integer;
   function Name (C : Connection) return String;
   function Max_Payload (C : Connection) return Integer;
   --  Block until all buffered data is sent to the server.
   procedure Flush (C : in out Connection);

   --  Publish (raising on any failure). Three data flavors (branch 5):
   procedure Publish
     (C           : in out Connection;
      Subject     : String;
      Data        : System.Address;
      Data_Length : Natural);
   procedure Publish
     (C       : in out Connection;
      Subject : String;
      Data    : Ada.Streams.Stream_Element_Array);
   procedure Publish (C : in out Connection; Subject : String; Data : String);

   --  Publish a message carrying the given headers (materialized copy of
   --  Nats.Headers.Headers; multi-valued keys are supported).
   procedure Publish
     (C       : in out Connection;
      Subject : String;
      Data    : String;
      H       : Headers.Headers);
   procedure Publish
     (C       : in out Connection;
      Subject : String;
      Data    : Ada.Streams.Stream_Element_Array;
      H       : Headers.Headers);

   --  Subscribe.
   --  Pull: returns a subscription to poll with Next_Msg.
   procedure Subscribe
     (C           : in out Connection;
      S           : in out Subscriptions.Subscription;
      Subject     : String;
      Queue_Group : String := "");

   --  Push: returns a subscription that delivers to Handler.On_Data on the
   --  library thread. Keep the Handler alive while the subscription is active.
   procedure Subscribe
     (C           : aliased in out Connection;
      S           : in out Subscriptions.Subscription;
      Subject     : String;
      Handler     : Handler_Access;
      Queue_Group : String := "");

   --  Push with an automatic subscription timeout: when no message arrives
   --  within `Timeout`, the library invokes Handler.On_Error with
   --  Code => Nats.Timeout (the C callback gets a NULL message).
   procedure Subscribe
     (C           : aliased in out Connection;
      S           : in out Subscriptions.Subscription;
      Subject     : String;
      Handler     : Handler_Access;
      Timeout     : Duration;
      Queue_Group : String := "");

   --  Request (branch 6, two flavors x three data flavors).
   --  Function flavor: returns the outcome (Ok, Timeout, No_Responders, ...);
   --  `Reply` is set only on Ok. Never raises.
   function Request
     (C           : in out Connection;
      Subject     : String;
      Data        : System.Address;
      Data_Length : Natural;
      Timeout     : Duration;
      Reply       : out Messages.Message) return NATS.Status_Code;

   function Request
     (C       : in out Connection;
      Subject : String;
      Data    : Ada.Streams.Stream_Element_Array;
      Timeout : Duration;
      Reply   : out Messages.Message) return NATS.Status_Code;
   function Request
     (C       : in out Connection;
      Subject : String;
      Data    : String;
      Timeout : Duration;
      Reply   : out Messages.Message) return NATS.Status_Code;

   --  Procedure flavor: raises Nats.Error on any non-Ok outcome.
   procedure Request
     (C           : in out Connection;
      Subject     : String;
      Data        : System.Address;
      Data_Length : Natural;
      Timeout     : Duration;
      Reply       : out Messages.Message);
   procedure Request
     (C       : in out Connection;
      Subject : String;
      Data    : Ada.Streams.Stream_Element_Array;
      Timeout : Duration;
      Reply   : out Messages.Message);

   procedure Request
     (C       : in out Connection;
      Subject : String;
      Data    : String;
      Timeout : Duration;
      Reply   : out Messages.Message);

   --  Publish a request and set up an inbox subscription to collect the reply
   --  (branch 6, alternative C). The inbox and subscription are created BEFORE
   --  the publish so a fast reply cannot be lost. Poll Reply_Sub.Next_Msg for
   --  the response.
   function PublishRequest
     (C         : in out Connection;
      Subject   : String;
      Data      : Ada.Streams.Stream_Element_Array;
      Reply_Sub : out Subscriptions.Subscription) return Status_Code;
   procedure PublishRequest
     (C         : in out Connection;
      Subject   : String;
      Data      : Ada.Streams.Stream_Element_Array;
      Reply_Sub : out Subscriptions.Subscription);

   --  Reply on a reply-to subject (branch 6).
   procedure Reply (C : in out Connection; To : String; Data : String);
   procedure Reply
     (C    : in out Connection;
      To   : String;
      Data : Ada.Streams.Stream_Element_Array);

   --  Graceful close to the server (keeps the handle for a possible reconnect).
   procedure Disconnect (C : in out Connection);

   --  Outcome of the most recent operation on this connection.
   function Last_Status (C : Connection) return Status_Code;

   --  The URL of the server this connection is currently established with;
   --  "" when not connected.
   function Connected_URL (C : Connection) return String;

   --  The last I/O or protocol error on this connection ("" when none).
   function Last_Error (C : Connection) return String;

private
   type Connection is new Ada.Finalization.Limited_Controlled with record
      C_Conn  : NATSConnection_Access;
      Last    : Status_Code;
      Handler : Handler_Access;
   end record;
   overriding
   procedure Finalize (C : in out Connection);
   procedure MsgHandler
     (C_Connection   : access NATS.Low_Level.nats_nats_h.natsConnection;
      C_Subscription : access NATS.Low_Level.nats_nats_h.natsSubscription;
      C_Mag          : access NATS.Low_Level.nats_nats_h.natsMsg;
      Ada_Connection : System.Address)
   with Convention => C;
   --  Same as MsgHandler, but a NULL message (subscription timeout) is
   --  dispatched to Handler.On_Error (Timeout) instead of On_Data.
   procedure MsgHandler_Timeout
     (C_Connection   : access NATS.Low_Level.nats_nats_h.natsConnection;
      C_Subscription : access NATS.Low_Level.nats_nats_h.natsSubscription;
      C_Mag          : access NATS.Low_Level.nats_nats_h.natsMsg;
      Ada_Connection : System.Address)
   with Convention => C;
end NATS.Connections;
