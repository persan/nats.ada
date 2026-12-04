--  Nats.JetStream -- JetStream messaging and assets management.
--
--  A Context wraps the C `jsCtx` created from a live Nats.Connection; it is
--  the single entry point for publishing (with an acknowledge), pull / push
--  consumers, stream and consumer asset management, message retrieval and
--  account usage inspection.
--
--  The context does NOT own the connection: keep the Connection object alive
--  for the whole life of the Context (the C library keeps a reference, but
--  closing the connection under an open context is a programming error).
--
--  As everywhere in the thick layer, the raising flavors raise Nats.Error
--  whose message follows the "[<Status_Code>]: <description>" contract;
--  JetStream specific error codes (10000+) are appended as
--  " (JetStream error <n>)".
with Ada.Finalization;
with Ada.Streams;
with Ada.Strings.Unbounded;
with Interfaces;
with NATS.Connections;
with NATS.Messages;
with NATS.String_Vectors;
with NATS.Subscriptions;
with System;

package NATS.JetStream is

   --  Header names applied to JetStream-received messages by the server.
   JSMsgSize : constant String := "Nats-Msg-Size";
   JSMsgRollup : constant String := "Nats-Rollup";
   JSMsgRollupSubject : constant String := "sub";
   JSMsgRollupAll : constant String := "all";
   JSStream       : constant String := "Nats-Stream";
   JSSequence     : constant String := "Nats-Sequence";
   JSLastSequence : constant String := "Nats-Last-Sequence";
   JSTimeStamp    : constant String := "Nats-Time-Stamp";
   JSSubject      : constant String := "Nats-Subject";

   --  How messages are retained by a stream.
   type Retention_Policy is (Limits, Interest, Work_Queue);
   --  What to do when a limit is reached.
   type Discard_Policy is (Old_Messages, New_Messages);
   --  Where messages are stored.
   type Storage_Kind is (File, Memory);
   --  From where a consumer starts delivering.
   type Deliver_Policy is
     (All_Messages,
      Last_Message,
      New_Messages,
      From_Sequence,
      From_Time,
      Last_Per_Subject);
   --  Whether and how messages must be acknowledged.
   type Ack_Policy is (Explicit, None, All_Acks);
   --  Replay speed of the messages.
   type Replay_Kind is (Instant, Original);

   use type Interfaces.Integer_32;
   use type Interfaces.Integer_64;

   --  Acknowledge of a JetStream publish.
   type Pub_Ack is record
      Stream    : Ada.Strings.Unbounded.Unbounded_String;
      Sequence  : Interfaces.Unsigned_64 := 0;
      Domain    : Ada.Strings.Unbounded.Unbounded_String;
      Duplicate : Boolean := False;
   end record;

   --  A view of the stream state (message counts / sequences).
   type Stream_State is record
      Msgs         : Interfaces.Unsigned_64 := 0;
      Bytes        : Interfaces.Unsigned_64 := 0;
      First_Seq    : Interfaces.Unsigned_64 := 0;
      Last_Seq     : Interfaces.Unsigned_64 := 0;
      Num_Subjects : Interfaces.Integer_64 := 0;
      Consumers    : Interfaces.Integer_64 := 0;
   end record;

   --  Stream configuration (thick subset of the C jsStreamConfig).
   type Stream_Config is record
      Name          : Ada.Strings.Unbounded.Unbounded_String;
      Description   : Ada.Strings.Unbounded.Unbounded_String;
      Retention     : Retention_Policy := Limits;
      Storage       : Storage_Kind := Memory;
      Discard       : Discard_Policy := Old_Messages;
      Replicas      : Interfaces.Integer_64 := 1;
      Max_Consumers : Interfaces.Integer_64 := -1;
      Max_Msgs      : Interfaces.Integer_64 := -1;
      Max_Bytes     : Interfaces.Integer_64 := -1;
      Max_Age       : Interfaces.Integer_64 := 0;
      Max_Msg_Size  : Interfaces.Integer_32 := -1;
      Duplicates    : Interfaces.Integer_64 := 0;
      No_Ack        : Boolean := False;
   end record;

   --  A materialized copy of the stream information (config + state).
   type Stream_Info is record
      Name        : Ada.Strings.Unbounded.Unbounded_String;
      Description : Ada.Strings.Unbounded.Unbounded_String;
      Subjects    : NATS.String_Vectors.Vector;
      Retention   : Retention_Policy := Limits;
      Storage     : Storage_Kind := Memory;
      Max_Msgs    : Interfaces.Integer_64 := -1;
      Max_Bytes   : Interfaces.Integer_64 := -1;
      Replicas    : Interfaces.Integer_64 := 1;
      State       : Stream_State;
   end record;

   --  Consumer configuration (thick subset of the C jsConsumerConfig).
   type Consumer_Config is record
      Name                : Ada.Strings.Unbounded.Unbounded_String;
      Durable             : Ada.Strings.Unbounded.Unbounded_String;
      Description         : Ada.Strings.Unbounded.Unbounded_String;
      Delivery_Policy     : Deliver_Policy := All_Messages;
      Start_Sequence      : Interfaces.Unsigned_64 := 0;
      Start_Time          : Interfaces.Integer_64 := 0;
      Ack_Mode            : Ack_Policy := Explicit;
      Ack_Wait            : Interfaces.Integer_64 := 30_000_000_000;
      Max_Deliver         : Interfaces.Integer_64 := -1;
      Filter_Subject      : Ada.Strings.Unbounded.Unbounded_String;
      Replay              : Replay_Kind := Instant;
      Rate_Limit          : Interfaces.Unsigned_64 := 0;
      Max_Waiting         : Interfaces.Integer_64 := 512;
      Max_Ack_Pending     : Interfaces.Integer_64 := 1000;
      Headers_Only        : Boolean := False;
      Memory_Storage      : Boolean := False;
      Max_Request_Batch   : Interfaces.Integer_64 := 0;
      Max_Request_Expires : Interfaces.Integer_64 := 0;
      Deliver_Subject     : Ada.Strings.Unbounded.Unbounded_String;
      Deliver_Group       : Ada.Strings.Unbounded.Unbounded_String;
      Replicas            : Interfaces.Integer_64 := 1;
      Flow_Control        : Boolean := False;
   end record;

   --  A materialized copy of the consumer information.
   type Consumer_Info is record
      Stream          : Ada.Strings.Unbounded.Unbounded_String;
      Name            : Ada.Strings.Unbounded.Unbounded_String;
      Durable         : Ada.Strings.Unbounded.Unbounded_String;
      Filter_Subject  : Ada.Strings.Unbounded.Unbounded_String;
      Num_Pending     : Interfaces.Unsigned_64 := 0;
      Num_Ack_Pending : Interfaces.Integer_64 := 0;
      Num_Waiting     : Interfaces.Integer_64 := 0;
      Delivered_Seq   : Interfaces.Unsigned_64 := 0;
      Ack_Floor_Seq   : Interfaces.Unsigned_64 := 0;
   end record;

   --  JetStream usage of the account.
   type Account_Info is record
      Memory    : Interfaces.Unsigned_64 := 0;
      Store     : Interfaces.Unsigned_64 := 0;
      Streams   : Interfaces.Integer_64 := 0;
      Consumers : Interfaces.Integer_64 := 0;
   end record;

   --  The JetStream context (wraps the C jsCtx; RAII).
   type Context is new Ada.Finalization.Limited_Controlled with private;

   --  Create the JetStream context on an established connection. Raises
   --  Nats.Error on failure. A previous context inside Ctx, if any, is
   --  closed first.
   procedure Open (Ctx : in out Context; C : in out Connections.Connection);

   function Is_Open (Ctx : Context) return Boolean;

   --  Destroy the underlying C context (also called by Finalize).
   procedure Close (Ctx : in out Context);

   --  Outcome of the most recent operation on this context.
   function Last_Status (Ctx : Context) return Status_Code;

   --  Publishing. The acknowledging flavors return the ack.
   function Publish
     (Ctx : in out Context; Subject : String; Data : String) return Pub_Ack;
   procedure Publish (Ctx : in out Context; Subject : String; Data : String);

   function Publish
     (Ctx     : in out Context;
      Subject : String;
      Data    : Ada.Streams.Stream_Element_Array) return Pub_Ack;
   procedure Publish
     (Ctx     : in out Context;
      Subject : String;
      Data    : Ada.Streams.Stream_Element_Array);

   --  Subscribing. Both flavors wrap the resulting C subscription into the
   --  standard Nats.Subscriptions.Subscription (poll with Next_Msg).

   --  Pull consumer: bind or create it for `Subject` (Durable name optional).
   --  The context keeps ONE pull subscription at a time; subscribe again to
   --  replace it (the previous one is unsubscribed). Receive through Fetch.
   procedure Pull_Subscribe
     (Ctx     : in out Context;
      Subject : String;
      Durable : String := "");

   --  Receive exactly one message from the context's pull consumer
   --  (blocking up to Timeout; natsSubscription_Fetch with batch size 1).
   function Fetch
     (Ctx     : in out Context;
      Timeout : Duration := 5.0) return NATS.Messages.Message;

   --  Stop the current pull subscription (if any).
   procedure Pull_Close (Ctx : in out Context);

   function Pull_Is_Open (Ctx : Context) return Boolean;

   --  Push (synchronous delivery to the poller) consumer for `Subject`;
   --  poll the result with Nats.Subscriptions.Next_Msg.
   procedure Subscribe_Sync
     (Ctx     : in out Context;
      S       : in out Subscriptions.Subscription;
      Subject : String;
      Durable : String := "");

   --  Stream management. `Subject` (optional) is the subject the stream
   --  captures; leave "" for a stream capturing nothing.
   function Add_Stream
     (Ctx : in out Context; Cfg : Stream_Config; Subject : String := "")
      return Stream_Info;
   procedure Add_Stream
     (Ctx : in out Context; Cfg : Stream_Config; Subject : String := "");

   function Update_Stream
     (Ctx : in out Context; Cfg : Stream_Config; Subject : String := "")
      return Stream_Info;
   procedure Update_Stream
     (Ctx : in out Context; Cfg : Stream_Config; Subject : String := "");

   procedure Delete_Stream (Ctx : in out Context; Name : String);
   procedure Purge_Stream (Ctx : in out Context; Name : String);

   function Get_Stream_Info (Ctx : in out Context; Name : String)
      return Stream_Info;

   function Stream_Names (Ctx : in out Context)
      return NATS.String_Vectors.Vector;

   --  Consumer management.
   function Add_Consumer
     (Ctx : in out Context; Stream : String; Cfg : Consumer_Config)
      return Consumer_Info;
   procedure Add_Consumer
     (Ctx : in out Context; Stream : String; Cfg : Consumer_Config);

   function Update_Consumer
     (Ctx : in out Context; Stream : String; Cfg : Consumer_Config)
      return Consumer_Info;

   function Get_Consumer_Info
     (Ctx : in out Context; Stream : String; Name : String)
      return Consumer_Info;

   procedure Delete_Consumer
     (Ctx : in out Context; Stream : String; Name : String);

   function Consumer_Names
     (Ctx : in out Context; Stream : String) return NATS.String_Vectors.Vector;

   --  Message retrieval (direct gets; copy or keep the Message handle).
   function Get_Message
     (Ctx      : in out Context;
      Stream   : String;
      Sequence : Interfaces.Unsigned_64) return NATS.Messages.Message;

   function Get_Last_Message
     (Ctx : in out Context; Stream : String; Subject : String)
      return NATS.Messages.Message;

   --  Delete the message with the given sequence from the stream.
   procedure Delete_Message
     (Ctx      : in out Context;
      Stream   : String;
      Sequence : Interfaces.Unsigned_64);

   --  Account usage.
   function Get_Account_Info (Ctx : in out Context) return Account_Info;

private

   type Context is new Ada.Finalization.Limited_Controlled with record
      --  The C jsCtx pointer, kept as a raw address so that no Low_Level
      --  type ever leaks into this spec.
      Js       : System.Address := System.Null_Address;
      Last     : Status_Code := Ok;
      --  The current pull subscription (C natsSubscription pointer), if any.
      Cur_Pull : System.Address := System.Null_Address;
   end record;
   overriding
   procedure Finalize (Ctx : in out Context);

end NATS.JetStream;
