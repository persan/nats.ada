# nats-ada examples — ports of nats.c/examples

Ports of the C example suite. The buildable tree mirrors the C layout under
`src/` (package `NATS.Examples`); ports that still need library edits live in
`pending/` (same layout, NOT compiled) until the edits below are implemented.

## Mapping

| C source | Ada source | unit | status |
|---|---|---|---|
| publisher.c | src/nats-examples-publisher.adb | Nats.Examples.Publisher | built |
| subscriber.c | src/nats-examples-subscriber.adb | Nats.Examples.Subscriber | built |
| queuegroup.c | src/nats-examples-queuegroup.adb | Nats.Examples.Queue_Group | built |
| replier.c (root) | src/nats-examples-replier-load.adb | Nats.Examples.Replier_Load | built |
| requestor.c (root) | src/nats-examples-requestor-load.adb | Nats.Examples.Requestor_Load | built |
| asynctimeout.c | src/nats-examples-asynctimeout.adb | Nats.Examples.Async_Timeout | built |
| connect.c | src/nats-examples-connect.adb | Nats.Examples.Connect | built |
| js-pub.c | src/nats-examples-js_pub.adb | Nats.Examples.Js_Pub | built (needs -js server) |
| js-sub.c | src/nats-examples-js_sub.adb | Nats.Examples.Js_Sub | built (needs -js server) |
| getstarted/asyncsub.c | src/getstarted/nats-examples-asyncsub.adb | Nats.Examples.Async_Sub | built |
| getstarted/headers.c | src/getstarted/nats-examples-headers.adb | Nats.Examples.Headers | built |
| getstarted/pubbytes.c | src/getstarted/nats-examples-pubbytes.adb | Nats.Examples.Pub_Bytes | built |
| getstarted/pubmsg.c | src/getstarted/nats-examples-pubmsg.adb | Nats.Examples.Pub_Msg | built |
| getstarted/pubstr.c | src/getstarted/nats-examples-pubstr.adb | Nats.Examples.Pub_Str | built |
| getstarted/replier.c | src/getstarted/nats-examples-replier.adb | Nats.Examples.Replier | built |
| getstarted/requestor.c | src/getstarted/nats-examples-requestor.adb | Nats.Examples.Requestor | built |
| getstarted/syncsub.c | src/getstarted/nats-examples-syncsub.adb | Nats.Examples.Sync_Sub | built |
| stan/pub.c | pending/stan/nats-examples-stan-pub.adb | Nats.Examples.STAN.Pub | edit 4 |
| stan/pub-async.c | pending/stan/nats-examples-stan-pub_async.adb | Nats.Examples.STAN.Pub_Async | edit 4 |
| stan/sub.c | pending/stan/nats-examples-stan-sub.adb | Nats.Examples.STAN.Sub | edit 4 |

Shared helpers: `src/nats-examples-utils.{ads,adb}` (package
`Nats.Examples.Utils`) — the parseArgs/printPerf pair from C examples.h.

## Proposed library edits (for me to implement)

### Edit 1 — publish with headers (unblocks getstarted/headers)

In `src/nats-connection.ads`, two new Publish overloads:

```ada
   procedure Publish
     (C       : in out Connection;
      Subject : String;
      Data    : Ada.Streams.Stream_Element_Array;
      Headers : Nats.Headers.Headers);
   procedure Publish
     (C       : in out Connection;
      Subject : String;
      Data    : String;
      Headers : Nats.Headers.Headers);
```

Body sketch: `natsMsg_Create` (subject), transfer each pair of
`Nats.Headers.Flat (Headers)` with `natsMsgHeader_Set` for the first
occurrence of a key and `natsMsgHeader_Add` for repeats (duplicates),
then `natsConnection_PublishMsg`. Optionally add to `Nats.Headers`:

```ada
   procedure Delete (H : in out Headers; Key : String);  -- natsMsgHeader_Delete
```

### Edit 2 — subscribe with a timeout (unblocks asynctimeout)

In `src/nats-connection.ads`, wrapping
`natsConnection_SubscribeTimeout` / `natsConnection_QueueSubscribeTimeout`:

```ada
   function Subscribe
     (C           : in out Connection;
      Subject     : String;
      Handler     : Handler_Access;
      Timeout     : Duration;
      Queue_Group : String := "") return Subscriptions.Subscription;
```

The timeout must be delivered to `Handler.On_Error` as
`Code => Nats.Timeout` (the C callback gets a NULL msg).

### Edit 3 — connection events (unblocks connect)

In `src/nats-connection.ads`, wrapping the C options
`SetRetryOnFailedConnect` / `SetConnectedCB` / `SetClosedCB` and
`natsConnection_GetUrl` / `natsConnection_ReadLastError`:

```ada
   type Connected_Handler is limited interface;
   procedure On_Connected (This : in out Connected_Handler) is null;
   type Connected_Handler_Access is access all Connected_Handler'Class;

   type Closed_Handler is limited interface;
   procedure On_Closed (This : in out Closed_Handler; Error : String) is null;
   type Closed_Handler_Access is access all Closed_Handler'Class;

   --  Function flavor: returns the outcome instead of raising, so
   --  Nats.Not_Yet_Connected (retry-on-failed-connect) is observable
   --  as a value. The existing procedure flavor stays as-is.
   function Connect
     (C                       : in out Connection;
      Url                     : String := "nats://localhost:4222";
      Name                    : String := "";
      Username                : String := "";
      Password                : String := "";
      Reconnect               : Boolean := True;
      Reconnect_Wait          : Duration := 2.0;
      Max_Reconnect           : Integer := -1;
      Retry_On_Failed_Connect : Boolean := False;
      Connected_CB            : Connected_Handler_Access := null;
      Closed_CB               : Closed_Handler_Access := null)
      return Nats.Status_Code;

   function Connected_URL (C : Connection) return String;
   function Read_Last_Error (C : Connection) return String;
```

### Edit 4 — Nats.Streaming (unblocks stan/)

New thick package `src/nats-streaming.ads` (body wraps the generated thin
stan layer, same controlled/RAII style as Nats.Connection):

```ada
package Nats.Streaming is
   type Stan_Connection   is tagged limited private;
   type Stan_Subscription is tagged private;
   type Stan_Message      is tagged limited private;

   type Pub_Ack_Handler is interface;
   procedure On_Ack
     (This : in out Pub_Ack_Handler; Guid : String; Error : String) is null;
   type Pub_Ack_Handler_Access is access all Pub_Ack_Handler'Class;

   type Connection_Lost_Handler is interface;
   procedure On_Lost
     (This : in out Connection_Lost_Handler; Error : String) is null;
   type Connection_Lost_Handler_Access is
     access all Connection_Lost_Handler'Class;

   type Msg_Handler is interface;
   procedure On_Data
     (This : in out Msg_Handler; Channel : String; Msg : Stan_Message) is null;
   type Msg_Handler_Access is access all Msg_Handler'Class;

   type Deliver_Position is (From_Last, From_All, From_Sequence);

   function Connect
     (Cluster       : String := "test-cluster";
      Client_ID     : String := "client";
      Url           : String := "nats://localhost:4222";
      Ping_Interval : Duration := 30.0;
      Ping_Max      : Integer := 5;
      Conn_Lost_CB  : Connection_Lost_Handler_Access := null)
      return Stan_Connection;   -- raises Nats.Error on failure

   procedure Publish (SC : in out Stan_Connection; Channel : String;
                      Data : Ada.Streams.Stream_Element_Array);
   procedure Publish (SC : in out Stan_Connection; Channel : String;
                      Data : String);
   procedure Publish_Async
     (SC     : in out Stan_Connection; Channel : String;
      Data   : Ada.Streams.Stream_Element_Array;
      Ack_CB : Pub_Ack_Handler_Access := null);
   procedure Publish_Async
     (SC     : in out Stan_Connection; Channel : String; Data : String;
      Ack_CB : Pub_Ack_Handler_Access := null);

   function Subscribe
     (SC             : in out Stan_Connection;
      Channel        : String;
      Handler        : Msg_Handler_Access;
      Queue_Group    : String := "";
      Durable_Name   : String := "";
      Position       : Deliver_Position := From_Last;
      Start_Sequence : Unsigned_64 := 0;
      Manual_Ack     : Boolean := False;
      Max_Inflight   : Integer := 1000;
      Ack_Wait       : Duration := 30.0) return Stan_Subscription;

   procedure Unsubscribe (S : in out Stan_Subscription);
   procedure Close (S : in out Stan_Subscription);
   procedure Close (SC : in out Stan_Connection);

   function Sequence (M : Stan_Message) return Unsigned_64;
   function Is_Redelivered (M : Stan_Message) return Boolean;
   function Data_Length (M : Stan_Message) return Ada.Streams.Stream_Element_Count;
   function Bytes (M : Stan_Message) return Ada.Streams.Stream_Element_Array;
   function Text (M : Stan_Message) return String;
private
   --  Stan_Message mirrors Nats.Messages.Message: a zero-copy view over
   --  the C natsMsg data buffer.
end Nats.Streaming;
```

C library prerequisite: the DLL was built with `NATS_BUILD_STREAMING=OFF`
(0 stan exports). Rebuild with `-DNATS_BUILD_STREAMING=ON` (protobuf-c
needed on Windows), relink the examples and copy the new `libnats.dll`
next to the binaries. The thin layer already contains the Streaming
declarations; verify them against the streaming-enabled build.

## Not ported (core pass scope)

- js-pub.c, js-sub.c — need the `Nats.JetStream` package (agreed: later).
- kv-get-async.c — needs a `Nats.KV` package.
- micro-arithmetics.c, micro-func.c, micro-hello.c, micro-sequence.c,
  micro-stats.c — need a `Nats.Micro` package.
- libevent-pub.c, libevent-sub.c, libuv-pub.c, libuv-sub.c — event-loop
  adapters, separate concern.
- docs/*.c — documentation tree, reference only.

## Deviations worth knowing

- natsStatistics has no thick equivalent yet: the root benchmark examples
  print the performance line and the subscription counters instead.
- The C async replier replies from inside the callback; the thick
  `Handler.On_Data` has no connection handle, so the load replier serves
  both C modes from the pull loop.
- The STAN sub example does not trap Ctrl-C (the handler has no
  subscription handle to close; the main loop closes after `count`).
- The C examples print `name = "worker"` by default in asynctimeout and
  always use the queue group there; the port keeps that behavior.



