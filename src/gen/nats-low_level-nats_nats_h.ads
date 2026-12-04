pragma Ada_2012;

pragma Style_Checks (Off);
pragma Warnings (Off, "-gnatwu");

with Interfaces.C; use Interfaces.C;
with System;
--  with NATS.Low_Level.bits_stdint_intn_h;
with Interfaces.C.Extensions;
with Interfaces.C.Strings;
-- with NATS.Low_Level.bits_stdint_uintn_h;
with NATS.Low_Level.nats_status_h;
--  with NATS.Low_Level.stddef_h;
--  limited with NATS.Low_Level.bits_types_struct_FILE_h;
with Interfaces.C_Streams;

package NATS.Low_Level.nats_nats_h is

   NATS_DEFAULT_URL : aliased constant String :=
     "nats://localhost:4222" & ASCII.NUL;  --  nats/nats.h:86

   JSMsgSize : aliased constant String :=
     "Nats-Msg-Size" & ASCII.NUL;  --  nats/nats.h:97

   JSMsgRollup : aliased constant String :=
     "Nats-Rollup" & ASCII.NUL;  --  nats/nats.h:111

   JSMsgRollupSubject : aliased constant String :=
     "sub" & ASCII.NUL;  --  nats/nats.h:120

   JSMsgRollupAll : aliased constant String :=
     "all" & ASCII.NUL;  --  nats/nats.h:129

   JSStream       : aliased constant String :=
     "Nats-Stream" & ASCII.NUL;  --  nats/nats.h:132
   JSSequence     : aliased constant String :=
     "Nats-Sequence" & ASCII.NUL;  --  nats/nats.h:133
   JSLastSequence : aliased constant String :=
     "Nats-Last-Sequence" & ASCII.NUL;  --  nats/nats.h:134
   JSTimeStamp    : aliased constant String :=
     "Nats-Time-Stamp" & ASCII.NUL;  --  nats/nats.h:135
   JSSubject      : aliased constant String :=
     "Nats-Subject" & ASCII.NUL;  --  nats/nats.h:136
   --  arg-macro: procedure nats_CheckCompatibility ()
   --    nats_CheckCompatibilityImpl(NATS_VERSION_REQUIRED_NUMBER, NATS_VERSION_NUMBER, NATS_VERSION_STRING)

   MICRO_API_PREFIX : aliased constant String :=
     "$SRV" & ASCII.NUL;  --  nats/nats.h:10744

   MICRO_INFO_RESPONSE_TYPE : aliased constant String :=
     "io.nats.micro.v1.info_response" & ASCII.NUL;  --  nats/nats.h:10749

   MICRO_INFO_VERB : aliased constant String :=
     "INFO" & ASCII.NUL;  --  nats/nats.h:10754

   MICRO_PING_RESPONSE_TYPE : aliased constant String :=
     "io.nats.micro.v1.ping_response" & ASCII.NUL;  --  nats/nats.h:10759

   MICRO_PING_VERB : aliased constant String :=
     "PING" & ASCII.NUL;  --  nats/nats.h:10764

   MICRO_STATS_RESPONSE_TYPE : aliased constant String :=
     "io.nats.micro.v1.stats_response" & ASCII.NUL;  --  nats/nats.h:10769

   MICRO_STATS_VERB : aliased constant String :=
     "STATS" & ASCII.NUL;  --  nats/nats.h:10774

   MICRO_STATUS_HDR : aliased constant String :=
     "Nats-Status" & ASCII.NUL;  --  nats/nats.h:10780

   MICRO_ERROR_HDR : aliased constant String :=
     "Nats-Service-Error" & ASCII.NUL;  --  nats/nats.h:10786

   MICRO_ERROR_CODE_HDR : aliased constant String :=
     "Nats-Service-Error-Code" & ASCII.NUL;  --  nats/nats.h:10792
   --  arg-macro: procedure microError_Ignore (__err)
   --    microError_Destroy(__err)

   -- Copyright 2015-2026 The NATS Authors
   -- Licensed under the Apache License, Version 2.0 (the "License");
   -- you may not use this file except in compliance with the License.
   -- You may obtain a copy of the License at
   -- http://www.apache.org/licenses/LICENSE-2.0
   -- Unless required by applicable law or agreed to in writing, software
   -- distributed under the License is distributed on an "AS IS" BASIS,
   -- WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
   -- See the License for the specific language governing permissions and
   -- limitations under the License.
   --* \def NATS_EXTERN
   -- *  \brief Needed for shared library.
   -- *
   -- *  Based on the platform this is compiled on, it will resolve to
   -- *  the appropriate instruction so that objects are properly exported
   -- *  when building the shared library.
   --

   subtype natsSock is int;  -- nats/nats.h:50

   --! \mainpage %NATS C client.
   -- *
   -- * \section intro_sec Introduction
   -- *
   -- * The %NATS C Client is part of %NATS, an open-source cloud-native
   -- * messaging system, and is supported by [Synadia Communications Inc.](http://www.synadia.com).
   -- * This client, written in C, follows the go client closely, but
   -- * diverges in some places.
   -- *
   -- * \section install_sec Installation
   -- *
   -- * Instructions to build and install the %NATS C Client can be
   -- * found at the [NATS C Client GitHub page](https://github.com/nats-io/nats.c)
   -- *
   -- * \section faq_sec Frequently Asked Questions
   -- *
   -- * Some of the frequently asked questions can be found [here](https://github.com/nats-io/nats.c#faq)
   -- *
   -- * \section other_doc_section Other Documentation
   -- *
   -- * This documentation focuses on the %NATS C Client API; for additional
   -- * information, refer to the following:
   -- *
   -- * - [General Documentation for nats.io](http://nats.io/documentation)
   -- * - [NATS C Client found on GitHub](https://github.com/nats-io/nats.c)
   -- * - [The NATS Server (nats-server) found on GitHub](https://github.com/nats-io/nats-server)
   --

   --* \brief The default `NATS Server` URL.
   -- *
   -- *  This is the default URL a `NATS Server`, running with default listen
   -- *  port, can be reached at.
   --

   --* \brief Message header for JetStream messages representing the message payload size
   -- *
   -- * When creating a JetStream consumer, if the `HeadersOnly` boolean is specified,
   -- * the subscription will receive messages with headers only (no message payload),
   -- * and a header of this name containing the size of the message payload that was
   -- * omitted.
   -- *
   -- * @see jsConsumerConfig
   --

   --* \brief Message header for JetStream message for rollup
   -- *
   -- * If message is sent to a stream's subject with this header set, and the stream
   -- * is configured with `AllowRollup` option, then the server will insert this
   -- * message and delete all previous messages in the stream.
   -- *
   -- * If the header is set to #JSMsgRollupSubject, then only messages on the
   -- * specific subject this message is sent to are deleted.
   -- *
   -- * If the header is set to #JSMsgRollupAll, then all messages on all subjects
   -- * are deleted.
   --

   --* \brief Message header value causing rollup per subject
   -- *
   -- * This is a possible value for the #JSMsgRollup header indicating that only
   -- * messages for the subject the rollup message is sent will be removed.
   -- *
   -- * @see JSMsgRollup
   --

   --* \brief Message header value causing rollup for all subjects
   -- *
   -- * This is a possible value for the #JSMsgRollup header indicating that all
   -- * messages for all subjects will be removed.
   -- *
   -- * @see JSMsgRollup
   --

   -- Headers for republished messages and direct get.
   -- Types.
   --* \defgroup typesGroup Types
   -- *
   -- *  NATS Types.
   -- *  @{
   --

   --* \brief A connection to a `NATS Server`.
   -- *
   -- * A #natsConnection represents a bare connection to a `NATS Server`. It will
   -- * send and receive byte array payloads.
   --

   type uu_natsConnection is null record;   -- incomplete struct

   subtype natsConnection is uu_natsConnection;  -- nats/nats.h:152

   --* \brief Statistics of a #natsConnection
   -- *
   -- * Tracks various statistics received and sent on a connection,
   -- * including counts for messages and bytes.
   --

   type uu_natsStatistics is null record;   -- incomplete struct

   subtype natsStatistics is uu_natsStatistics;  -- nats/nats.h:159

   --* \brief Interest on a given subject.
   -- *
   -- * A #natsSubscription represents interest in a given subject.
   --

   type uu_natsSubscription is null record;   -- incomplete struct

   subtype natsSubscription is uu_natsSubscription;  -- nats/nats.h:165

   --* \brief A structure holding a subject, optional reply and payload.
   -- *
   -- * #natsMsg is a structure used by Subscribers and
   -- * #natsConnection_PublishMsg().
   --

   type uu_natsMsg is null record;   -- incomplete struct

   subtype natsMsg is uu_natsMsg;  -- nats/nats.h:172

   --* \brief Way to configure a #natsConnection.
   -- *
   -- * Options can be used to create a customized #natsConnection.
   --

   type uu_natsOptions is null record;   -- incomplete struct

   subtype natsOptions is uu_natsOptions;  -- nats/nats.h:178

   --* \brief Unique subject often used for point-to-point communication.
   -- *
   -- * This can be used as the reply for a request. Inboxes are meant to be
   -- * unique so that replies can be sent to a specific subscriber. That
   -- * being said, inboxes can be shared across multiple subscribers if
   -- * desired.
   --

   subtype natsInbox is char;  -- nats/nats.h:187

   --* \brief Map with key being a string and value being an array of strings.
   -- *
   -- * This is represented as a map, with the key being a string and value being an array of strings.
   --

   type uu_natsHeader is null record;   -- incomplete struct

   subtype natsHeader is uu_natsHeader;  -- nats/nats.h:193

   -- Forward declaration
   type natsThreadStartedHandler is access procedure (arg1 : System.Address)
   with Convention => C;  -- nats/nats.h:197

   --* \brief An initial configuration for NATS client. Provides control over the
   -- * threading model, and sets many default option values.
   -- *
   -- * @see natsOptions_Create
   --

   type uu_natsClientConfig is record
      DefaultWriteDeadline        :
        aliased Interfaces.Integer_64;  -- nats/nats.h:207
      LockSpinCount               :
        aliased Interfaces.Integer_64;  -- nats/nats.h:209
      DefaultToThreadPool         :
        aliased Extensions.bool;  -- nats/nats.h:212
      ThreadPoolMax               : aliased int;  -- nats/nats.h:213
      DefaultRepliesToThreadPool  :
        aliased Extensions.bool;  -- nats/nats.h:216
      UseSeparatePoolForReplies   :
        aliased Extensions.bool;  -- nats/nats.h:217
      ReplyThreadPoolMax          : aliased int;  -- nats/nats.h:218
      ThreadStartedHandler        :
        natsThreadStartedHandler;  -- nats/nats.h:221
      ThreadStartedHandlerClosure : System.Address;  -- nats/nats.h:222
   end record
   with Convention => C_Pass_By_Copy;  -- nats/nats.h:205

   -- Subscription message delivery thread control
   -- Reply message delivery thread control
   -- Callback invoked when a thread created by the library starts
   subtype natsClientConfig is uu_natsClientConfig;  -- nats/nats.h:224

   --* \brief A list of NATS messages.
   -- *
   -- * Used by some APIs which return a list of #natsMsg objects.
   -- *
   -- * Those APIs will not create the object, but instead initialize
   -- * the object to which a pointer to that object will be passed to it.
   -- * Typically, the user will define the object on the stack and
   -- * pass a pointer to this object to APIs that require a pointer
   -- * to a #natsMsgList object.
   -- *
   -- * Similarly, calling #natsMsgList_Destroy will call #natsMsg_Destroy
   -- * on any message still in the list, free the array containing pointers
   -- * to the messages, but not free the #natsMsgList object itself.
   -- *
   -- * \note If the user wants to keep some of the messages from the
   -- * list, the pointers of those messages in the `Msgs` array should
   -- * be set to `NULL`. The value `Count` MUST not be changed. The
   -- * function #natsMsgList_Destroy will iterate through all
   -- * pointers in the list and only destroy the ones that have not
   -- * been set to `NULL`.
   -- *
   -- * @see natsMsgList_Destroy
   --

   type natsMsgList is record
      Msgs  : System.Address;  -- nats/nats.h:251
      Count : aliased int;  -- nats/nats.h:252
   end record
   with Convention => C_Pass_By_Copy;  -- nats/nats.h:249

   --* \brief A type to represent user-provided metadata, a list of k=v pairs.
   -- *
   -- * Used in JetStream, object store and microservice configurations.
   --

   --*
   --         * @brief User-provided metadata for the stream, encoded as an array of {"key", "value",...}
   --

   type natsMetadata is record
      List  : System.Address;  -- nats/nats.h:265
      Count : aliased int;  -- nats/nats.h:269
   end record
   with Convention => C_Pass_By_Copy;  -- nats/nats.h:260

   --*
   --         * @brief Number of key/value pairs in Metadata, 1/2 of the length of the array.
   --

   --*
   -- * The JetStream context. Use for JetStream assets management and communication.
   -- *
   -- * \warning A context MUST not be destroyed concurrently with #jsCtx API calls
   -- * (for instance #js_Publish or #js_PublishAsync, etc...). However, it
   -- * is safe to destroy the context while a #jsPubAckErrHandler callback is
   -- * running or while inside #js_PublishAsyncComplete.
   --

   type uu_jsCtx is null record;   -- incomplete struct

   subtype jsCtx is uu_jsCtx;  -- nats/nats.h:281

   --*
   -- * The JetStream atomic batch context. Use for JetStream atomic batch publish.
   --

   type uu_jsAtomicBatchCtx is null record;   -- incomplete struct

   subtype jsAtomicBatchCtx is uu_jsAtomicBatchCtx;  -- nats/nats.h:286

   --*
   -- * Options for scheduled jetstream messages; sent as part of #jsPubOptions.
   -- *
   -- * \note The stream must have AllowMsgSchedules configured
   --

   --/< The schedule the message will be published on. Can be set as intervals (@every 1m),
   type jsScheduleOptions is record
      Schedule               :
        Interfaces.C.Strings.chars_ptr;  -- nats/nats.h:294
      Target                 :
        Interfaces.C.Strings.chars_ptr;  -- nats/nats.h:297
      Source                 :
        Interfaces.C.Strings.chars_ptr;  -- nats/nats.h:298
      TTL                    :
        aliased Interfaces.Integer_64;  -- nats/nats.h:301
      TimeZone               :
        Interfaces.C.Strings.chars_ptr;  -- nats/nats.h:302
      Rollup                 : aliased Extensions.bool;  -- nats/nats.h:304
      CancelScheduledSubject :
        Interfaces.C.Strings.chars_ptr;  -- nats/nats.h:305
   end record
   with Convention => C_Pass_By_Copy;  -- nats/nats.h:293

   --/  predefined schedules (@yearly, @monthly, @weekly, @daily, @hourly),
   --/  or in a cron format (* * * * * *).
   --/< The subject the message will be delivered to.
   --/< Instructs the schedule to read the last message on the given subject and
   --/  publish it to the target. If no message exists on the source subject, the
   --/  schedule's own body and headers is published as a fallback. Wildcards are not supported.
   --/< When publishing sets a TTL (in milliseconds) on the message if the stream supports per message TTLs.
   --/< The time zone used for the Cron schedule. If not specified, the Cron schedule will be
   --/  in UTC. Not allowed to be used if the schedule is not a Cron schedule.
   --/< When publishing sets a Rollup on the message.
   --/< Subject of scheduled message to be canceled.
   --*
   -- * JetStream publish options.
   -- *
   -- * These are options that you can provide to JetStream publish APIs.
   -- *
   -- * The common usage will be to initialize a structure on the stack by
   -- * calling #jsPubOptions_Init. Note that strings are owned by
   -- * the application and need to be valid for the duration of the API
   -- * call this object is passed to.
   -- *
   -- * \note It is the user responsibility to free the strings if they
   -- * have been allocated.
   -- *
   -- * @see jsPubOptions_Init
   --

   --/< Amount of time (in milliseconds) to wait for a publish response, default will the context's Wait value.
   type jsPubOptions is record
      MaxWait                     :
        aliased Interfaces.Integer_64;  -- nats/nats.h:326
      MsgId                       :
        Interfaces.C.Strings.chars_ptr;  -- nats/nats.h:327
      ExpectStream                :
        Interfaces.C.Strings.chars_ptr;  -- nats/nats.h:328
      ExpectLastMsgId             :
        Interfaces.C.Strings.chars_ptr;  -- nats/nats.h:329
      ExpectLastSeq               :
        aliased Interfaces.Unsigned_64;  -- nats/nats.h:330
      ExpectLastSubjectSeq        :
        aliased Interfaces.Unsigned_64;  -- nats/nats.h:331
      ExpectLastSubjectSeqSubject :
        Interfaces.C.Strings.chars_ptr;  -- nats/nats.h:332
      ExpectNoMessage             :
        aliased Extensions.bool;  -- nats/nats.h:333
      MsgTTL                      :
        aliased Interfaces.Integer_64;  -- nats/nats.h:334
      Schedule                    :
        aliased jsScheduleOptions;  -- nats/nats.h:335
   end record
   with Convention => C_Pass_By_Copy;  -- nats/nats.h:324

   --/< Message ID used for de-duplication.
   --/< Expected stream to respond from the publish call.
   --/< Expected last message ID in the stream.
   --/< Expected last message sequence in the stream.
   --/< Expected last message sequence for the subject in the stream.
   --/< Expected subject for the sequence set with 'ExpectLastSubjectSeq'.
   --/< Expected no message (that is, sequence == 0) for the subject in the stream.
   --/< Message time to live (TTL) in milliseconds, used by the server to expire the message. Requires nats-server v2.11.0 or later.
   --/< Schedule options for the message, see #jsScheduleOptions.
   --/  Requires nats-server v2.14.0 or later.
   --*
   -- * Determines how messages in a set are retained.
   --

   --/< Specifies that messages are retained until any given limit is reached, which could be one of MaxMsgs, MaxBytes, or MaxAge. This is the default.
   --/< Specifies that when all known observables have acknowledged a message it can be removed.
   --/< Specifies that when the first worker or subscriber acknowledges the message it can be removed.
   type jsRetentionPolicy is
     (js_LimitsPolicy, js_InterestPolicy, js_WorkQueuePolicy)
   with Convention => C;  -- nats/nats.h:349

   --*
   -- * Determines how to proceed when limits of messages or bytes are reached.
   --

   --/< Will remove older messages to return to the limits. This is the default.
   --/< Will fail to store new messages.
   type jsDiscardPolicy is (js_DiscardOld, js_DiscardNew)
   with Convention => C;  -- nats/nats.h:359

   --*
   -- * Determines how messages are stored for retention.
   --

   --/< Specifies on disk storage. It's the default.
   --/< Specifies in memory only.
   type jsStorageType is (js_FileStorage, js_MemoryStorage)
   with Convention => C;  -- nats/nats.h:369

   --*
   -- * Determines how messages are compressed when stored for retention.
   --

   --/< Specifies no compression. It's the default.
   --/< Specifies S2.
   type jsStorageCompression is
     (js_StorageCompressionNone, js_StorageCompressionS2)
   with Convention => C;  -- nats/nats.h:378

   --*
   -- * Determines how the consumer should select the first message to deliver.
   --

   --/< Starts from the very beginning of a stream. This is the default.
   --/< Starts with the last sequence received.
   --/< Starts with messages sent after the consumer is created.
   --/< Starts from a given sequence.
   --/< Starts from a given UTC time (number of nanoseconds since epoch)
   --/< Starts with the last message for all subjects received.
   type jsDeliverPolicy is
     (js_DeliverAll,
      js_DeliverLast,
      js_DeliverNew,
      js_DeliverByStartSequence,
      js_DeliverByStartTime,
      js_DeliverLastPerSubject)
   with Convention => C;  -- nats/nats.h:392

   --*
   -- * Determines how the consumer should acknowledge delivered messages.
   --

   --/< Requires ack or nack for all messages.
   --/< Requires no acks for delivered messages.
   --/< When acking a sequence number, this implicitly acks all sequences below this one as well.
   type jsAckPolicy is (js_AckExplicit, js_AckNone, js_AckAll)
   with Convention => C;  -- nats/nats.h:404

   --*
   -- * Determines how the consumer should replay messages it already has queued in the stream.
   --

   --/< Replays messages as fast as possible.
   --/< Maintains the same timing as the messages were received.
   type jsReplayPolicy is (js_ReplayInstant, js_ReplayOriginal)
   with Convention => C;  -- nats/nats.h:414

   --*
   -- * Determines what persistence mode the stream uses
   --

   --/< Writes are immediately flushed, acknowledgement sent after message is stored
   --/< Writes are flushed asynchronously, acknowledgement may be sent before message is stored
   type jsPersistModeType is (js_PersistDefault, js_PersistAsync)
   with Convention => C;  -- nats/nats.h:423

   --*
   -- * Used to guide placement of streams in clustered JetStream.
   -- *
   -- * Initialize the object with #jsPlacement_Init.
   -- *
   -- * \note The strings are applications owned and will not be freed by the library.
   -- *
   -- * See #jsStreamConfig for information on how to configure a stream.
   -- *
   -- * @see jsPlacement_Init
   --

   type jsPlacement is record
      Cluster : Interfaces.C.Strings.chars_ptr;  -- nats/nats.h:438
      Tags    : System.Address;  -- nats/nats.h:439
      TagsLen : aliased int;  -- nats/nats.h:440
   end record
   with Convention => C_Pass_By_Copy;  -- nats/nats.h:436

   --*
   -- * Allows you to qualify access to a stream source in another account.
   -- *
   -- * Initialize the object with #jsExternalStream_Init.
   -- *
   -- * \note The strings are applications owned and will not be freed by the library.
   -- *
   -- * See #jsStreamConfig for information on how to configure a stream.
   --

   type jsExternalStream is record
      APIPrefix     : Interfaces.C.Strings.chars_ptr;  -- nats/nats.h:455
      DeliverPrefix : Interfaces.C.Strings.chars_ptr;  -- nats/nats.h:456
   end record
   with Convention => C_Pass_By_Copy;  -- nats/nats.h:453

   --*
   -- * Dictates how streams can source from other streams.
   -- *
   -- * Initialize the object with #jsStreamSource_Init.
   -- *
   -- * \note The strings are applications owned and will not be freed by the library.
   -- *
   -- * \note The `OptStartTime` needs to be expressed as the number of nanoseconds
   -- * passed since 00:00:00 UTC Thursday, 1 January 1970.
   -- *
   -- * See #jsStreamConfig for information on how to configure a stream.
   --

   type jsStreamSource is record
      Name          : Interfaces.C.Strings.chars_ptr;  -- nats/nats.h:474
      OptStartSeq   : aliased Interfaces.Unsigned_64;  -- nats/nats.h:475
      OptStartTime  : aliased Interfaces.Integer_64;  -- nats/nats.h:476
      FilterSubject : Interfaces.C.Strings.chars_ptr;  -- nats/nats.h:477
      External      : access jsExternalStream;  -- nats/nats.h:478
      Domain        : Interfaces.C.Strings.chars_ptr;  -- nats/nats.h:482
   end record
   with Convention => C_Pass_By_Copy;  -- nats/nats.h:472

   --/< UTC time expressed as number of nanoseconds since epoch.
   -- Domain and External are mutually exclusive.
   -- If Domain is set, an External value will be created with
   -- the APIPrefix constructed based on the Domain value.
   --*
   -- * Allows a source subject to be mapped to a destination subject for republishing.
   --

   type jsRePublish is record
      Source      : Interfaces.C.Strings.chars_ptr;  -- nats/nats.h:491
      Destination : Interfaces.C.Strings.chars_ptr;  -- nats/nats.h:492
      HeadersOnly : aliased Extensions.bool;  -- nats/nats.h:493
   end record
   with Convention => C_Pass_By_Copy;  -- nats/nats.h:489

   --*
   -- * SubjectTransformConfig is for applying a subject transform (to matching
   -- * messages) before doing anything else when a new message is received
   --

   type jsSubjectTransformConfig is record
      Source      : Interfaces.C.Strings.chars_ptr;  -- nats/nats.h:503
      Destination : Interfaces.C.Strings.chars_ptr;  -- nats/nats.h:504
   end record
   with Convention => C_Pass_By_Copy;  -- nats/nats.h:501

   --*
   -- * SubjectTransformConfig is for applying a subject transform (to matching
   -- * messages) before doing anything else when a new message is received
   --

   type jsStreamConsumerLimits is record
      InactiveThreshold : aliased Interfaces.Integer_64;  -- nats/nats.h:513
      MaxAckPending     : aliased int;  -- nats/nats.h:514
   end record
   with Convention => C_Pass_By_Copy;  -- nats/nats.h:511

   --*
   -- * Configuration of a JetStream stream.
   -- *
   -- * There are sensible defaults for most. If no subjects are
   -- * given the name will be used as the only subject.
   -- *
   -- * In order to add/update a stream, a configuration needs to be set.
   -- * The typical usage would be to initialize all required objects on the stack
   -- * and configure them, then pass the pointer to the configuration to
   -- * #js_AddStream or #js_UpdateStream.
   -- *
   -- * \note The strings are applications owned and will not be freed by the library.
   -- *
   -- * \note NATS server 2.10 added user-provided Metadata, storage Compression
   -- * type, FirstSeq to specify the starting sequence number, and SubjectTransform.
   -- *
   -- * @see jsStreamConfig_Init
   -- *
   -- * \code{.unparsed}
   -- * jsStreamConfig   sc;
   -- * jsPlacement      p;
   -- * jsStreamSource   m;
   -- * jsExternalStream esm;
   -- * jsStreamSource   s1;
   -- * jsStreamSource   s2;
   -- * jsExternalStream esmS2;
   -- * const char       *subjects[]     = {"foo", "bar"};
   -- * const char       *tags[]         = {"tag1", "tag2"};
   -- * jsStreamSource   *sources[]      = {&s1, &s2};
   -- * jsRePublish      rp;
   -- *
   -- * jsStreamConfig_Init(&sc);
   -- *
   -- * jsPlacement_Init(&p);
   -- * p.Cluster = "MyCluster";
   -- * p.Tags = tags;
   -- * p.TagsLen = 2;
   -- *
   -- * jsStreamSource_Init(&m);
   -- * m.Name = "AStream";
   -- * m.OptStartSeq = 100;
   -- * m.FilterSubject = "foo";
   -- * jsExternalStream_Init(&esm);
   -- * esm.APIPrefix = "mirror.prefix.";
   -- * esm.DeliverPrefix = "deliver.prefix.";
   -- * m.External = &esm;
   -- *
   -- * jsStreamSource_Init(&s1);
   -- * s1.Name = "StreamOne";
   -- * s1.OptStartSeq = 10;
   -- * s1.FilterSubject = "stream.one";
   -- *
   -- * jsStreamSource_Init(&s2);
   -- * s2.Name = "StreamTwo";
   -- * s2.FilterSubject = "stream.two";
   -- * jsExternalStream_Init(&esmS2);
   -- * esmS2.APIPrefix = "mirror.prefix.";
   -- * esmS2.DeliverPrefix = "deliver.prefix.";
   -- * s2.External = &esmS2;
   -- *
   -- * sc.Name = "MyStream";
   -- * sc.Subjects = subjects;
   -- * sc.SubjectsLen = 2;
   -- * sc.Retention = js_InterestPolicy;
   -- * sc.Replicas = 3;
   -- * sc.Placement = &p;
   -- * sc.Mirror = &m;
   -- * sc.Sources = sources;
   -- * sc.SourcesLen = 2;
   -- *
   -- * // For RePublish subject:
   -- * jsRePublish_Init(&rp);
   -- * rp.Source = ">";
   -- * rp.Destination = "RP.>";
   -- * sc.RePublish = &rp;
   -- *
   -- * s = js_AddStream(&si, js, &sc, NULL, &jerr);
   -- * \endcode
   --

   type jsStreamConfig is record
      Name                   :
        Interfaces.C.Strings.chars_ptr;  -- nats/nats.h:597
      Description            :
        Interfaces.C.Strings.chars_ptr;  -- nats/nats.h:598
      Subjects               : System.Address;  -- nats/nats.h:599
      SubjectsLen            : aliased int;  -- nats/nats.h:600
      Retention              : aliased jsRetentionPolicy;  -- nats/nats.h:601
      MaxConsumers           :
        aliased Interfaces.Integer_64;  -- nats/nats.h:602
      MaxMsgs                :
        aliased Interfaces.Integer_64;  -- nats/nats.h:603
      MaxBytes               :
        aliased Interfaces.Integer_64;  -- nats/nats.h:604
      MaxAge                 :
        aliased Interfaces.Integer_64;  -- nats/nats.h:605
      MaxMsgsPerSubject      :
        aliased Interfaces.Integer_64;  -- nats/nats.h:606
      MaxMsgSize             :
        aliased Interfaces.Integer_32;  -- nats/nats.h:607
      Discard                : aliased jsDiscardPolicy;  -- nats/nats.h:608
      Storage                : aliased jsStorageType;  -- nats/nats.h:609
      Replicas               :
        aliased Interfaces.Integer_64;  -- nats/nats.h:610
      NoAck                  : aliased Extensions.bool;  -- nats/nats.h:611
      Template               :
        Interfaces.C.Strings.chars_ptr;  -- nats/nats.h:612
      Duplicates             :
        aliased Interfaces.Integer_64;  -- nats/nats.h:613
      Placement              : access jsPlacement;  -- nats/nats.h:614
      Mirror                 : access jsStreamSource;  -- nats/nats.h:615
      Sources                : System.Address;  -- nats/nats.h:616
      SourcesLen             : aliased int;  -- nats/nats.h:617
      Sealed                 : aliased Extensions.bool;  -- nats/nats.h:618
      DenyDelete             : aliased Extensions.bool;  -- nats/nats.h:619
      DenyPurge              : aliased Extensions.bool;  -- nats/nats.h:620
      AllowRollup            : aliased Extensions.bool;  -- nats/nats.h:624
      RePublish              : access jsRePublish;  -- nats/nats.h:628
      AllowDirect            : aliased Extensions.bool;  -- nats/nats.h:632
      MirrorDirect           : aliased Extensions.bool;  -- nats/nats.h:636
      DiscardNewPerSubject   : aliased Extensions.bool;  -- nats/nats.h:640
      Metadata               : aliased natsMetadata;  -- nats/nats.h:645
      Compression            :
        aliased jsStorageCompression;  -- nats/nats.h:649
      FirstSeq               :
        aliased Interfaces.Unsigned_64;  -- nats/nats.h:652
      SubjectTransform       :
        aliased jsSubjectTransformConfig;  -- nats/nats.h:656
      ConsumerLimits         :
        aliased jsStreamConsumerLimits;  -- nats/nats.h:660
      AllowMsgTTL            : aliased Extensions.bool;  -- nats/nats.h:664
      SubjectDeleteMarkerTTL :
        aliased Interfaces.Integer_64;  -- nats/nats.h:669
      PersistMode            : aliased jsPersistModeType;  -- nats/nats.h:673
      AllowAtomic            : aliased Extensions.bool;  -- nats/nats.h:676
      AllowMsgCounter        : aliased Extensions.bool;  -- nats/nats.h:680
      AllowMsgSchedules      : aliased Extensions.bool;  -- nats/nats.h:684
      AllowBatched           : aliased Extensions.bool;  -- nats/nats.h:688
   end record
   with Convention => C_Pass_By_Copy;  -- nats/nats.h:596

   --/< Max age of messages in nanoseconds.
   --/< Seal a stream so no messages can get our or in.
   --/< Restrict the ability to delete messages.
   --/< Restrict the ability to purge messages.
   --/ @brief Allow messages to be placed into the system and purge all
   --/ older messages using a special message header.
   --/ @brief Allow republish of the message after being sequenced and
   --/ stored.
   --/ @brief Allow higher performance, direct access to get individual
   --/ messages. E.g. KeyValue
   --/ @brief Allow higher performance and unified direct access for
   --/ mirrors as well.
   --/ @brief Allow KV like semantics to also discard new on a per subject
   --/ basis
   --/ @brief A user-provided array of key/value pairs, encoded as a string
   --/ array [n1, v1, n2, v2, ...] representing key/value pairs {n1:v1,
   --/ n2:v2, ...}.
   --/ @brief js_StorageCompressionNone (default) or
   --/ js_StorageCompressionS2.
   --/ @brief  the starting sequence number for the stream.
   --/ @brief Applies a subject transform (to matching messages) before
   --/ doing anything else when a new message is received.
   --/ @brief Sets the limits on certain options on all consumers of the
   --/ stream.
   --/ @brief Allow the message to be sent with a time to live (TTL) value.
   --/ Requires nats-server v2.11.0 or later.
   --/ @brief Enables and sets a duration for adding server markers for
   --/ delete, purge and max age limits. In nanoseconds. Requires
   --/ nats-server v2.11.0 or later.
   --/ @brief Sets the persistence mode for the stream. Requires nats-server
   --/ v2.12.0 or later.
   --/ @brief Enables sending atomic batch publishing into the stream
   --/ @brief Allow the message counter to be used for the stream.
   --/ Requires nats-server v2.12.0 or later.
   --/ @brief Allow messages to be scheduled in the stream.
   --/ Requires nats-server v2.14.0 or later.
   --/ @brief Allow batch publishing of messages into the stream.
   --/ Requires nats-server v2.14.0 or later.
   --*
   -- * Information about messages that have been lost
   --

   type jsLostStreamData is record
      Msgs    : access Interfaces.Unsigned_64;  -- nats/nats.h:697
      MsgsLen : aliased int;  -- nats/nats.h:698
      Bytes   : aliased Interfaces.Unsigned_64;  -- nats/nats.h:699
   end record
   with Convention => C_Pass_By_Copy;  -- nats/nats.h:695

   --*
   -- * This indicate that the given `Subject` in a stream contains `Msgs` messages.
   -- *
   -- * @see jsStreamStateSubjects
   --

   type jsStreamStateSubject is record
      Subject : Interfaces.C.Strings.chars_ptr;  -- nats/nats.h:710
      Msgs    : aliased Interfaces.Unsigned_64;  -- nats/nats.h:711
   end record
   with Convention => C_Pass_By_Copy;  -- nats/nats.h:708

   --*
   -- * List of subjects optionally returned in the stream information request.
   -- *
   -- * This structure indicates the number of elements in the list, that is,
   -- * the list contains `Count` #jsStreamStateSubject elements.
   -- *
   -- * To get this list in #jsStreamState, you have to ask for it through #jsOptions.
   -- *
   -- * \code{.unparsed}
   -- * jsStreamInfo *si = NULL;
   -- * jsOptions    o;
   -- *
   -- * jsOptions_Init(&o);
   -- * o.Stream.Info.SubjectsFilter = "foo.>";
   -- * s = js_GetStreamInfo(&si, js, "MY_STREAM", &o, &jerr);
   -- *
   -- * // handle errors and assume si->State.Subjects is not NULL
   -- *
   -- * for (i=0; i<si->State.Subjects->Count; i++)
   -- * {
   -- *      jsStreamStateSubject *subj = &(si->State.Subjects->List[i]);
   -- *      printf("Subject=%s Messages count=%d\n", subj->Subject, (int) subj->Msgs);
   -- * }
   -- * \endcode
   -- *
   -- * @see jsStreamStateSubject
   -- * @see js_GetStreamInfo
   -- * @see jsOptions.Stream.Info.SubjectsFilter
   --

   type jsStreamStateSubjects is record
      List  : access jsStreamStateSubject;  -- nats/nats.h:746
      Count : aliased int;  -- nats/nats.h:747
   end record
   with Convention => C_Pass_By_Copy;  -- nats/nats.h:744

   --*
   -- * Information about the given stream
   -- *
   -- * \note `FirstTime` and `LastTime` are message timestamps expressed as the number
   -- * of nanoseconds passed since 00:00:00 UTC Thursday, 1 January 1970.
   --

   type jsStreamState is record
      Msgs        : aliased Interfaces.Unsigned_64;  -- nats/nats.h:759
      Bytes       : aliased Interfaces.Unsigned_64;  -- nats/nats.h:760
      FirstSeq    : aliased Interfaces.Unsigned_64;  -- nats/nats.h:761
      FirstTime   : aliased Interfaces.Integer_64;  -- nats/nats.h:762
      LastSeq     : aliased Interfaces.Unsigned_64;  -- nats/nats.h:763
      LastTime    : aliased Interfaces.Integer_64;  -- nats/nats.h:764
      NumSubjects : aliased Interfaces.Integer_64;  -- nats/nats.h:765
      Subjects    : access jsStreamStateSubjects;  -- nats/nats.h:766
      NumDeleted  : aliased Interfaces.Unsigned_64;  -- nats/nats.h:767
      Deleted     : access Interfaces.Unsigned_64;  -- nats/nats.h:768
      DeletedLen  : aliased int;  -- nats/nats.h:769
      Lost        : access jsLostStreamData;  -- nats/nats.h:770
      Consumers   : aliased Interfaces.Integer_64;  -- nats/nats.h:771
   end record
   with Convention => C_Pass_By_Copy;  -- nats/nats.h:757

   --/< UTC time expressed as number of nanoseconds since epoch.
   --/< UTC time expressed as number of nanoseconds since epoch.
   --*
   -- * Information about all the peers in the cluster that
   -- * are supporting the stream or consumer.
   --

   type jsPeerInfo is record
      Name    : Interfaces.C.Strings.chars_ptr;  -- nats/nats.h:781
      Current : aliased Extensions.bool;  -- nats/nats.h:782
      Offline : aliased Extensions.bool;  -- nats/nats.h:783
      Active  : aliased Interfaces.Integer_64;  -- nats/nats.h:784
      Lag     : aliased Interfaces.Unsigned_64;  -- nats/nats.h:785
   end record
   with Convention => C_Pass_By_Copy;  -- nats/nats.h:779

   --*
   -- * Information about the underlying set of servers
   -- * that make up the stream or consumer.
   --

   type jsClusterInfo is record
      Name        : Interfaces.C.Strings.chars_ptr;  -- nats/nats.h:795
      Leader      : Interfaces.C.Strings.chars_ptr;  -- nats/nats.h:796
      Replicas    : System.Address;  -- nats/nats.h:797
      ReplicasLen : aliased int;  -- nats/nats.h:798
      RaftGroup   : Interfaces.C.Strings.chars_ptr;  -- nats/nats.h:799
      LeaderSince : aliased Interfaces.Integer_64;  -- nats/nats.h:800
      SystemAcc   : aliased Extensions.bool;  -- nats/nats.h:801
      TrafficAcc  : Interfaces.C.Strings.chars_ptr;  -- nats/nats.h:802
   end record
   with Convention => C_Pass_By_Copy;  -- nats/nats.h:793

   --/< UTC time expressed as number of nanoseconds since epoch.
   --*
   -- * Information about an upstream stream source.
   --

   type jsStreamSourceInfo is record
      Name                 :
        Interfaces.C.Strings.chars_ptr;  -- nats/nats.h:811
      External             : access jsExternalStream;  -- nats/nats.h:812
      Lag                  :
        aliased Interfaces.Unsigned_64;  -- nats/nats.h:813
      Active               : aliased Interfaces.Integer_64;  -- nats/nats.h:814
      FilterSubject        :
        Interfaces.C.Strings.chars_ptr;  -- nats/nats.h:815
      SubjectTransforms    :
        access jsSubjectTransformConfig;  -- nats/nats.h:816
      SubjectTransformsLen : aliased int;  -- nats/nats.h:817
   end record
   with Convention => C_Pass_By_Copy;  -- nats/nats.h:809

   --*
   -- * Information about an alternate stream represented by a mirror.
   --

   type jsStreamAlternate is record
      Name    : Interfaces.C.Strings.chars_ptr;  -- nats/nats.h:826
      Domain  : Interfaces.C.Strings.chars_ptr;  -- nats/nats.h:827
      Cluster : Interfaces.C.Strings.chars_ptr;  -- nats/nats.h:828
   end record
   with Convention => C_Pass_By_Copy;  -- nats/nats.h:824

   --*
   -- * Configuration and current state for this stream.
   -- *
   -- * \note `Created` is the timestamp when the stream was created, expressed as
   -- * the number of nanoseconds passed since 00:00:00 UTC Thursday, 1 January 1970.
   --

   type jsStreamInfo is record
      Config        : access jsStreamConfig;  -- nats/nats.h:840
      Created       : aliased Interfaces.Integer_64;  -- nats/nats.h:841
      State         : aliased jsStreamState;  -- nats/nats.h:842
      Cluster       : access jsClusterInfo;  -- nats/nats.h:843
      Mirror        : access jsStreamSourceInfo;  -- nats/nats.h:844
      Sources       : System.Address;  -- nats/nats.h:845
      SourcesLen    : aliased int;  -- nats/nats.h:846
      Alternates    : System.Address;  -- nats/nats.h:847
      AlternatesLen : aliased int;  -- nats/nats.h:848
   end record
   with Convention => C_Pass_By_Copy;  -- nats/nats.h:838

   --/< UTC time expressed as number of nanoseconds since epoch.
   --*
   -- * List of stream information objects returned by #js_Streams
   -- *
   -- * \note Once done, the list should be destroyed calling #jsStreamInfoList_Destroy
   -- *
   -- * @see jsStreamInfoList_Destroy
   --

   type jsStreamInfoList is record
      List  : System.Address;  -- nats/nats.h:861
      Count : aliased int;  -- nats/nats.h:862
   end record
   with Convention => C_Pass_By_Copy;  -- nats/nats.h:859

   --*
   -- * List of stream names returned by #js_StreamNames
   -- *
   -- * \note Once done, the list should be destroyed calling #jsStreamNamesList_Destroy
   -- *
   -- * @see jsStreamNamesList_Destroy
   --

   type jsStreamNamesList is record
      List  : System.Address;  -- nats/nats.h:875
      Count : aliased int;  -- nats/nats.h:876
   end record
   with Convention => C_Pass_By_Copy;  -- nats/nats.h:873

   --*
   -- * Configuration of a JetStream consumer.
   -- *
   -- * In order to add a consumer, a configuration needs to be set.
   -- * The typical usage would be to initialize all required objects on the stack
   -- * and configure them, then pass the pointer to the configuration to
   -- * #js_AddConsumer.
   -- *
   -- * \note `OptStartTime` needs to be expressed as the number of nanoseconds
   -- * passed since 00:00:00 UTC Thursday, 1 January 1970.
   -- *
   -- * \note The strings are applications owned and will not be freed by the library.
   -- *
   -- * \note `SampleFrequency` is a sampling value, represented as a string such as "50"
   -- * for 50%, that causes the server to produce advisories for consumer ack metrics.
   -- *
   -- * \note `Durable` cannot contain the character ".".
   -- *
   -- * \note `HeadersOnly` means that the subscription will not receive any message payload,
   -- * instead, it will receive only messages headers (if present) with the addition of
   -- * the header #JSMsgSize ("Nats-Msg-Size"), whose value is the payload size.
   -- *
   -- * \note NATS server 2.10 added FilterSubjects, an array of multiple filter
   -- * subjects. It is mutually exclusive with the previously available single
   -- * FilterSubject.
   -- *
   -- * \note NATS server 2.10 added consumer Metadata which contains user-provided
   -- * string name/value pairs.
   -- *
   -- * @see jsConsumerConfig_Init
   -- *
   -- * \code{.unparsed}
   -- * jsConsumerInfo   *ci = NULL;
   -- * jsConsumerConfig cc;
   -- *
   -- * jsConsumerConfig_Init(&cc);
   -- * cc.Durable = "MY_DURABLE";
   -- * cc.DeliverSubject = "foo";
   -- * cc.DeliverPolicy = js_DeliverNew;
   -- *
   -- * s = js_AddConsumer(&ci, js, &cc, NULL, &jerr);
   -- * \endcode
   --

   type jsConsumerConfig is record
      Name               : Interfaces.C.Strings.chars_ptr;  -- nats/nats.h:925
      Durable            : Interfaces.C.Strings.chars_ptr;  -- nats/nats.h:926
      Description        : Interfaces.C.Strings.chars_ptr;  -- nats/nats.h:927
      DeliverPolicy      : aliased jsDeliverPolicy;  -- nats/nats.h:928
      OptStartSeq        : aliased Interfaces.Unsigned_64;  -- nats/nats.h:929
      OptStartTime       : aliased Interfaces.Integer_64;  -- nats/nats.h:930
      AckPolicy          : aliased jsAckPolicy;  -- nats/nats.h:931
      AckWait            : aliased Interfaces.Integer_64;  -- nats/nats.h:932
      MaxDeliver         : aliased Interfaces.Integer_64;  -- nats/nats.h:933
      BackOff            : access Interfaces.Integer_64;  -- nats/nats.h:934
      BackOffLen         : aliased int;  -- nats/nats.h:935
      FilterSubject      : Interfaces.C.Strings.chars_ptr;  -- nats/nats.h:936
      ReplayPolicy       : aliased jsReplayPolicy;  -- nats/nats.h:937
      RateLimit          : aliased Interfaces.Unsigned_64;  -- nats/nats.h:938
      SampleFrequency    : Interfaces.C.Strings.chars_ptr;  -- nats/nats.h:939
      MaxWaiting         : aliased Interfaces.Integer_64;  -- nats/nats.h:940
      MaxAckPending      : aliased Interfaces.Integer_64;  -- nats/nats.h:941
      FlowControl        : aliased Extensions.bool;  -- nats/nats.h:942
      Heartbeat          : aliased Interfaces.Integer_64;  -- nats/nats.h:943
      HeadersOnly        : aliased Extensions.bool;  -- nats/nats.h:944
      MaxRequestBatch    : aliased Interfaces.Integer_64;  -- nats/nats.h:947
      MaxRequestExpires  : aliased Interfaces.Integer_64;  -- nats/nats.h:948
      MaxRequestMaxBytes : aliased Interfaces.Integer_64;  -- nats/nats.h:949
      DeliverSubject     : Interfaces.C.Strings.chars_ptr;  -- nats/nats.h:952
      DeliverGroup       : Interfaces.C.Strings.chars_ptr;  -- nats/nats.h:953
      InactiveThreshold  : aliased Interfaces.Integer_64;  -- nats/nats.h:956
      Replicas           : aliased Interfaces.Integer_64;  -- nats/nats.h:959
      MemoryStorage      : aliased Extensions.bool;  -- nats/nats.h:961
      FilterSubjects     : System.Address;  -- nats/nats.h:965
      FilterSubjectsLen  : aliased int;  -- nats/nats.h:966
      Metadata           : aliased natsMetadata;  -- nats/nats.h:967
      PauseUntil         : aliased Interfaces.Integer_64;  -- nats/nats.h:974
      PriorityPolicy     : Interfaces.C.Strings.chars_ptr;  -- nats/nats.h:979
      PinnedTTL          : aliased Interfaces.Integer_64;  -- nats/nats.h:985
      PriorityGroups     : System.Address;  -- nats/nats.h:988
      PriorityGroupsLen  : aliased int;  -- nats/nats.h:989
   end record
   with Convention => C_Pass_By_Copy;  -- nats/nats.h:923

   --/< UTC time expressed as number of nanoseconds since epoch.
   --/< Redelivery durations expressed in nanoseconds
   --/< Heartbeat interval expressed in number of nanoseconds.
   -- Pull based options.
   --/< Maximum Pull Consumer request batch size.
   --/< Maximum Pull Consumer request expiration, expressed in number of nanoseconds.
   --/< Maximum Pull Consumer request maximum bytes.
   -- Push based options.
   -- Ephemeral inactivity threshold.
   --/< How long the server keeps an ephemeral after detecting loss of interest, expressed in number of nanoseconds.
   -- Generally inherited by parent stream and other markers, now can be configured directly.
   -- Force memory storage.
   -- Configuration options introduced in 2.10
   --/< Multiple filter subjects
   --/< User-provided metadata for the consumer, encoded as an array of {"key", "value",...}
   -- Configuration options introduced in 2.11
   --/ \brief Suspends the consumer until this deadline, represented as
   --/ number of nanoseconds since epoch. Requires nats-server v2.11.0 or
   --/ later.
   --/ \brief Represents the priority policy the consumer is set to. Must be
   --/ "pinned_client" or "overflow". Requires nats-server v2.11.0 or
   --/ later and v2.12.0 or later for "prioritized".
   --/ \brief PinnedTTL represents the time after which the client will be
   --/ unpinned if no new pull requests are sent. Used with
   --/ PriorityPolicyPinned. Expressed in nanoseconds. Requires nats-server
   --/ v2.11.0 or later.
   --/ \brief The list of priority groups this consumer supports.
   --*
   -- * This represents a consumer sequence mismatch between the server and client
   -- * views.
   -- *
   -- * This can help applications find out if messages have been missed. Without
   -- * this and during a disconnect, it would be possible that a subscription
   -- * is not aware that it missed messages from the server. When acknowledgment
   -- * mode is other than #js_AckNone, messages would ultimately be redelivered,
   -- * but for #js_AckNone, they would not. But even with an acknowledgment mode
   -- * this may help finding sooner that something went wrong and let the application
   -- * decide if it wants to recreate the subscription starting at a given
   -- * sequence.
   -- *
   -- * The gap of missing messages could be calculated as `ConsumerServer-ConsumerClient`.
   -- *
   -- * @see natsSubscription_GetSequenceMismatch
   --

   --/< This is the stream sequence that the application should resume from.
   type jsConsumerSequenceMismatch is record
      Stream         : aliased Interfaces.Unsigned_64;  -- nats/nats.h:1011
      ConsumerClient : aliased Interfaces.Unsigned_64;  -- nats/nats.h:1012
      ConsumerServer : aliased Interfaces.Unsigned_64;  -- nats/nats.h:1013
   end record
   with Convention => C_Pass_By_Copy;  -- nats/nats.h:1009

   --/< This is the consumer sequence that was last received by the library.
   --/< This is the consumer sequence last sent by the server.
   --*
   -- * JetStream subscribe options.
   -- *
   -- * These are options that you can provide to JetStream subscribe APIs.
   -- *
   -- * The common usage will be to initialize a structure on the stack by
   -- * calling #jsSubOptions_Init. Note that strings are owned by
   -- * the application and need to be valid for the duration of the API
   -- * call this object is passed to.
   -- *
   -- * \note It is the user responsibility to free the strings if they
   -- * have been allocated.
   -- *
   -- * @see jsSubOptions_Init
   --

   --*
   --         * If specified, the library will only bind to this stream,
   --         * otherwise, the library communicates with the server to
   --         * get the stream name that has the matching subject given
   --         * to the #js_Subscribe family calls.
   --

   --/< If specified, the consumer will be bound to this stream name.
   type jsSubOptions is record
      Stream    : Interfaces.C.Strings.chars_ptr;  -- nats/nats.h:1040
      Consumer  : Interfaces.C.Strings.chars_ptr;  -- nats/nats.h:1050
      Queue     : Interfaces.C.Strings.chars_ptr;  -- nats/nats.h:1065
      ManualAck : aliased Extensions.bool;  -- nats/nats.h:1078
      Config    : aliased jsConsumerConfig;  -- nats/nats.h:1083
      Ordered   : aliased Extensions.bool;  -- nats/nats.h:1104
   end record
   with Convention => C_Pass_By_Copy;  -- nats/nats.h:1032

   --*
   --         * If specified, the #js_Subscribe family calls will only
   --         * attempt to create a subscription for this matching consumer.
   --         *
   --         * That is, the consumer should exist prior to the call,
   --         * either created by the application calling #js_AddConsumer
   --         * or it should have been created with some other tools
   --         * such as the NATS cli.
   --

   --/< If specified, the subscription will be bound to an existing consumer from the `Stream` without attempting to create.
   --*
   --         * If specified, the low level NATS subscription will be a
   --         * queue subscription, which means that the load on the
   --         * delivery subject will be balanced across multiple members
   --         * of the same queue group.
   --         *
   --         * This makes sense only if the delivery subject in the
   --         * `Config` field of #jsSubOptions is the same for the
   --         * members of the same group.
   --         *
   --         * When no `Durable` name is specified in the `Config` block, then the
   --         * queue name will be used as the consumer's durable name. In this case,
   --         * the queue name cannot contain the character ".".
   --

   --/< Queue name for queue subscriptions.
   --*
   --         * This has meaning only for asynchronous subscriptions,
   --         * and only if the consumer's acknowledgment mode is
   --         * other than #js_AckNone.
   --         *
   --         * For asynchronous subscriptions, the default behavior
   --         * is for the library to acknowledge the message once
   --         * the user callback returns.
   --         *
   --         * This option allows you to take control of when the
   --         * message should be acknowledged.
   --

   --/< If true, the user will have to acknowledge the messages.
   --*
   --         * This allows the user to fully configure the JetStream
   --         * consumer.
   --

   --/< Consumer configuration.
   --*
   --         * This will create a fifo ephemeral consumer for in order delivery of
   --         * messages. There are no redeliveries and no acks.
   --         * Flow control and heartbeats are required and set by default, but
   --         * the heartbeats value can be overridden in the consumer configuration.
   --         *
   --         * The library recreates the consumer when it detects that messages
   --         * were missed, that heartbeats are missed, or after a reconnect.
   --         * The new consumer resumes after the last message received by the
   --         * subscription. If no message was received yet, it is created with
   --         * the deliver policy, start sequence or start time of the consumer
   --         * configuration, which for instance means that with #js_DeliverNew
   --         * messages stored before the consumer is recreated are not received.
   --         *
   --         * If jsConsumerConfig.Name is set, it is the name of the first consumer.
   --         * When recreated, the consumer is named `<Name>_<n>`, where `n` is
   --         * incremented each time. If permissions restrict which consumers can
   --         * be created, they need to allow these names too. The name of the
   --         * current consumer can be found with #natsSubscription_GetConsumerInfo.
   --

   --/< If true, this will be an ordered consumer.
   --*
   -- * Includes the consumer and stream sequence info from a JetStream consumer.
   --

   type jsSequencePair is record
      Consumer : aliased Interfaces.Unsigned_64;  -- nats/nats.h:1113
      Stream   : aliased Interfaces.Unsigned_64;  -- nats/nats.h:1114
   end record
   with Convention => C_Pass_By_Copy;  -- nats/nats.h:1111

   --*
   -- * Has both the consumer and the stream sequence and last activity.
   --

   type jsSequenceInfo is record
      Consumer : aliased Interfaces.Unsigned_64;  -- nats/nats.h:1123
      Stream   : aliased Interfaces.Unsigned_64;  -- nats/nats.h:1124
      Last     : aliased Interfaces.Integer_64;  -- nats/nats.h:1125
   end record
   with Convention => C_Pass_By_Copy;  -- nats/nats.h:1121

   --/< UTC time expressed as number of nanoseconds since epoch.
   --*
   -- * Describes the configuration of priority groups in a pull consumer.
   --

   type jsPriorityGroupState is record
      Group          : Interfaces.C.Strings.chars_ptr;  -- nats/nats.h:1134
      PinnedClientID : Interfaces.C.Strings.chars_ptr;  -- nats/nats.h:1135
      PinnedTS       : aliased Interfaces.Integer_64;  -- nats/nats.h:1136
   end record
   with Convention => C_Pass_By_Copy;  -- nats/nats.h:1132

   --/ milliseconds since the epoch
   --*
   -- * Configuration and current state for this consumer.
   -- *
   -- * \note `Created` is the timestamp when the consumer was created, expressed as the number
   -- * of nanoseconds passed since 00:00:00 UTC Thursday, 1 January 1970.
   --

   type jsConsumerInfo is record
      Stream            : Interfaces.C.Strings.chars_ptr;  -- nats/nats.h:1147
      Name              : Interfaces.C.Strings.chars_ptr;  -- nats/nats.h:1148
      Created           : aliased Interfaces.Integer_64;  -- nats/nats.h:1149
      Config            : access jsConsumerConfig;  -- nats/nats.h:1150
      Delivered         : aliased jsSequenceInfo;  -- nats/nats.h:1151
      AckFloor          : aliased jsSequenceInfo;  -- nats/nats.h:1152
      NumAckPending     : aliased Interfaces.Integer_64;  -- nats/nats.h:1153
      NumRedelivered    : aliased Interfaces.Integer_64;  -- nats/nats.h:1154
      NumWaiting        : aliased Interfaces.Integer_64;  -- nats/nats.h:1155
      NumPending        : aliased Interfaces.Unsigned_64;  -- nats/nats.h:1156
      Cluster           : access jsClusterInfo;  -- nats/nats.h:1157
      PushBound         : aliased Extensions.bool;  -- nats/nats.h:1158
      Paused            : aliased Extensions.bool;  -- nats/nats.h:1159
      PauseRemaining    : aliased Interfaces.Integer_64;  -- nats/nats.h:1160
      PriorityGroups    : access jsPriorityGroupState;  -- nats/nats.h:1161
      PriorityGroupsLen : aliased int;  -- nats/nats.h:1162
   end record
   with Convention => C_Pass_By_Copy;  -- nats/nats.h:1145

   --/< UTC time expressed as number of nanoseconds since epoch.
   --/< Remaining time in nanoseconds.
   --/< Priority groups for the (pull) consumer.
   --/< Number of priority groups.
   --*
   -- * List of consumers information objects returned by #js_Consumers
   -- *
   -- * \note Once done, the list should be destroyed calling #jsConsumerInfoList_Destroy
   -- *
   -- * @see jsConsumerInfoList_Destroy
   --

   type jsConsumerInfoList is record
      List  : System.Address;  -- nats/nats.h:1174
      Count : aliased int;  -- nats/nats.h:1175
   end record
   with Convention => C_Pass_By_Copy;  -- nats/nats.h:1172

   --*
   -- * List of consumer names returned by #js_ConsumerNames
   -- *
   -- * \note Once done, the list should be destroyed calling #jsConsumerNamesList_Destroy
   -- *
   -- * @see jsConsumerNamesList_Destroy
   --

   type jsConsumerNamesList is record
      List  : System.Address;  -- nats/nats.h:1188
      Count : aliased int;  -- nats/nats.h:1189
   end record
   with Convention => C_Pass_By_Copy;  -- nats/nats.h:1186

   --*
   -- * Request to pause the consumer, used to call js_PauseConsumer.
   -- *
   -- * @see js_PauseConsumer
   --

   type jsConsumerPauseResponse is record
      Paused         : aliased Extensions.bool;  -- nats/nats.h:1200
      PauseUntil     : aliased Interfaces.Integer_64;  -- nats/nats.h:1201
      PauseRemaining : aliased Interfaces.Integer_64;  -- nats/nats.h:1202
   end record
   with Convention => C_Pass_By_Copy;  -- nats/nats.h:1198

   --/< UTC time expressed as number of nanoseconds since epoch.
   --/< Remaining time in nanoseconds.
   --*
   -- * Response returned by js_ResetConsumer.
   -- *
   -- * \note: Consumer will be destroyed by jsConsumerResetResponse_Destroy. It should not be freed by the user.
   -- *
   -- * @see js_ResetConsumer
   --

   --/< Consumer info after the reset.
   type jsConsumerResetResponse is record
      Consumer : access jsConsumerInfo;  -- nats/nats.h:1214
      ResetSeq : aliased Interfaces.Unsigned_64;  -- nats/nats.h:1215
   end record
   with Convention => C_Pass_By_Copy;  -- nats/nats.h:1212

   --/< Stream sequence the consumer was reset to.
   --*
   -- * Reports on API calls to JetStream for this account.
   --

   type jsAPIStats is record
      Total  : aliased Interfaces.Unsigned_64;  -- nats/nats.h:1224
      Errors : aliased Interfaces.Unsigned_64;  -- nats/nats.h:1225
   end record
   with Convention => C_Pass_By_Copy;  -- nats/nats.h:1222

   --*
   -- * Includes the JetStream limits of the current account.
   --

   type jsAccountLimits is record
      MaxMemory            :
        aliased Interfaces.Integer_64;  -- nats/nats.h:1234
      MaxStore             :
        aliased Interfaces.Integer_64;  -- nats/nats.h:1235
      MaxStreams           :
        aliased Interfaces.Integer_64;  -- nats/nats.h:1236
      MaxConsumers         :
        aliased Interfaces.Integer_64;  -- nats/nats.h:1237
      MaxAckPending        :
        aliased Interfaces.Integer_64;  -- nats/nats.h:1238
      MemoryMaxStreamBytes :
        aliased Interfaces.Integer_64;  -- nats/nats.h:1239
      StoreMaxStreamBytes  :
        aliased Interfaces.Integer_64;  -- nats/nats.h:1240
      MaxBytesRequired     : aliased Extensions.bool;  -- nats/nats.h:1241
   end record
   with Convention => C_Pass_By_Copy;  -- nats/nats.h:1232

   type jsTier is record
      Name      : Interfaces.C.Strings.chars_ptr;  -- nats/nats.h:1247
      Memory    : aliased Interfaces.Unsigned_64;  -- nats/nats.h:1248
      Store     : aliased Interfaces.Unsigned_64;  -- nats/nats.h:1249
      Streams   : aliased Interfaces.Integer_64;  -- nats/nats.h:1250
      Consumers : aliased Interfaces.Integer_64;  -- nats/nats.h:1251
      Limits    : aliased jsAccountLimits;  -- nats/nats.h:1252
   end record
   with Convention => C_Pass_By_Copy;  -- nats/nats.h:1245

   --*
   -- * Information about the JetStream usage from the current account.
   --

   type jsAccountInfo is record
      Memory    : aliased Interfaces.Unsigned_64;  -- nats/nats.h:1261
      Store     : aliased Interfaces.Unsigned_64;  -- nats/nats.h:1262
      Streams   : aliased Interfaces.Integer_64;  -- nats/nats.h:1263
      Consumers : aliased Interfaces.Integer_64;  -- nats/nats.h:1264
      Domain    : Interfaces.C.Strings.chars_ptr;  -- nats/nats.h:1265
      API       : aliased jsAPIStats;  -- nats/nats.h:1266
      Limits    : aliased jsAccountLimits;  -- nats/nats.h:1267
      Tiers     : System.Address;  -- nats/nats.h:1268
      TiersLen  : aliased int;  -- nats/nats.h:1269
   end record
   with Convention => C_Pass_By_Copy;  -- nats/nats.h:1259

   --*
   -- * This represents the JetStream metadata associated with received messages.
   -- *
   -- * @see natsMsg_GetMetaData
   -- * @see jsMsgMetaData_Destroy
   -- *
   --

   type jsMsgMetaData is record
      Sequence     : aliased jsSequencePair;  -- nats/nats.h:1282
      NumDelivered : aliased Interfaces.Unsigned_64;  -- nats/nats.h:1283
      NumPending   : aliased Interfaces.Unsigned_64;  -- nats/nats.h:1284
      Timestamp    : aliased Interfaces.Integer_64;  -- nats/nats.h:1285
      Stream       : Interfaces.C.Strings.chars_ptr;  -- nats/nats.h:1286
      Consumer     : Interfaces.C.Strings.chars_ptr;  -- nats/nats.h:1287
      Domain       : Interfaces.C.Strings.chars_ptr;  -- nats/nats.h:1288
   end record
   with Convention => C_Pass_By_Copy;  -- nats/nats.h:1280

   --*
   -- * Ack received after successfully publishing a message.
   --

   type jsPubAck is record
      Stream    : Interfaces.C.Strings.chars_ptr;  -- nats/nats.h:1297
      Sequence  : aliased Interfaces.Unsigned_64;  -- nats/nats.h:1298
      Domain    : Interfaces.C.Strings.chars_ptr;  -- nats/nats.h:1299
      Duplicate : aliased Extensions.bool;  -- nats/nats.h:1300
      Batch     : Interfaces.C.Strings.chars_ptr;  -- nats/nats.h:1301
      Count     : aliased Interfaces.Unsigned_64;  -- nats/nats.h:1302
      Value     : Interfaces.C.Strings.chars_ptr;  -- nats/nats.h:1303
   end record
   with Convention => C_Pass_By_Copy;  -- nats/nats.h:1295

   --*
   -- * Publish acknowledgment failure that will be passed to the optional
   -- * #jsPubAckErrHandler callback.
   --

   type jsPubAckErr is record
      Msg     : access natsMsg;  -- nats/nats.h:1313
      Err     :
        aliased NATS.Low_Level.nats_status_h.natsStatus;  -- nats/nats.h:1314
      ErrCode :
        aliased NATS.Low_Level.nats_status_h.jsErrCode;  -- nats/nats.h:1315
      ErrText : Interfaces.C.Strings.chars_ptr;  -- nats/nats.h:1316
   end record
   with Convention => C_Pass_By_Copy;  -- nats/nats.h:1311

   -- Forward declarations
   type jsPubAckErrHandler is
     access procedure
       (arg1 : access jsCtx; arg2 : access jsPubAckErr; arg3 : System.Address)
   with Convention => C;  -- nats/nats.h:1322

   type jsPubAckHandler is
     access procedure
       (arg1 : access jsCtx;
        arg2 : access natsMsg;
        arg3 : access jsPubAck;
        arg4 : access jsPubAckErr;
        arg5 : System.Address)
   with Convention => C;  -- nats/nats.h:1323

   --*
   -- * Options for the js_DirectGetMsg() call, which retrieves a message
   -- * from any server (not only the leader) as long as the stream has
   -- * been created with a AllowDirect option.
   -- *
   -- * Note that some options are mutually exclusive but are not checked
   -- * byt the library. The server will reject invalid requests and
   -- * the library will return the error returned from the server.
   --

   --/< Get the message at this sequence
   type jsDirectGetMsgOptions is record
      Sequence      : aliased Interfaces.Unsigned_64;  -- nats/nats.h:1337
      NextBySubject : Interfaces.C.Strings.chars_ptr;  -- nats/nats.h:1338
      LastBySubject : Interfaces.C.Strings.chars_ptr;  -- nats/nats.h:1339
   end record
   with Convention => C_Pass_By_Copy;  -- nats/nats.h:1335

   --/< Get the next message (based on sequence) for that subject
   --/< Get the last message on that subject
   --*
   -- * Options for the natsSubscription_FetchRequest() call, which is
   -- * similar to natsSubscription_Fetch() but gives more control in
   -- * the configuration of the fetch.
   --

   --/< Expiration of the request, expressed in nanoseconds
   type jsFetchRequest is record
      Expires       : aliased Interfaces.Integer_64;  -- nats/nats.h:1350
      Batch         : aliased int;  -- nats/nats.h:1351
      MaxBytes      : aliased Interfaces.Integer_64;  -- nats/nats.h:1352
      NoWait        : aliased Extensions.bool;  -- nats/nats.h:1353
      Heartbeat     : aliased Interfaces.Integer_64;  -- nats/nats.h:1354
      MinPending    : aliased Interfaces.Integer_64;  -- nats/nats.h:1357
      MinAckPending : aliased Interfaces.Integer_64;  -- nats/nats.h:1358
      ID            : Interfaces.C.Strings.chars_ptr;  -- nats/nats.h:1359
      Group         : Interfaces.C.Strings.chars_ptr;  -- nats/nats.h:1361
      Priority      : aliased Interfaces.Unsigned_8;  -- nats/nats.h:1363
   end record
   with Convention => C_Pass_By_Copy;  -- nats/nats.h:1348

   --/< Maximum number of messages to be received (see MaxBytes)
   --/< Maximum bytes for the request (request complete based on whichever Batch or MaxBytes comes first)
   --/< Will not wait if the request cannot be completed
   --/< Have server sends heartbeats to help detect communication failures
   -- The use of these  fields require nats-server v2.11.0 or later
   --/< the "pinned" ID of this subscription, if any; to use with the
   --/ "pinned_client" priority policy
   -- The use of this field require nats-server v2.12.0 or later
   --/< Sets the priority used when sending fetch requests for consumer with
   --/ "prioritized". Lower values indicate higher priority (0 is the highest priority)
   --/ and are served first. Maximum priority value is 9.
   --* \brief Callback used to indicate that the work of js_PullSubscribeAsync is
   -- * done.
   -- *
   -- * @param nc - Connection to the NATS server
   -- * @param sub - Subscription being used
   -- * @param s - Completion status code
   -- * - `NATS_OK` - should never happen here!
   -- * - `NATS_TIMEOUT` indicates that the fetch has reached its lifetime expiration
   -- *   time, or had NoWait set and there are no more messages.
   -- * - `NATS_NOT_FOUND` is returned when the server has no messages to deliver at
   -- *   the beginning of a specific request. It may be returned for NoWait
   -- *   subscriptions, effectively the same meaning as NATS_TIMEOUT - early
   -- *   termination for NoWait.
   -- * - `NATS_MAX_DELIVERED_MSGS` indicates that lifetime `Batch` message limit has
   -- *   been reached.
   -- * - `NATS_LIMIT_REACHED` is returned when the lifetime byte limit is reached.
   -- * - Other status values represent error conditions.
   -- * @param closure completeClosure that was passed to js_PullSubscribeAsync
   -- *
   -- * @see js_PullSubscribeAsync
   --

   type jsFetchCompleteHandler is
     access procedure
       (arg1 : access natsConnection;
        arg2 : access natsSubscription;
        arg3 : NATS.Low_Level.nats_status_h.natsStatus;
        arg4 : System.Address)
   with Convention => C;  -- nats/nats.h:1390

   --* \brief Callback used to customize flow control for js_PullSubscribeAsync.
   -- *
   -- * The library will invoke this callback when it may be time to request more
   -- * messages from the server.
   -- *
   -- * @return true to fetch more, false to skip. If true, \p messages and \p
   -- * maxBytes should be set to the number of messages and max bytes to fetch.
   -- *
   -- * @see js_PullSubscribeAsync
   --

   type jsFetchNextHandler is
     access function
       (arg1 : access int;
        arg2 : access Interfaces.Integer_64;
        arg3 : access natsSubscription;
        arg4 : System.Address) return Extensions.bool
   with Convention => C;  -- nats/nats.h:1402

   --*
   -- * Async pull subscriber options.
   -- *
   -- * Part of #jsOptions.
   --

   --/< Auto-unsubsribe after this many milliseconds.
   type jsOptionsPullSubscribeAsync is record
      Timeout                :
        aliased Interfaces.Integer_64;  -- nats/nats.h:1411
      MaxMessages            : aliased int;  -- nats/nats.h:1412
      MaxBytes               :
        aliased Interfaces.Integer_64;  -- nats/nats.h:1413
      NoWait                 : aliased Extensions.bool;  -- nats/nats.h:1422
      CompleteHandler        : jsFetchCompleteHandler;  -- nats/nats.h:1427
      CompleteHandlerClosure : System.Address;  -- nats/nats.h:1428
      Heartbeat              :
        aliased Interfaces.Integer_64;  -- nats/nats.h:1432
      Group                  :
        Interfaces.C.Strings.chars_ptr;  -- nats/nats.h:1438
      MinPending             :
        aliased Interfaces.Integer_64;  -- nats/nats.h:1445
      MinAckPending          :
        aliased Interfaces.Integer_64;  -- nats/nats.h:1452
      FetchSize              : aliased int;  -- nats/nats.h:1457
      KeepAhead              : aliased int;  -- nats/nats.h:1465
      NextHandler            : jsFetchNextHandler;  -- nats/nats.h:1472
      NextHandlerClosure     : System.Address;  -- nats/nats.h:1473
   end record
   with Convention => C_Pass_By_Copy;  -- nats/nats.h:1409

   --/< Auto-unsubscribed after receiving this many messages.
   --/< Auto-unsubscribe after receiving this many bytes.
   --/ \brief If NoWait is set, the subscription will receive the
   --/ messages already stored on the server subject to the limits,
   --/ but will not wait for more messages.
   --/
   --/ \note that if Timeout is set we would still wait for first
   --/ message to become available, even if there are currently any
   --/ on the server
   --/ \brief Fetch complete handler that receives the exit status
   --/ code, the subscription's Complete handler is also invoked,
   --/ but does not have the status code.
   --/ \brief Have server sends heartbeats at this interval (in
   --/ milliseconds) to help detect communication failures.
   --/ @brief The name of consumer priority group.
   --/
   --/ @note The use of this option require nats-server v2.11.0 or later,
   --/ and a consumer with priority groups enabled and configured.
   --/ @brief When specified, this subscription will only receive messages
   --/ when the consumer has at least this many pending messages.
   --/
   --/ @note The use of this option require nats-server v2.11.0 or later,
   --/ and a consumer with priority groups enabled and configured.
   --/ @brief When specified, this Pull request will only receive messages
   --/ when the consumer has at least this many ack pending messages.
   --/
   --/ @note The use of this option require nats-server v2.11.0 or later,
   --/ and a consumer with priority groups enabled and configured.
   --/ @brief When using the automatic Fetch flow control (default
   --/ NextHandler), this is the number of messages to ask for in a
   --/ single request.
   --/ @brief When using the automatic Fetch flow control (default
   --/ NextHandler), initiate the next fetch request (this many
   --/ messages) prior to the fulfillment of the current request.
   --/
   --/ @note KeepAhead can not be used in conjunction with MaxBytes
   --/ or NoWait.
   --/ @brief If set, switches to manual fetch flow control.
   --/
   --/ If provided, this function gets called before each message
   --/ is deliverered to msgCB, and overrides the default algorithm
   --/ for sending Next fetch requests.
   --*
   -- * Async pull options.
   -- *
   -- * Part of #jsOptions.
   --

   --/< Maximum outstanding asynchronous publishes that can be inflight at one time.
   type jsOptionsPublishAsync is record
      MaxPending        : aliased Interfaces.Integer_64;  -- nats/nats.h:1484
      AckHandler        : jsPubAckHandler;  -- nats/nats.h:1491
      AckHandlerClosure : System.Address;  -- nats/nats.h:1492
      ErrHandler        : jsPubAckErrHandler;  -- nats/nats.h:1498
      ErrHandlerClosure : System.Address;  -- nats/nats.h:1499
      StallWait         : aliased Interfaces.Integer_64;  -- nats/nats.h:1501
      MuxReplies        : aliased Extensions.bool;  -- nats/nats.h:1503
   end record
   with Convention => C_Pass_By_Copy;  -- nats/nats.h:1482

   -- If jsPubAckHandler is specified, the callback will be invoked
   -- for every asynchronous published message, either as a positive
   -- result, or with the error encountered when publishing that
   -- message. If this callback is specified, ErrHandler (see below)
   -- will be ignored.
   --/< Callback invoked for each asynchronous published message.
   --/< Closure (or user data) passed to #jsPubAckHandler callback.
   -- This callback is invoked for messages published asynchronously
   -- when an error is returned by the server or if the library has
   -- timed-out waiting for an acknowledgment back from the server
   -- (if publish uses the jsPubOptions.MaxWait).
   --/< Callback invoked when error encountered publishing a given message.
   --/< Closure (or user data) passed to #jsPubAckErrHandler callback.
   --/< Amount of time (in milliseconds) to wait in a PublishAsync call when there is MaxPending inflight messages, default is 200 ms.
   --/< If `true` the replies to asynchronous publishes will be received
   --/  by the connection's responses multiplexer (avoids creating an internal
   --/  subscription per context). Works only if the connection has not been
   --/  created with #natsOptions_UseOldRequestStyle.
   --*
   -- * Advanced stream purge options
   -- *
   -- * * `Subject` will filter the purge request to only messages that match the subject, which can have wildcards.<br>
   -- * * `Sequence` will purge up to but not including this sequence and can be combined with subject filtering.<br>
   -- * * `Keep` will specify how many messages to keep and can be combined with subject filtering.<br>
   -- *
   -- * \note `Sequence` and `Keep` are mutually exclusive, so both can not be set at the same time.
   --

   --/< This is the subject to match against messages for the purge command.
   type jsOptionsStreamPurge is record
      Subject  : Interfaces.C.Strings.chars_ptr;  -- nats/nats.h:1521
      Sequence : aliased Interfaces.Unsigned_64;  -- nats/nats.h:1522
      Keep     : aliased Interfaces.Unsigned_64;  -- nats/nats.h:1523
   end record
   with Convention => C_Pass_By_Copy;  -- nats/nats.h:1519

   --/< Purge up to but not including sequence.
   --/< Number of messages to keep.
   --*
   -- * Advance stream information retrieval options
   --

   --/< Get the list of deleted message sequences.
   type jsOptionsStreamInfo is record
      DeletedDetails : aliased Extensions.bool;  -- nats/nats.h:1532
      SubjectsFilter : Interfaces.C.Strings.chars_ptr;  -- nats/nats.h:1533
   end record
   with Convention => C_Pass_By_Copy;  -- nats/nats.h:1530

   --/< Get the list of subjects in this stream.
   --*
   -- * Advanced stream options
   -- *
   -- * * `Purge` for advanced purge options.
   -- * * `Info` for advanced information retrieval options.
   --

   --/< Optional stream purge options.
   type jsOptionsStream is record
      Purge : aliased jsOptionsStreamPurge;  -- nats/nats.h:1545
      Info  : aliased jsOptionsStreamInfo;  -- nats/nats.h:1546
   end record
   with Convention => C_Pass_By_Copy;  -- nats/nats.h:1543

   --/< Optional stream information retrieval options.
   --*
   -- * JetStream context options.
   -- *
   -- * Initialize the object with #jsOptions_Init.
   --

   --/< JetStream prefix, default is "$JS.API"
   type jsOptions is record
      Prefix             : Interfaces.C.Strings.chars_ptr;  -- nats/nats.h:1557
      Domain             : Interfaces.C.Strings.chars_ptr;  -- nats/nats.h:1558
      Wait               : aliased Interfaces.Integer_64;  -- nats/nats.h:1559
      PublishAsync       : aliased jsOptionsPublishAsync;  -- nats/nats.h:1560
      PullSubscribeAsync :
        aliased jsOptionsPullSubscribeAsync;  -- nats/nats.h:1561
      Stream             : aliased jsOptionsStream;  -- nats/nats.h:1562
   end record
   with Convention => C_Pass_By_Copy;  -- nats/nats.h:1555

   --/< Domain changes the domain part of JetSteam API prefix.
   --/< Amount of time (in milliseconds) to wait for various JetStream API requests, default is 5000 ms (5 seconds).
   --/< extra options for #js_PublishAsync
   --/< extra options for #js_PullSubscribeAsync
   --/< Optional stream options.
   --*
   -- * The KeyValue store object.
   --

   type uu_kvStore is null record;   -- incomplete struct

   subtype kvStore is uu_kvStore;  -- nats/nats.h:1569

   --*
   -- * The KeyValue entry object.
   --

   type uu_kvEntry is null record;   -- incomplete struct

   subtype kvEntry is uu_kvEntry;  -- nats/nats.h:1574

   --*
   -- * The KeyValue status object.
   --

   type uu_kvStatus is null record;   -- incomplete struct

   subtype kvStatus is uu_kvStatus;  -- nats/nats.h:1579

   --*
   -- * The KeyValue watcher object.
   --

   type uu_kvWatcher is null record;   -- incomplete struct

   subtype kvWatcher is uu_kvWatcher;  -- nats/nats.h:1584

   --*
   -- * Determines the type of operation of a #kvEntry
   --

   type kvOperation is (kvOp_Unknown, kvOp_Put, kvOp_Delete, kvOp_Purge)
   with Convention => C;  -- nats/nats.h:1596

   --*
   -- * KeyValue configuration object.
   -- *
   -- * Initialize the object with #kvConfig_Init.
   --

   type kvConfig is record
      Bucket         : Interfaces.C.Strings.chars_ptr;  -- nats/nats.h:1605
      Description    : Interfaces.C.Strings.chars_ptr;  -- nats/nats.h:1606
      MaxValueSize   : aliased Interfaces.Integer_32;  -- nats/nats.h:1607
      History        : aliased Interfaces.Unsigned_8;  -- nats/nats.h:1608
      TTL            : aliased Interfaces.Integer_64;  -- nats/nats.h:1609
      MaxBytes       : aliased Interfaces.Integer_64;  -- nats/nats.h:1610
      StorageType    : aliased jsStorageType;  -- nats/nats.h:1611
      Replicas       : aliased int;  -- nats/nats.h:1612
      RePublish      : access jsRePublish;  -- nats/nats.h:1613
      Mirror         : access jsStreamSource;  -- nats/nats.h:1614
      Sources        : System.Address;  -- nats/nats.h:1615
      SourcesLen     : aliased int;  -- nats/nats.h:1616
      LimitMarkerTTL : aliased Interfaces.Integer_64;  -- nats/nats.h:1622
   end record
   with Convention => C_Pass_By_Copy;  -- nats/nats.h:1603

   -- When > 0 (nanoseconds), enables per-message TTL on the bucket's
   -- backing stream and auto-expires the
   -- delete/purge tombstone markers after this duration. Required for
   -- kvStore_CreateWithTTL() to take effect. Requires nats-server v2.11+.
   -- Forward declaration
   type kvWatchCb is
     access procedure
       (arg1 : access kvWatcher;
        arg2 : access kvEntry;
        arg3 : NATS.Low_Level.nats_status_h.natsStatus;
        arg4 : System.Address)
   with Convention => C;  -- nats/nats.h:1628

   --*
   -- * KeyValue watcher options object.
   -- *
   -- * Initialize the object with #kvWatchOptions_Init
   --

   --* \brief Do not receive delete markers.
   --         *
   --         * If this is set to `true`, the watcher will not receive delete markers.
   --

   type kvWatchOptions is record
      IgnoreDeletes      : aliased Extensions.bool;  -- nats/nats.h:1642
      IncludeHistory     : aliased Extensions.bool;  -- nats/nats.h:1650
      MetaOnly           : aliased Extensions.bool;  -- nats/nats.h:1656
      Timeout            : aliased Interfaces.Integer_64;  -- nats/nats.h:1662
      UpdatesOnly        : aliased Extensions.bool;  -- nats/nats.h:1673
      Heartbeat          : aliased Interfaces.Integer_64;  -- nats/nats.h:1681
      ResumeFromRevision : aliased Interfaces.Unsigned_64;  -- nats/nats.h:1693
      Callback           : kvWatchCb;  -- nats/nats.h:1701
      Closure            : System.Address;  -- nats/nats.h:1708
   end record
   with Convention => C_Pass_By_Copy;  -- nats/nats.h:1636

   --* \brief Receive all history per subject, not just the last one.
   --         *
   --         * If not set, only the latest value per key is delivered as the initial snapshot.
   --         *
   --         * \warning This option is ignored if #ResumeFromRevision is set.
   --

   --* \brief Only receive the meta data of the entry.
   --         *
   --         * The entry will not contain the actual content of entry.
   --

   --* \brief How long to wait for some operations to complete.
   --         *
   --         * Expressed in milliseconds.
   --

   --* \brief Only receive updates, no initial snapshot.
   --         *
   --         * If set to `true`, the initial snapshot will not be received. Only new
   --         * updates after the watcher is created will be received.
   --         *
   --         * \note If this is set, #IncludeHistory option is ignored.
   --         *
   --         * \warning This option is ignored if #ResumeFromRevision is set.
   --

   --* \brief Heartbeat used by the internal ordered consumer.
   --         *
   --         * Expressed in nanoseconds, similar to #jsConsumerConfig.Heartbeat.
   --         *
   --         * \note If not specified, a default value of 5 seconds is used.
   --

   --* \brief Resume from this specific revision.
   --         *
   --         * If this is set to a positive value, the watcher will resume from this
   --         * specific revision.
   --         *
   --         * \note This is intended for watchers that have restarted watching and
   --         * have maintained some state of where they were in the watch.
   --         *
   --         * \warning #IncludeHistory and #UpdatesOnly options will be ignored.
   --

   --* \brief This callback is invoked when an entry is available.
   --         *
   --         * If this is set, the watcher becomes asynchronous, that is, the user
   --         * cannot call #kvWatcher_Next, instead the callback will automatically
   --         * be invoked when an entry is available.
   --

   --* \brief An optional pointer to user provided data to be passed to the #Callback.
   --         *
   --         * If this is non `NULL`, it will be passed to the `Callback` on each
   --         * callback invocation.
   --

   --*
   -- * KeyValue purge options object.
   -- *
   -- * Initialize the object with #kvPurgeOptions_Init
   --

   -- How long to wait (in milliseconds) for some operations to complete.
   type kvPurgeOptions is record
      Timeout                :
        aliased Interfaces.Integer_64;  -- nats/nats.h:1720
      DeleteMarkersOlderThan :
        aliased Interfaces.Integer_64;  -- nats/nats.h:1730
      TTL                    :
        aliased Interfaces.Integer_64;  -- nats/nats.h:1738
   end record
   with Convention => C_Pass_By_Copy;  -- nats/nats.h:1717

   -- When calling kvStore_PurgeDeletes(), all keys that have a delete or
   -- purge marker as the last entry are gathered and then those keys
   -- are purged of their content, including the marker.
   -- Starting with NATS C client v3.3.0, if this option is not specified,
   -- only the markers older than 30 minutes will be deleted. Use this
   -- option to set the limit or a negative value to force removal of
   -- markers regardless of their age.
   -- The value is expressed as a time in nanoseconds.
   -- When > 0, the purge marker
   -- written by kvStore_Purge() is published with this per-message TTL (in
   -- milliseconds), so the server auto-expires the purge tombstone after the
   -- duration. Requires the bucket created with kvConfig.LimitMarkerTTL > 0 and
   -- nats-server v2.11+. Ignored by kvStore_Delete() (delete markers use the
   -- bucket-level LimitMarkerTTL).
   --* \brief A list of KeyValue store entries.
   -- *
   -- * Used by some APIs which return a list of #kvEntry objects.
   -- *
   -- * Those APIs will not create the object, but instead initialize
   -- * the object.
   -- *
   -- * Typically, the user will define the object on the stack and
   -- * pass a pointer to this object to APIs that require a pointer
   -- * to a #kvEntryList object.
   -- *
   -- * Similarly, calling #kvEntryList_Destroy will call #kvEntry_Destroy
   -- * on entries in the list, free the array containing pointers
   -- * to the entries, but not free the #kvEntryList object itself.
   -- *
   -- * @see kvEntryList_Destroy
   --

   type kvEntryList is record
      Entries : System.Address;  -- nats/nats.h:1761
      Count   : aliased int;  -- nats/nats.h:1762
   end record
   with Convention => C_Pass_By_Copy;  -- nats/nats.h:1759

   --* \brief A list of KeyValue store keys.
   -- *
   -- * Used by some APIs which return a list of key names.
   -- *
   -- * Those APIs will not create the object, but instead initialize
   -- * the object.
   -- *
   -- * Typically, the user will define the object on the stack and
   -- * pass a pointer to this object to APIs that require a pointer
   -- * to a #kvKeysList object.
   -- *
   -- * Similarly, calling #kvKeysList_Destroy will free key strings
   -- * in the list, free the array containing pointers to the keys,
   -- * but not free the #kvKeysList object itself.
   -- *
   -- * @see kvKeysList_Cleanup
   --

   type kvKeysList is record
      Keys  : System.Address;  -- nats/nats.h:1785
      Count : aliased int;  -- nats/nats.h:1786
   end record
   with Convention => C_Pass_By_Copy;  -- nats/nats.h:1783

   --*
   -- * The Object Store object.
   --

   type uu_objStore is null record;   -- incomplete struct

   subtype objStore is uu_objStore;  -- nats/nats.h:1793

   --*
   -- * The Object Store object returned when initiating a "put" operation.
   -- * This is needed when using the generic #objStore_Put function because the
   -- * user needs to add data to the object as the data becomes available.
   -- *
   -- * @see objStore_Put
   -- *
   -- * Most users don't need that and will use the following convenience functions:
   -- * - #objStore_PutString
   -- * - #objStore_PutBytes
   -- * - #objStore_PutFile
   --

   type uu_objStorePut is null record;   -- incomplete struct

   subtype objStorePut is uu_objStorePut;  -- nats/nats.h:1807

   --*
   -- * The Object Store object returned by #objStore_Get operation.
   -- *
   -- * @see objStore_Get
   --

   type uu_objStoreGet is null record;   -- incomplete struct

   subtype objStoreGet is uu_objStoreGet;  -- nats/nats.h:1814

   --*
   -- * The Object Store watcher object.
   --

   type uu_objStoreWatcher is null record;   -- incomplete struct

   subtype objStoreWatcher is uu_objStoreWatcher;  -- nats/nats.h:1819

   --*
   -- * Object store configuration object.
   -- *
   -- * In order to create an object store, a configuration needs to be set.
   -- * The typical usage would be to initialize all required objects on the stack
   -- * and configure them, then pass the pointer to the configuration to
   -- * #js_CreateObjectStore.
   -- *
   -- * \note The strings are applications owned and will not be freed by the library.
   -- *
   -- * @see objStoreConfig_Init
   -- *
   -- * \code{.unparsed}
   -- * objStore         *obs = NULL;
   -- * objStoreConfig   cfg;
   -- *
   -- * objStoreConfig_Init(&cfg);
   -- * cfg.Bucket = "TEST";
   -- * cfg.Description = "Testing ObjectStore";
   -- * cfg.Storage = js_MemoryStorage;
   -- * cfg.TTL = 10000; // 10 seconds
   -- * cfg.MaxBytes = 1024*1024*1024;
   -- * cfg.Metadata.List = (const char*[4]){"field1", "value1", "field2", "value2"};
   -- * cfg.Metadata.Count = 2;
   -- * s = js_CreateObjectStore(&obs, js, &cfg);
   -- * \endcode
   --

   --*
   --     * @brief Bucket is the name of the object store.
   --     *
   --     * Bucket name has to be unique and can only contain alphanumeric characters,
   --     * dashes, and underscores.
   --

   type objStoreConfig is record
      Bucket      : Interfaces.C.Strings.chars_ptr;  -- nats/nats.h:1856
      Description : Interfaces.C.Strings.chars_ptr;  -- nats/nats.h:1861
      TTL         : aliased Interfaces.Integer_64;  -- nats/nats.h:1869
      MaxBytes    : aliased Interfaces.Integer_64;  -- nats/nats.h:1876
      Storage     : aliased jsStorageType;  -- nats/nats.h:1883
      Replicas    : aliased int;  -- nats/nats.h:1890
      Placement   : access jsPlacement;  -- nats/nats.h:1898
      Compression : aliased Extensions.bool;  -- nats/nats.h:1905
      Metadata    : aliased natsMetadata;  -- nats/nats.h:1912
   end record
   with Convention => C_Pass_By_Copy;  -- nats/nats.h:1848

   --*
   --     * @brief Description is an optional description for the object store.
   --

   --*
   --     * @brief TTL is the maximum age (expressed in milliseconds) of objects in the store.
   --     *
   --     * If an object is not updated within this time, it will be removed from the store.
   --     * By default, objects do not expire.
   --

   --*
   --     * @brief MaxBytes is the maximum size of the object store.
   --     *
   --     * If not specified, the default is -1 (unlimited).
   --

   --*
   --     * @brief Storage is the type of storage to use for the object store.
   --     *
   --     * If not specified, the default is FileStorage.
   --

   --*
   --     * @brief Replicas is the number of replicas to keep for the object store in clustered jetstream.
   --     *
   --     * Defaults to 1, maximum is 5.
   --

   --*
   --     * @brief Placement is used to declare where the object store should be placed.
   --     *
   --     * Placement is used to declare where the object store should be placed via
   --     * tags and/or an explicit cluster name.
   --

   --*
   --     * @brief Compression enables the underlying stream compression.
   --     *
   --     * \note Compression is supported for nats-server 2.10.0+
   --

   --*
   --     * @brief Bucket-specific metadata.
   --     *
   --     * \note Metadata requires nats-server v2.10.0+
   --

   --*
   -- * List of object store names returned by #js_ObjectStoreNames
   -- *
   -- * \note Once done, the list should be destroyed calling #objStoreNamesList_Destroy
   -- *
   -- * @see objStoreNamesList_Destroy
   --

   type objStoreNamesList is record
      List  : System.Address;  -- nats/nats.h:1925
      Count : aliased int;  -- nats/nats.h:1926
   end record
   with Convention => C_Pass_By_Copy;  -- nats/nats.h:1923

   --*
   -- * The Object Store status object.
   -- *
   -- * This is run-time status about a bucket.
   -- *
   -- * \note User needs to call #objStoreStatus_Destroy when object is
   -- * no longer needed to free memory, except if the user got the status
   -- * from the list #objStoreStatusesList, in which case the statuses will
   -- * be destroyed when calling #objStoreStatusesList_Destroy.
   -- *
   -- * @see objStoreStatus_Destroy
   -- * @see objStoreStatusesList_Destroy
   --

   --*
   --     * @brief Bucket is the name of the object store.
   --

   type objStoreStatus is record
      Bucket       : Interfaces.C.Strings.chars_ptr;  -- nats/nats.h:1948
      Description  : Interfaces.C.Strings.chars_ptr;  -- nats/nats.h:1953
      TTL          : aliased Interfaces.Integer_64;  -- nats/nats.h:1958
      Storage      : aliased jsStorageType;  -- nats/nats.h:1963
      Replicas     : aliased int;  -- nats/nats.h:1968
      Sealed       : aliased Extensions.bool;  -- nats/nats.h:1973
      Size         : aliased Interfaces.Unsigned_64;  -- nats/nats.h:1978
      BackingStore : Interfaces.C.Strings.chars_ptr;  -- nats/nats.h:1985
      Metadata     : aliased natsMetadata;  -- nats/nats.h:1990
      StreamInfo   : access jsStreamInfo;  -- nats/nats.h:1995
      IsCompressed : aliased Extensions.bool;  -- nats/nats.h:2000
   end record
   with Convention => C_Pass_By_Copy;  -- nats/nats.h:1943

   --*
   --     * @brief Description is the description supplied when creating the bucket.
   --

   --*
   --     * @brief TTL indicates how long (in milliseconds) objects are kept in the bucket.
   --

   --*
   --     * @brief Storage indicates the underlying JetStream storage technology used tostore data.
   --

   --*
   --     * @brief Replicas indicates how many storage replicas are kept for the data in the bucket.
   --

   --*
   --     * @brief Sealed indicates the stream is sealed and cannot be modified in any way.
   --

   --*
   --     * @brief Size is the combined size of all data in the bucket including metadata, in bytes.
   --

   --*
   --     * @brief BackingStore indicates what technology is used for storage of the bucket.
   --     *
   --     * Currently only JetStream is supported.
   --

   --*
   --     * @brief Metadata is the user supplied metadata for the bucket.
   --

   --*
   --     * @brief StreamInfo is the stream info retrieved to create the status.
   --

   --*
   --     * @brief IsCompressed indicates if the data is compressed on disk.
   --

   --*
   -- * List of object store statuses returned by #js_ObjectStoreStatuses.
   -- *
   -- * \note Once done, the list should be destroyed calling #objStoreStatusesList_Destroy
   -- *
   -- * @see objStoreStatusesList_Destroy
   --

   type objStoreStatusesList is record
      List  : System.Address;  -- nats/nats.h:2013
      Count : aliased int;  -- nats/nats.h:2014
   end record
   with Convention => C_Pass_By_Copy;  -- nats/nats.h:2011

   --*
   -- * This structure is used to embed links to other buckets and objects.
   --

   --*
   --     * @brief Bucket is the name of the object store the link is pointing to.
   --

   type objStoreLink is record
      Bucket : Interfaces.C.Strings.chars_ptr;  -- nats/nats.h:2026
      Name   : Interfaces.C.Strings.chars_ptr;  -- nats/nats.h:2033
   end record
   with Convention => C_Pass_By_Copy;  -- nats/nats.h:2021

   --*
   --     * @brief Name can be used to link to a single object.
   --     *
   --     * If empty means this is a link to the whole store, like a directory.
   --

   --*
   -- * This structure is used to set additional options when creating an object.
   --

   --*
   --     * @brief Link contains information about a link to another object or object store.
   --     *
   --     * It should not be set manually, but rather by using the #objStore_AddLink or #objStore_AddBucketLink methods.
   --

   type objStoreMetaOptions is record
      Link      : access objStoreLink;  -- nats/nats.h:2047
      ChunkSize : aliased Interfaces.Unsigned_32;  -- nats/nats.h:2054
   end record
   with Convention => C_Pass_By_Copy;  -- nats/nats.h:2040

   --*
   --     * @brief ChunkSize is the maximum size of each chunk in bytes.
   --     *
   --     * If not specified, the default is 128k.
   --

   --*
   -- * This structure represents high level information about an object.
   --

   --*
   --     * @brief Name is the name of the object.
   --     *
   --     * The name is required when adding an object and has to be unique within
   --     * the object store.
   --

   type objStoreMeta is record
      Name        : Interfaces.C.Strings.chars_ptr;  -- nats/nats.h:2069
      Description : Interfaces.C.Strings.chars_ptr;  -- nats/nats.h:2074
      Headers     : access natsHeader;  -- nats/nats.h:2079
      Metadata    : aliased natsMetadata;  -- nats/nats.h:2084
      Opts        : aliased objStoreMetaOptions;  -- nats/nats.h:2089
   end record
   with Convention => C_Pass_By_Copy;  -- nats/nats.h:2061

   --*
   --     * @brief Description is an optional description for the object.
   --

   --*
   --     * @brief Headers is an optional set of user-defined headers for the object.
   --

   --*
   --     * @brief Metadata is the user supplied metadata for the object.
   --

   --*
   --     * @brief Additional options for the object.
   --

   --*
   -- * This structure contains #objStoreMeta and additional information about an object.
   --

   --*
   --     * @brief objStoreMeta contains high level information about the object.
   --

   type objStoreInfo is record
      Meta    : aliased objStoreMeta;  -- nats/nats.h:2101
      Bucket  : Interfaces.C.Strings.chars_ptr;  -- nats/nats.h:2106
      NUID    : Interfaces.C.Strings.chars_ptr;  -- nats/nats.h:2111
      Size    : aliased Interfaces.Unsigned_64;  -- nats/nats.h:2116
      ModTime : aliased Interfaces.Integer_64;  -- nats/nats.h:2121
      Chunks  : aliased Interfaces.Unsigned_32;  -- nats/nats.h:2128
      Digest  : Interfaces.C.Strings.chars_ptr;  -- nats/nats.h:2135
      Deleted : aliased Extensions.bool;  -- nats/nats.h:2140
   end record
   with Convention => C_Pass_By_Copy;  -- nats/nats.h:2096

   --*
   --     * @brief Bucket is the name of the object store.
   --

   --*
   --     * @brief NUID is the unique identifier for the object set when putting the object into the store.
   --

   --*
   --     * @brief Size is the size of the object in bytes. It only includes the size of the object itself, not the metadata.
   --

   --*
   --     * @brief ModTime is the last modification time of the object (in unix nanoseconds).
   --

   --*
   --     * @brief Chunks is the number of chunks the object is split into.
   --     *
   --     * Maximum size of each chunk can be specified in objStoreMetaOptions.
   --

   --*
   --     * @brief Digest is the SHA-256 digest of the object.
   --     *
   --     * It is used to verify the integrity of the object.
   --

   --*
   --     * @brief Deleted indicates if the object is marked as deleted.
   --

   --*
   -- * List of object store information returned by #objStore_List.
   -- *
   -- * \note Once done, the list should be destroyed calling #objStoreInfoList_Destroy.
   -- *
   -- * @see objStoreInfoList_Destroy
   --

   type objStoreInfoList is record
      List  : System.Address;  -- nats/nats.h:2153
      Count : aliased int;  -- nats/nats.h:2154
   end record
   with Convention => C_Pass_By_Copy;  -- nats/nats.h:2151

   --*
   -- * This structure is used to provide additional options to some object store APIs.
   -- *
   -- * Some options will have a meaning only for some APIs. Each API that accepts
   -- * this structure will describe which options can be used and their exact meaning
   -- * in the context of the API.
   -- *
   -- * Typically, users will declare a variable of this type on the stack and initializes
   -- * it with #objStoreOptions_Init, and then pass the pointer to this variable to APIs
   -- * that need it.
   --

   --*
   --     * @brief ShowDeleted includes deleted object in the result.
   --     *
   --     * For some APIs, if this option is set to true, the returned value will include
   --     * objects that have been deleted.
   --

   type objStoreOptions is record
      ShowDeleted : aliased Extensions.bool;  -- nats/nats.h:2177
   end record
   with Convention => C_Pass_By_Copy;  -- nats/nats.h:2169

   --*
   -- * The Object Store watcher options.
   -- *
   -- * Initialize the object with #objStoreWatchOptions_Init
   --

   --*
   --     * @brief The watcher won't return information about deleted objects.
   --     *
   --     * If this is set to true, #objStoreWatcher_Next will not return information
   --     * about deleted objects.
   --

   type objStoreWatchOptions is record
      IgnoreDeletes : aliased Extensions.bool;  -- nats/nats.h:2194
      UpdatesOnly   : aliased Extensions.bool;  -- nats/nats.h:2202
   end record
   with Convention => C_Pass_By_Copy;  -- nats/nats.h:2186

   --*
   --     * @brief The watcher won't return information about existing objects.
   --     *
   --     * If this is set to true, #objStoreWatcher_Next will not return information
   --     * about objects that have already been added to the object store.
   --

   --* \brief A connection to a `NATS Streaming Server`.
   -- *
   -- * A #stanConnection represents a connection to a `NATS Streaming Server`.
   --

   --* \brief Interest on a given channel.
   -- *
   -- * A #stanSubscription represents interest in a given channel.
   --

   --* \brief The Streaming message.
   -- *
   -- * #stanMsg is the object passed to the subscriptions' message callbacks.
   --

   --* \brief Way to configure a #stanConnection.
   -- *
   -- * Options can be used to create a customized #stanConnection.
   --

   --* \brief Way to configure a #stanSubscription.
   -- *
   -- * Options can be used to create a customized #stanSubscription.
   --

   --* @}
   -- end of typesGroup
   -- Callbacks.
   --* \defgroup callbacksGroup Callbacks
   -- *
   -- *  NATS Callbacks.
   -- *  @{
   --

   --* \brief Callback used to deliver messages to the application.
   -- *
   -- * This is the callback that one provides when creating an asynchronous
   -- * subscription. The library will invoke this callback for each message
   -- * arriving through the subscription's connection.
   -- *
   -- * \warning If this callback is setup for a subject that is used as the reply
   -- * subject to #natsConnection_PublishRequest calls (and its variants), it
   -- * is possible to get an empty message with a header "Status" with value
   -- * "503" that is sent by the server when there were no responders on the
   -- * request's subject. Use #natsMsg_IsNoResponders to know if that is the case.
   -- *
   -- * @see natsConnection_Subscribe()
   -- * @see natsConnection_QueueSubscribe()
   -- * @see natsMsg_IsNoResponders()
   --

   type natsMsgHandler is
     access procedure
       (arg1 : access natsConnection;
        arg2 : access natsSubscription;
        arg3 : access natsMsg;
        arg4 : System.Address)
   with Convention => C;  -- nats/nats.h:2267

   --* \brief Callback invoked with the entry of an asynchronous get.
   -- *
   -- * This is the callback that one provides to #kvStore_GetAsync(). It is invoked
   -- * exactly once, either with the entry that was retrieved, or with the reason
   -- * why the get did not succeed.
   -- *
   -- * \note If the key does not exist, or if it has been deleted or purged, the
   -- * callback is invoked with a `NULL` entry and the #NATS_NOT_FOUND status,
   -- * the same way that #kvStore_Get() reports it.
   -- *
   -- * \note If the JetStream context that the #kvStore was created from is
   -- * destroyed while the get is still pending, the callback is invoked with a
   -- * `NULL` entry and the #NATS_ILLEGAL_STATE status, from the thread calling
   -- * #jsCtx_Destroy, before that call returns.
   -- *
   -- * \warning The user is responsible for calling #kvEntry_Destroy when no longer needed.
   -- *
   -- * \warning The callback is invoked from a library thread (or from the thread
   -- * destroying the JetStream context, see above), possibly before
   -- * #kvStore_GetAsync() returns. Callbacks are not guaranteed to be serialized:
   -- * two of them may run concurrently, and no ordering between gets should be
   -- * assumed, so the `closure` object (if non `NULL`) must be thread-safe.
   -- *
   -- * \warning The callback should not block, as it delays the delivery of the
   -- * context's other replies. See #kvStore_GetAsync() for handing the entry off
   -- * to an application thread.
   -- *
   -- * @see kvStore_GetAsync()
   -- *
   -- * @param kv the #kvStore that the entry was retrieved from.
   -- * @param e the #kvEntry, `NULL` if the get did not succeed.
   -- * @param s a #natsStatus that indicates if the get was successful.
   -- * @param closure the pointer to some user provided data, possibly `NULL`.
   --

   type kvGetCb is
     access procedure
       (arg1 : access kvStore;
        arg2 : access kvEntry;
        arg3 : NATS.Low_Level.nats_status_h.natsStatus;
        arg4 : System.Address)
   with Convention => C;  -- nats/nats.h:2304

   --* \brief Callback used to notify the user of asynchronous connection events.
   -- *
   -- * This callback is used for asynchronous events such as disconnected
   -- * and closed connections.
   -- *
   -- * @see natsOptions_SetClosedCB()
   -- * @see natsOptions_SetDisconnectedCB()
   -- * @see natsOptions_SetReconnectedCB()
   -- *
   -- * \warning Such callback is invoked from a dedicated thread and the state
   -- *          of the connection that triggered the event may have changed since
   -- *          that event was generated.
   --

   type natsConnectionHandler is
     access procedure (arg1 : access natsConnection; arg2 : System.Address)
   with Convention => C;  -- nats/nats.h:2320

   --* \brief Callback used to handle connections via proxy.
   -- *
   -- * This callback is used to handle connections via proxy.
   -- * It creates a socket, uses it for proxy verification, and returns it in `fd`
   -- * to be used for the NATS connection.
   -- *
   -- * The callback should return #NATS_OK if it has created a socket and returned it
   -- * in `fd`, or any other error, such as #NATS_ERR if not.
   -- *
   -- * @see natsOptions_SetProxyConnHandler
   --

   type natsProxyConnHandler is
     access function
       (arg1 : access natsSock;
        arg2 : Interfaces.C.Strings.chars_ptr;
        arg3 : int;
        arg4 : System.Address) return NATS.Low_Level.nats_status_h.natsStatus
   with Convention => C;  -- nats/nats.h:2334

   --* \brief Callback used to notify the user of errors encountered while processing
   -- *         inbound messages.
   -- *
   -- * This callback is used to process asynchronous errors encountered while processing
   -- * inbound messages, such as #NATS_SLOW_CONSUMER.
   --

   type natsErrHandler is
     access procedure
       (arg1 : access natsConnection;
        arg2 : access natsSubscription;
        arg3 : NATS.Low_Level.nats_status_h.natsStatus;
        arg4 : System.Address)
   with Convention => C;  -- nats/nats.h:2343

   --* \brief Attach this connection to the external event loop.
   -- *
   -- * After a connection has (re)connected, this callback is invoked. It should
   -- * perform the necessary work to start polling the given socket for READ events.
   -- *
   -- * @param userData location where the adapter implementation will store the
   -- * object it created and that will later be passed to all other callbacks. If
   -- * `*userData` is not `NULL`, this means that this is a reconnect event.
   -- * @param loop the event loop (as a generic void*) this connection is being
   -- * attached to.
   -- * @param nc the connection being attached to the event loop.
   -- * @param socket the socket to poll for read/write events.
   --

   type natsEvLoop_Attach is
     access function
       (arg1 : System.Address;
        arg2 : System.Address;
        arg3 : access natsConnection;
        arg4 : natsSock) return NATS.Low_Level.nats_status_h.natsStatus
   with Convention => C;  -- nats/nats.h:2360

   --* \brief Read event needs to be added or removed.
   -- *
   -- * The `NATS` library will invoke this callback to indicate if the event
   -- * loop should start (`add is `true`) or stop (`add` is `false`) polling
   -- * for read events on the socket.
   -- *
   -- * @param userData the pointer to an user object created in #natsEvLoop_Attach.
   -- * @param add `true` if the event library should start polling, `false` otherwise.
   --

   type natsEvLoop_ReadAddRemove is
     access function
       (arg1 : System.Address; arg2 : Extensions.bool)
        return NATS.Low_Level.nats_status_h.natsStatus
   with Convention => C;  -- nats/nats.h:2375

   --* \brief Write event needs to be added or removed.
   -- *
   -- * The `NATS` library will invoke this callback to indicate if the event
   -- * loop should start (`add is `true`) or stop (`add` is `false`) polling
   -- * for write events on the socket.
   -- *
   -- * @param userData the pointer to an user object created in #natsEvLoop_Attach.
   -- * @param add `true` if the event library should start polling, `false` otherwise.
   --

   type natsEvLoop_WriteAddRemove is
     access function
       (arg1 : System.Address; arg2 : Extensions.bool)
        return NATS.Low_Level.nats_status_h.natsStatus
   with Convention => C;  -- nats/nats.h:2388

   --* \brief Detach from the event loop.
   -- *
   -- * The `NATS` library will invoke this callback to indicate that the connection
   -- * no longer needs to be attached to the event loop. User can cleanup some state.
   -- *
   -- * @param userData the pointer to an user object created in #natsEvLoop_Attach.
   --

   type natsEvLoop_Detach is
     access function
       (arg1 : System.Address) return NATS.Low_Level.nats_status_h.natsStatus
   with Convention => C;  -- nats/nats.h:2399

   --* \brief Callback used to fetch and return account signed user JWT.
   -- *
   -- * This handler is invoked when connecting and reconnecting. It should
   -- * return the user JWT that will be sent to the server.
   -- *
   -- * The user JWT is returned as a string that is allocated by the user and is
   -- * freed by the library after the handler is invoked.
   -- *
   -- * If the user is unable to return the JWT, a status other than `NATS_OK` should
   -- * be returned (we recommend `NATS_ERR`). A custom error message can be returned
   -- * through `customErrTxt`. The user must allocate the memory for this error
   -- * message and the library will free it after the invocation of the handler.
   -- *
   -- * \warning There may be repeated invocations of this handler for a given connection
   -- * so it is crucial to always return a copy of the user JWT maintained by the
   -- * application, since again, the library will free the memory pointed by `userJWT`
   -- * after each invocation of this handler.
   -- *
   -- * @see natsOptions_SetUserCredentialsCallbacks()
   -- * @see natsOptions_SetUserCredentialsFromFiles()
   --

   type natsUserJWTHandler is
     access function
       (arg1 : System.Address; arg2 : System.Address; arg3 : System.Address)
        return NATS.Low_Level.nats_status_h.natsStatus
   with Convention => C;  -- nats/nats.h:2423

   --* \brief Callback used to sign a nonce sent by the server.
   -- *
   -- * This handler is invoked when connecting and reconnecting. It should
   -- * sign the given `nonce` and return a raw signature through `signature` and
   -- * specify how many characters the signature has using `signatureLength`.
   -- *
   -- * The memory pointed by `signature` must be allocated by the user and
   -- * will be freed by the library after each invocation of this handler.
   -- *
   -- * If the user is unable to sign, a status other than `NATS_OK` (we recommend
   -- * `NATS_ERR`) should be returned. A custom error message can be returned
   -- * through `customErrTxt`. The user must allocate the memory for this error
   -- * message and the library will free it after the invocation of this handler.
   -- *
   -- * The library will base64 encode this raw signature and send that to the server.
   -- *
   -- * \warning There may be repeated invocations of this handler for a given connection
   -- * so it is crucial to always return a copy of the signature, since again,
   -- * the library will free the memory pointed by `signature` after each invocation
   -- * of this handler.
   -- *
   -- * @see natsOptions_SetUserCredentialsCallbacks()
   -- * @see natsOptions_SetUserCredentialsFromFiles()
   -- * @see natsOptions_SetNKey()
   --

   type natsSignatureHandler is
     access function
       (arg1 : System.Address;
        arg2 : System.Address;
        arg3 : access int;
        arg4 : Interfaces.C.Strings.chars_ptr;
        arg5 : System.Address) return NATS.Low_Level.nats_status_h.natsStatus
   with Convention => C;  -- nats/nats.h:2454

   --* \brief Callback used to build a token on connections and reconnections.
   -- *
   -- * This is the function that one provides to build a different token at each reconnect.
   -- *
   -- * @see natsOptions_SetTokenHandler()
   -- *
   -- * \warning Such callback is invoked synchronously from the connection thread.
   --

   type natsTokenHandler is
     access function
       (arg1 : System.Address) return Interfaces.C.Strings.chars_ptr
   with Convention => C;  -- nats/nats.h:2469

   --* \brief Callback used to notify that an object lifecycle is complete.
   -- *
   -- * Currently used for asynchronous #natsSubscription objects. When set, this callback will
   -- * be invoked after the subscription is closed and the message handler has returned.
   -- *
   -- * @see natsSubscription_SetOnCompleteCB()
   --

   type natsOnCompleteCB is access procedure (arg1 : System.Address)
   with Convention => C;  -- nats/nats.h:2479

   --* \brief Callback used to specify how long to wait between reconnects.
   -- *
   -- * This callback is used to get from the user the desired delay the library
   -- * should pause before attempting to reconnect again. Note that this is invoked
   -- * after the library tried the whole list of URLs and failed to reconnect.
   -- *
   -- * \note This callback is invoked from the connection reconnect thread and waits
   -- * for user input. It should not block and instead quickly return the desired
   -- * reconnect delay.
   -- * The state of the connection is disconnected when this callback is invoked.
   -- * Not much can be done with the passed connection, but user can call
   -- * #natsConnection_Close() if desired. This will abort the reconnect attempts
   -- * and close the connection.
   -- *
   -- * @param nc the pointer to the #natsConnection invoking this handler.
   -- * @param attempts the number of times the library tried the whole list of server URLs.
   -- * @param closure an optional pointer to a user defined object that was specified when
   -- * registering the callback.
   -- * @return the number of milliseconds to wait before trying to reconnect.
   --

   type natsCustomReconnectDelayHandler is
     access function
       (arg1 : access natsConnection; arg2 : int; arg3 : System.Address)
        return Interfaces.Integer_64
   with Convention => C;  -- nats/nats.h:2501

   --* \brief SSL certificate verification callback.
   -- *
   -- * This is invoked during SSL handshake and allows the user to inspect and validate
   -- * the certificate chain.
   -- *
   -- * The `ctx` pointer should be cast to `(X509_STORE_CTX*)` before use:
   -- *
   -- * \code{.unparsed}
   -- * int
   -- * mySSLVerifyCb(int preverifyOk, void *ctx)
   -- * {
   -- *      X509 *cert = X509_STORE_CTX_get_current_cert((X509_STORE_CTX*) ctx);
   -- *      ...
   -- * }
   -- * \endcode
   -- *
   -- * See https://docs.openssl.org/master/man3/SSL_CTX_set_verify/ for more details.
   -- *
   -- * @param preverifyOk indicates whether the verification of the certificate in question
   -- * was passed (preverifyOk=1) or not (preverifyOk=0).
   -- * @param ctx a pointer to the complete context used for the certificate chain verification.
   -- * The application should cast this to `(X509_STORE_CTX*)` before use.
   --

   type natsSSLVerifyCb is
     access function (arg1 : int; arg2 : System.Address) return int
   with Convention => C;  -- nats/nats.h:2526

   --* \brief Callback used to process asynchronous publish errors from JetStream.
   -- *
   -- * Callback used to process asynchronous publish errors from JetStream #js_PublishAsync
   -- * and #js_PublishMsgAsync calls. The provided #jsPubAckErr object gives the user
   -- * access to the encountered error along with the original message sent to the server
   -- * for possible restransmitting.
   -- *
   -- * \note If the message is resent, the library will not destroy the original
   -- * message and once again take ownership of it. To resend the message, do the
   -- * following so that the library knows not to destroy the message (since the
   -- * call will clear the `Msg` field from the #jsPubAckErr object).
   -- *
   -- * \code{.unparsed}
   -- * void myPAECallback(jsCtx *js, jsPubAckErr *pae, void* closure)
   -- * {
   -- *      ...
   -- *      // Resend the message
   -- *      js_PublishMsgAsync(js, &(pae->Msg), NULL);
   -- * }
   -- * \endcode
   -- *
   -- * \warning The #jsPubAckErr object and its content will be invalid as
   -- * soon as the callback returns.
   -- *
   -- * \warning Unlike a NATS message callback, the user does not have to destroy
   -- * the original NATS message (present in the #jsPubAckErr object), the
   -- * library will do it.
   -- *
   -- * @param js the pointer to the #jsCtx object.
   -- * @param pae the pointer to the #jsPubAckErr object.
   -- * @param closure an optional pointer to a user defined object that was specified when
   -- * registering the callback.
   --

   --* \brief Callback used to process asynchronous publish responses from JetStream.
   -- *
   -- * Callback used to process asynchronous publish responses (positive and negatives)
   -- * from JetStream #js_PublishAsync and #js_PublishMsgAsync calls. The provided
   -- * #jsPubAck or #jsPubAckErr objects give the user access to the successful
   -- * acknowledgment from the server or the encountered error along with the original
   -- * message sent to the server for possible restransmitting.
   -- *
   -- * \warning The user is responsible for destroying the message. If the message
   -- * is resent using the #js_PublishMsgAsync call, the library is taking ownership
   -- * of the message and calling #natsMsg_Destroy will have no effect because
   -- * the pointer will have been set to `NULL`. So it is recommended to always
   -- * call #natsMsg_Destroy at the end of the function.
   -- *
   -- * \code{.unparsed}
   -- * void myAckHandler(jsCtx *js, natsMsg *msg, jsPubAck *pa, jsPubAckErr *pae, void *closure)
   -- * {
   -- *      if (pa != NULL)
   -- *      {
   -- *              // Success case...
   -- *      }
   -- *      else if (pae != NULL)
   -- *      {
   -- *              // Error case...
   -- *              // If the application wants to resend the message:
   -- *              js_PublishMsgAsync(js, &msg, NULL);
   -- *      }
   -- *      natsMsg_Destroy(msg);
   -- * }
   -- * \endcode
   -- *
   -- * \warning The #jsPubAck and #jsPubAckErr objects and their content will be
   -- * invalid as soon as the callback returns.
   -- *
   -- * @param js the pointer to the #jsCtx object.
   -- * @param msg the pointer to the original published #natsMsg.
   -- * @param pa the pointer to the #jsPubAck object.
   -- * @param pae the pointer to the #jsPubAckErr object.
   -- * @param closure an optional pointer to a user defined object that was specified when
   -- * registering the callback.
   --

   --* \brief Callback invoked when a thread created by the library starts.
   -- *
   -- * This callback can be used to configure a thread that is started by the library.
   -- *
   -- * For instance, one could use this callback to specify thread affinity.
   -- * On Linux, such code could look like this:
   -- *
   -- * \code{.unparsed}
   -- *
   -- * natsClientConfig cfg = {
   -- *     .LockSpinCount = -1,
   -- *     .ThreadStartedHandler = pin_current_thread,
   -- *     .ThreadStartedHandlerClosure = NULL // No closure needed for this.
   -- * };
   -- * s = nats_OpenWithConfig(&c);
   -- *
   -- * (...)
   -- *
   -- * void pin_current_thread(void *closure)
   -- * {
   -- *     cpu_set_t cpuset;
   -- *     CPU_ZERO(&cpuset);
   -- *     // Set CPU 3 (since the first CPU on the system corresponds to a cpu value of 0)
   -- *     CPU_SET(2, &cpuset);
   -- *
   -- *     pthread_setaffinity_np(
   -- *         pthread_self(),
   -- *         sizeof(cpu_set_t),
   -- *         &cpuset
   -- *     );
   -- * }
   -- * \endcode
   -- *
   -- * @see nats_OpenWithConfig()
   -- *
   -- * \warning Such callback is invoked from different threads, so use of the `closure`
   -- *          object (if non `NULL`) must be thread-safe.
   -- *
   -- * @param closure user-defined object, possibly `NULL`.
   --

   --* \brief Callback invoked for each entry of a watcher.
   -- *
   -- * If the watcher is created with #kvWatchOptions.Callback, then the provided
   -- * callback (and #kvWatchOptions.Closure, which can be `NULL`) will be invoked
   -- * when an entry is available.
   -- *
   -- * \note An entry can be NULL the same way that when returned from
   -- * #kvWatcher_Next to indicate the end if the initialization of the watcher.
   -- * Also, the provided status may be other than #NATS_OK to indicate an issue
   -- * deserializing the entry.
   -- *
   -- * \note If the watcher is stopped in the callback no other entry will be
   -- * presented. If the watcher is called in a different thread, no error
   -- * status is posted to the callback, entries are simply not dispatched.
   -- *
   -- * \warning The user is responsible for calling #kvEntry_Destroy when no longer needed.
   -- *
   -- * @param w the #kvWatcher
   -- * @param e the #kvEntry, possibly `NULL` to indicate that the watcher
   -- * initialization is done.
   -- * @param s a #natsStatus that indicates if there was an error creating the entry.
   -- * @param closure the pointer to some user provided data (#kvWatchOptions.Closure),
   -- * possibly `NULL`.
   --

   --* \brief Callback used to notify of an asynchronous publish result.
   -- *
   -- * This is used for asynchronous publishing to provide status of the acknowledgment.
   -- * The function will be passed the GUID and any error state. No error means the
   -- * message was successfully received by NATS Streaming.
   -- *
   -- * @see stanConnection_PublishAsync()
   --

   --* \brief Callback used to deliver messages to the application.
   -- *
   -- * This is the callback that one provides when creating an asynchronous
   -- * subscription. The library will invoke this callback for each message
   -- * arriving through the subscription's connection.
   -- *
   -- * @see stanConnection_Subscribe()
   -- * @see stanConnection_QueueSubscribe()
   --

   --* \brief Callback used to notify the user of the permanent loss of the connection.
   -- *
   -- * This callback is used to notify the user that the connection to the Streaming
   -- * server is permanently lost.
   -- *
   --

   --* @}
   -- end of callbacksGroup
   -- Functions.
   --* \defgroup funcGroup Functions
   -- *
   -- *  NATS Functions.
   -- *  @{
   --

   --* \defgroup libraryGroup Library
   -- *
   -- *  Library and helper functions.
   -- * @{
   --

   --* \brief Initializes the library.
   -- *
   -- * This initializes the library, with more control over how threads and/or
   -- * thread pools are used to deliver messages to the application.
   -- *
   -- * It is invoked automatically when creating a connection, with the default
   -- * settings (same as nats_Open(-1)).
   -- *
   -- * \warning You must not call #nats_Open[WithConfig] and #nats_Close
   -- * concurrently.
   -- *
   -- * @param config points to a natsClientConfig. A copy of the settings is made,
   -- * so the config can be freed after initializing the NATS client.
   --

   function nats_OpenWithConfig
     (config : access natsClientConfig)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:2741
   with
     Import        => True,
     Convention    => C,
     External_Name => "nats_OpenWithConfig";

   --* \brief Initializes the library.
   -- *
   -- * This initializes the library.
   -- *
   -- * It is invoked automatically when creating a connection, using a default
   -- * spin count. However, you can call this explicitly before creating the very
   -- * first connection in order for your chosen spin count to take effect.
   -- *
   -- * \warning You must not call #nats_Open and #nats_Close concurrently.
   -- *
   -- * @param lockSpinCount The number of times the library will spin trying to
   -- * lock a mutex object.
   --

   function nats_Open
     (lockSpinCount : Interfaces.Integer_64)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:2757
   with Import => True, Convention => C, External_Name => "nats_Open";

   --* \brief Returns the Library's version.
   -- *
   -- * Returns the version of the library your application is linked with.
   --

   function nats_GetVersion
      return Interfaces.C.Strings.chars_ptr  -- nats/nats.h:2765
   with Import => True, Convention => C, External_Name => "nats_GetVersion";

   --* \brief Returns the Library's version as a number.
   -- *
   -- * The version is returned as an hexadecimal number. For instance, if the
   -- * string version is "1.2.3", the value returned will be:
   -- *
   -- * > 0x010203
   --

   function nats_GetVersionNumber
      return Interfaces.Unsigned_32  -- nats/nats.h:2775
   with
     Import        => True,
     Convention    => C,
     External_Name => "nats_GetVersionNumber";

   --* \brief Check that the header is compatible with the library.
   -- *
   -- * The version of the header you used to compile your application may be
   -- * incompatible with the library the application is linked with.
   -- *
   -- * This function will check that the two are compatibles. If they are not,
   -- * a message is printed and the application will exit.
   -- *
   -- * @return `true` if the header and library are compatibles, otherwise the
   -- * application exits.
   -- *
   -- * @see nats_GetVersion
   -- * @see nats_GetVersionNumber
   --

   function nats_CheckCompatibilityImpl
     (reqVerNumber : Interfaces.Unsigned_32;
      verNumber    : Interfaces.Unsigned_32;
      verString    : Interfaces.C.Strings.chars_ptr)
      return Extensions.bool  -- nats/nats.h:2801
   with
     Import        => True,
     Convention    => C,
     External_Name => "nats_CheckCompatibilityImpl";

   --* \brief Gives the current time in milliseconds.
   -- *
   -- * Gives the current time in milliseconds.
   --

   function nats_Now return Interfaces.Integer_64  -- nats/nats.h:2810
   with Import => True, Convention => C, External_Name => "nats_Now";

   --* \brief Gives the current time in nanoseconds.
   -- *
   -- * Gives the current time in nanoseconds. When such granularity is not
   -- * available, the time returned is still expressed in nanoseconds.
   --

   function nats_NowInNanoSeconds
      return Interfaces.Integer_64  -- nats/nats.h:2818
   with
     Import        => True,
     Convention    => C,
     External_Name => "nats_NowInNanoSeconds";

   --* \brief Gives the current time in nanoseconds using monotonic timer.
   -- *
   -- * Gives the current time in nanoseconds. When such granularity is not
   -- * available, the time returned is still expressed in nanoseconds.
   -- * Using monotonic timer is more reliable than using the real time
   -- * when measuring time intervals.
   -- *
   -- * \note On Windows platforms, this function uses the QueryPerformanceCounter.
   --

   function nats_NowMonotonicInNanoSeconds
      return Interfaces.Integer_64  -- nats/nats.h:2830
   with
     Import        => True,
     Convention    => C,
     External_Name => "nats_NowMonotonicInNanoSeconds";

   --* \brief Sleeps for a given number of milliseconds.
   -- *
   -- * Causes the current thread to be suspended for at least the number of
   -- * milliseconds.
   -- *
   -- * @param sleepTime the number of milliseconds.
   --

   procedure nats_Sleep
     (sleepTime : Interfaces.Integer_64)  -- nats/nats.h:2840
   with Import => True, Convention => C, External_Name => "nats_Sleep";

   --* \brief Returns the calling thread's last known error.
   -- *
   -- * Returns the calling thread's last known error. This can be useful when
   -- * #natsConnection_Connect fails. Since no connection object is returned,
   -- * you would not be able to call #natsConnection_ReadLastError.
   -- *
   -- * @param status if not `NULL`, this function will store the last error status
   -- * in there.
   -- * @return the thread local error string.
   -- *
   -- * \warning Do not free the string returned by this function.
   --

   function nats_GetLastError
     (status : access NATS.Low_Level.nats_status_h.natsStatus)
      return Interfaces.C.Strings.chars_ptr  -- nats/nats.h:2855
   with Import => True, Convention => C, External_Name => "nats_GetLastError";

   --* \brief Returns the calling thread's last known error stack.
   -- *
   -- * Copies the calling thread's last known error stack into the provided buffer.
   -- * If the buffer is not big enough, #NATS_INSUFFICIENT_BUFFER is returned.
   -- *
   -- * @param buffer the buffer into the stack is copied.
   -- * @param bufLen the size of the buffer
   --

   function nats_GetLastErrorStack
     (buffer : Interfaces.C.Strings.chars_ptr; bufLen : size_t)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:2866
   with
     Import        => True,
     Convention    => C,
     External_Name => "nats_GetLastErrorStack";

   --* \brief Prints the calling thread's last known error stack into the file.
   -- *
   -- * This call prints the calling thread's last known error stack into the file `file`.
   -- * It first prints the error status and the error string, then the stack.
   -- *
   -- * Here is an example for a call:
   -- *
   -- * \code{.unparsed}
   -- * Error: 29 - SSL Error - (conn.c:565): SSL handshake error: sslv3 alert bad certificate
   -- * Stack: (library version: 1.2.3-beta)
   -- *   01 - _makeTLSConn
   -- *   02 - _checkForSecure
   -- *   03 - _processExpectedInfo
   -- *   04 - _processConnInit
   -- *   05 - _connect
   -- *   06 - natsConnection_Connect
   -- * \endcode
   -- *
   -- * @param file the file the stack is printed to.
   --

   procedure nats_PrintLastErrorStack
     (the_file : Interfaces.C_Streams.FILEs)  -- nats/nats.h:2889
   with
     Import        => True,
     Convention    => C,
     External_Name => "nats_PrintLastErrorStack";

   --* \brief Sets the maximum size of the global message delivery thread pool.
   -- *
   -- * Normally, each asynchronous subscriber that is created has its own
   -- * message delivery thread. The advantage is that it reduces lock
   -- * contentions, therefore improving performance.<br>
   -- * However, if an application creates many subscribers, this is not scaling
   -- * well since the process would use too many threads.
   -- *
   -- * The library has a thread pool that can perform message delivery. If
   -- * a connection is created with the proper option set
   -- * (#natsOptions_UseGlobalMessageDelivery), then this thread pool
   -- * will be responsible for delivering the messages. The thread pool is
   -- * lazily initialized, that is, no thread is used as long as no subscriber
   -- * (requiring global message delivery) is created.
   -- *
   -- * Each subscriber will be attached to a given worker on the pool so that
   -- * message delivery order is guaranteed.
   -- *
   -- * This call allows you to set the maximum size of the pool.
   -- *
   -- * \note At this time, a pool does not shrink, but the caller will not get
   -- * an error when calling this function with a size smaller than the current
   -- * size.
   -- *
   -- * @see natsOptions_UseGlobalMessageDelivery()
   -- * @see \ref envVariablesGroup
   -- *
   -- * @param max the maximum size of the pool.
   --

   function nats_SetMessageDeliveryPoolSize
     (max : int)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:2921
   with
     Import        => True,
     Convention    => C,
     External_Name => "nats_SetMessageDeliveryPoolSize";

   --* \brief Release thread-local memory possibly allocated by the library.
   -- *
   -- * This needs to be called on user-created threads where NATS calls are
   -- * performed. This does not need to be called in threads created by
   -- * the library. For instance, do not call this function in the
   -- * message handler that you specify when creating a subscription.
   -- *
   -- * Also, you do not need to call this in an user thread (or the main)
   -- * if you are calling nats_Close() there.
   --

   procedure nats_ReleaseThreadMemory  -- nats/nats.h:2934
   with
     Import        => True,
     Convention    => C,
     External_Name => "nats_ReleaseThreadMemory";

   --* \brief Signs a given text using the provided private key.
   -- *
   -- * The key is the encoded string representation of the private key, or seed.
   -- * This is what you get when generating an NKey using NATS tooling.
   -- *
   -- * The input is a string, generally the nonce sent by the server when
   -- * accepting a connection.
   -- *
   -- * This function signs the input and returns the signature through the
   -- * output arguments. This call allocates memory necessary to hold
   -- * the signature. If this is used as part of the signature callback
   -- * passed to #natsOptions_SetNKey(), then the memory will be automatically
   -- * freed by the library after the signature has been inserted in the CONNECT
   -- * protocol.
   -- * If this function is used outside of this context, it is the user responsibility
   -- * to free the allocated memory when no longer needed.
   -- *
   -- * @see natsOptions_SetNKey()
   -- *
   -- * @param encodedSeed the string encoded private key, also known as seed.
   -- * @param input the input to be signed.
   -- * @param signature the memory location of allocated memory containing the signed input.
   -- * @param signatureLength the size of the allocated signature.
   --

   function nats_Sign
     (encodedSeed     : Interfaces.C.Strings.chars_ptr;
      input           : Interfaces.C.Strings.chars_ptr;
      signature       : System.Address;
      signatureLength : access int)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:2961
   with Import => True, Convention => C, External_Name => "nats_Sign";

   --* \brief Tear down the library.
   -- *
   -- * Releases memory used by the library.
   -- *
   -- * For this to take effect, all NATS objects that you have created
   -- * must first be destroyed.
   -- *
   -- * This call does not block and it is possible that the library
   -- * is not unloaded right away if there are still internal threads referencing
   -- * it, so calling #nats_Open() right away may fail. If you want to ensure
   -- * that the library is fully unloaded, call #nats_CloseAndWait() instead.
   -- *
   -- * \note There are still a small number of thread local keys and a mutex
   -- * that are not freed until the application exit (in which case a final cleanup
   -- * is executed).
   -- *
   -- * \warning You must not call #nats_Open and #nats_Close concurrently.
   -- *
   -- * @see nats_CloseAndWait()
   --

   procedure nats_Close  -- nats/nats.h:2987
   with Import => True, Convention => C, External_Name => "nats_Close";

   --* \brief Tear down the library and wait for all resources to be released.
   -- *
   -- * Similar to #nats_Close() except that this call will make sure that all
   -- * references to the library are decremented before returning (up to the
   -- * given timeout). Internal threads (such as subscriptions dispatchers,
   -- * etc..) hold a reference to the library. Only when all references have
   -- * been released that this call will return. It means that you must call
   -- * all the "destroy" calls before calling this function, otherwise it will
   -- * block forever (or up to given timeout).
   -- *
   -- * For instance, this code would "deadlock":
   -- * \code{.unparsed}
   -- * natsConnection_ConnectTo(&nc, NATS_DEFAULT_URL);
   -- * nats_CloseWait(0);
   -- * natsConnection_Destroy(nc);
   -- * \endcode
   -- * But this would work as expected:
   -- * \code{.unparsed}
   -- * natsConnection_ConnectTo(&nc, NATS_DEFAULT_URL);
   -- * natsConnection_Destroy(nc);
   -- * nats_CloseWait(0);
   -- * \endcode
   -- * The library and other objects (such as connections, subscriptions, etc)
   -- * use internal threads. After the destroy call, it is possible or even likely
   -- * that some threads are still running, holding references to the library.
   -- * Unlike #nats_Close(), which will simply ensure that the library is ultimately
   -- * releasing memory, the #nats_CloseAndWait() API will ensure that all those internal
   -- * threads have unrolled and that the memory used by the library is released before
   -- * returning.
   -- *
   -- * \note If a timeout is specified, the call may return #NATS_TIMEOUT but the
   -- * library is still being tear down and memory will be released. The error is just
   -- * to notify you that the operation did not complete in the allotted time. Calling
   -- * #nats_Open() in this case (or any implicit opening of the library) may result
   -- * in an error since the library may still be in the process of being closed.
   -- *
   -- * \warning Due to the blocking nature it is illegal to call this from any
   -- * NATS thread (such as message or connection callbacks). If trying to do so,
   -- * a #NATS_ILLEGAL_STATE error will be returned.
   -- *
   -- * @see nats_Close()
   -- *
   -- * @param timeout the maximum time to wait for the library to be closed. If
   -- * negative or 0, waits for as long as needed.
   --

   function nats_CloseAndWait
     (timeout : Interfaces.Integer_64)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:3035
   with Import => True, Convention => C, External_Name => "nats_CloseAndWait";

   --* @}
   -- end of libraryGroup
   --* \defgroup statusGroup Status
   -- *
   -- * Functions related to #natsStatus.
   -- * @{
   --

   --* \brief Get the text corresponding to a #natsStatus.
   -- *
   -- * Returns the static string corresponding to the given status.
   -- *
   -- * \warning The returned string is a static string, do not attempt to free
   -- * it.
   -- *
   -- * @param s status to get the text representation from.
   --

   function natsStatus_GetText
     (s : NATS.Low_Level.nats_status_h.natsStatus)
      return Interfaces.C.Strings.chars_ptr  -- nats/nats.h:3055
   with Import => True, Convention => C, External_Name => "natsStatus_GetText";

   --* @}
   -- end of statusGroup
   --* \defgroup statsGroup Statistics
   -- *
   -- *  Statistics Functions.
   -- *  @{
   --

   --* \brief Creates a #natsStatistics object.
   -- *
   -- * Creates a statistics object that can be passed to #natsConnection_GetStats().
   -- *
   -- * \note The object needs to be destroyed when no longer needed.
   -- *
   -- * @see #natsStatistics_Destroy()
   -- *
   -- * @param newStats the location where to store the pointer to the newly created
   -- * #natsStatistics object.
   --

   function natsStatistics_Create
     (newStats : System.Address)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:3077
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsStatistics_Create";

   --* \brief Extracts the various statistics values.
   -- *
   -- * Gets the counts out of the statistics object.
   -- *
   -- * \note You can pass `NULL` to any of the count your are not interested in
   -- * getting.
   -- *
   -- * @see natsConnection_GetStats()
   -- *
   -- * @param stats the pointer to the #natsStatistics object to get the values from.
   -- * @param inMsgs total number of inbound messages.
   -- * @param inBytes total size (in bytes) of inbound messages.
   -- * @param outMsgs total number of outbound messages.
   -- * @param outBytes total size (in bytes) of outbound messages.
   -- * @param reconnects total number of times the client has reconnected.
   --

   function natsStatistics_GetCounts
     (stats      : access constant natsStatistics;
      inMsgs     : access Interfaces.Unsigned_64;
      inBytes    : access Interfaces.Unsigned_64;
      outMsgs    : access Interfaces.Unsigned_64;
      outBytes   : access Interfaces.Unsigned_64;
      reconnects : access Interfaces.Unsigned_64)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:3096
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsStatistics_GetCounts";

   --* \brief Destroys the #natsStatistics object.
   -- *
   -- * Destroys the statistics object, freeing up memory.
   -- *
   -- * @param stats the pointer to the #natsStatistics object to destroy.
   --

   procedure natsStatistics_Destroy
     (stats : access natsStatistics)  -- nats/nats.h:3108
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsStatistics_Destroy";

   --* @}
   -- end of statsGroup
   --* \defgroup optsGroup Options
   -- *
   -- *  NATS Options.
   -- *  @{
   --

   --* \brief Creates a #natsOptions object.
   -- *
   -- * Creates a #natsOptions object. This object is used when one wants to set
   -- * specific options prior to connecting to the `NATS Server`.
   -- *
   -- * After making the appropriate natsOptions_Set calls, this object is passed
   -- * to the #natsConnection_Connect() call, which will clone this object. After
   -- * natsConnection_Connect() returns, modifications to the options object
   -- * will not affect the connection.
   -- *
   -- * \note The object needs to be destroyed when no longer needed.*
   -- *
   -- * @see natsConnection_Connect()
   -- * @see natsOptions_Destroy()
   -- *
   -- * @param newOpts the location where store the pointer to the newly created
   -- * #natsOptions object.
   --

   function natsOptions_Create
     (newOpts : System.Address)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:3137
   with Import => True, Convention => C, External_Name => "natsOptions_Create";

   --* \brief Sets the URL to connect to.
   -- *
   -- * Sets the URL of the `NATS Server` the client should try to connect to. The
   -- * URL can contain optional user name and password. %-encoding is supported for
   -- * entering special characters.
   -- *
   -- * Some valid URLS:
   -- *
   -- * - nats://localhost:4222
   -- * - nats://user\@localhost:4222
   -- * - nats://user:password\@localhost:4222
   -- *
   -- * @see natsOptions_SetServers
   -- * @see natsOptions_SetUserInfo
   -- * @see natsOptions_SetToken
   -- *
   -- * @param opts the pointer to the #natsOptions object.
   -- * @param url the string representing the URL the connection should use to
   -- * connect to the server.
   -- *
   --

   -- * The above is for doxygen. The proper syntax for username/password
   -- * is without the '\' character:
   -- *
   -- * nats://localhost:4222
   -- * nats://user@localhost:4222
   -- * nats://user:password@localhost:4222
   --

   function natsOptions_SetURL
     (opts : access natsOptions; url : Interfaces.C.Strings.chars_ptr)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:3169
   with Import => True, Convention => C, External_Name => "natsOptions_SetURL";

   --* \brief Set the list of servers to try to (re)connect to.
   -- *
   -- * This specifies a list of servers to try to connect (or reconnect) to.
   -- * Note that if you call #natsOptions_SetURL() too, the actual list will contain
   -- * the one from #natsOptions_SetURL() and the ones specified in this call.
   -- *
   -- * @see natsOptions_SetURL
   -- * @see natsOptions_SetUserInfo
   -- * @see natsOptions_SetToken
   -- *
   -- * @param opts the pointer to the #natsOptions object.
   -- * @param servers the array of strings representing the server URLs.
   -- * @param serversCount the size of the array.
   --

   function natsOptions_SetServers
     (opts : access natsOptions; servers : System.Address; serversCount : int)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:3186
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsOptions_SetServers";

   --* \brief Sets the user name/password to use when not specified in the URL.
   -- *
   -- * Credentials are usually provided through the URL in the form:
   -- * <c>nats://foo:bar\@localhost:4222</c>.<br>
   -- * Until now, you could specify URLs in two ways, with #natsOptions_SetServers
   -- * or #natsConnection_ConnectTo. The client library would connect (or reconnect)
   -- * only to this given list of URLs, so if any of the server in the list required
   -- * authentication, you were responsible for providing the appropriate credentials
   -- * in the URLs.<br>
   -- * <br>
   -- * However, with cluster auto-discovery, the client library asynchronously receives
   -- * URLs of servers in the cluster. These URLs do not contain any embedded credentials.
   -- * <br>
   -- * You need to use this function (or #natsOptions_SetToken) to instruct the client
   -- * library to use those credentials when connecting to a server that requires
   -- * authentication and for which there is no embedded credentials in the URL.
   -- *
   -- * @see natsOptions_SetToken
   -- * @see natsOptions_SetURL
   -- * @see natsOptions_SetServers
   -- *
   -- * @param opts the pointer to the #natsOptions object.
   -- * @param user the user name to send to the server during connect.
   -- * @param password the password to send to the server during connect.
   --

   function natsOptions_SetUserInfo
     (opts     : access natsOptions;
      user     : Interfaces.C.Strings.chars_ptr;
      password : Interfaces.C.Strings.chars_ptr)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:3214
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsOptions_SetUserInfo";

   --* \brief Sets the token to use when not specified in the URL.
   -- *
   -- * Tokens are usually provided through the URL in the form:
   -- * <c>nats://mytoken\@localhost:4222</c>.<br>
   -- * Until now, you could specify URLs in two ways, with #natsOptions_SetServers
   -- * or #natsConnection_ConnectTo. The client library would connect (or reconnect)
   -- * only to this given list of URLs, so if any of the server in the list required
   -- * authentication, you were responsible for providing the appropriate token
   -- * in the URLs.<br>
   -- * <br>
   -- * However, with cluster auto-discovery, the client library asynchronously receives
   -- * URLs of servers in the cluster. These URLs do not contain any embedded tokens.
   -- * <br>
   -- * You need to use this function (or #natsOptions_SetUserInfo) to instruct the client
   -- * library to use this token when connecting to a server that requires
   -- * authentication and for which there is no embedded token in the URL.
   -- *
   -- * @see natsOptions_SetUserInfo
   -- * @see natsOptions_SetURL
   -- * @see natsOptions_SetServers
   -- *
   -- * @param opts the pointer to the #natsOptions object.
   -- * @param token the token to send to the server during connect.
   --

   function natsOptions_SetToken
     (opts : access natsOptions; token : Interfaces.C.Strings.chars_ptr)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:3241
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsOptions_SetToken";

   --* \brief Sets the tokenCb to use whenever a token is needed.
   -- *
   -- * For use cases where setting a static token through the URL<br>
   -- * or through #natsOptions_SetToken is not desirable.<br>
   -- * <br>
   -- * This function can be used to generate a token whenever the client needs one.<br>
   -- * Some example of use cases: expiring token, credential rotation, ...
   -- *
   -- * @see natsOptions_SetToken
   -- *
   -- * @param opts the pointer to the #natsOptions object.
   -- * @param tokenCb the tokenCb to use to generate a token to the server during connect.
   -- * @param closure a pointer to an user defined object (can be `NULL`). See
   -- * the #natsMsgHandler prototype.
   --

   function natsOptions_SetTokenHandler
     (opts    : access natsOptions;
      tokenCb : natsTokenHandler;
      closure : System.Address)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:3259
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsOptions_SetTokenHandler";

   --* \brief Indicate if the servers list should be randomized.
   -- *
   -- * If 'noRandomize' is true, then the list of server URLs is used in the order
   -- * provided by #natsOptions_SetURL() + #natsOptions_SetServers(). Otherwise, the
   -- * list is formed in a random order.
   -- *
   -- * @param opts the pointer to the #natsOptions object.
   -- * @param noRandomize if `true`, the list will be used as-is.
   --

   function natsOptions_SetNoRandomize
     (opts : access natsOptions; noRandomize : Extensions.bool)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:3272
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsOptions_SetNoRandomize";

   --* \brief Sets the (re)connect process timeout.
   -- *
   -- * This timeout, expressed in milliseconds, is used to interrupt a (re)connect
   -- * attempt to a `NATS Server`. This timeout is used both for the low level TCP
   -- * connect call, and for timing out the response from the server to the client's
   -- * initial `PING` protocol.
   -- *
   -- * @param opts the pointer to the #natsOptions object.
   -- * @param timeout the time, in milliseconds, allowed for an individual connect
   -- * (or reconnect) to complete.
   -- *
   --

   function natsOptions_SetTimeout
     (opts : access natsOptions; timeout : Interfaces.Integer_64)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:3287
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsOptions_SetTimeout";

   --* \brief Sets the name.
   -- *
   -- * This name is sent as part of the `CONNECT` protocol. There is no default name.
   -- *
   -- * @param opts the pointer to the #natsOptions object.
   -- * @param name the name to set.
   --

   function natsOptions_SetName
     (opts : access natsOptions; name : Interfaces.C.Strings.chars_ptr)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:3297
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsOptions_SetName";

   --* \brief Sets the secure mode.
   -- *
   -- * Indicates to the server if the client wants a secure (SSL/TLS) connection.
   -- *
   -- * The default is `false`.
   -- *
   -- * \warning Once this option is set and if this #natsOptions object is passed
   -- * to any #natsConnection_Connect call, and connections are still active,
   -- * any other modification of the options related to TLS/SSL will return
   -- * #NATS_ILLEGAL_STATE. You either need to create a new #natsOptions object
   -- * and reconfigure it from scratch, or wait for the last connection that uses
   -- * this #natsOptions object to be destroyed before altering the configuration.
   -- *
   -- * @param opts the pointer to the #natsOptions object.
   -- * @param secure `true` for a secure connection, `false` otherwise.
   --

   function natsOptions_SetSecure
     (opts : access natsOptions; secure : Extensions.bool)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:3316
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsOptions_SetSecure";

   --* \brief Performs TLS handshake first.
   -- *
   -- * By default, the server will first send an INFO protocol in plain text
   -- * to the client. After receiving this protocol, the client and server
   -- * initiate the TLS handshake.
   -- *
   -- * This option (and similar option exists in the server) changes this
   -- * behavior and requires the TLS handshake to be performed before the
   -- * INFO protocol is sent.
   -- *
   -- * If the server is configured to require the client to perform
   -- * the TLS handshake first, the client will fail to connect if
   -- * not setting this option. Conversely, if the client is configured
   -- * with this option but the server is not, the connection will fail.
   -- *
   -- * \warning See warning in #natsOptions_SetSecure.
   -- *
   -- * @param opts the pointer to the #natsOptions object.
   --

   function natsOptions_TLSHandshakeFirst
     (opts : access natsOptions)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:3338
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsOptions_TLSHandshakeFirst";

   --* \brief Allows concurrent TLS handshakes.
   -- *
   -- * When creating a #natsOptions object and configuring it with SSL
   -- * related options, an internal SSL context (`SSL_CTX`) is stored in
   -- * the #natsOptions object. If this #natsOptions object is passed to
   -- * multiple #natsConnection_Connect calls, the connections share this
   -- * same `SSL_CTX` object.
   -- *
   -- * Since those connections can connect (and reconnect) from different
   -- * threads, the SSL handshake process is normally protected by a mutex
   -- * that belongs to the shared #natsOptions object. It was historically
   -- * done this way because a data race is reported (in some cases) if
   -- * not the case, and since there was no warning to users that any
   -- * SSL verification callback that would be set would need to be
   -- * thread safe.
   -- *
   -- * If there is no SSL verification callback (or they are known to be
   -- * thread safe), this option can be used to let the library invoke
   -- * the SSL handshake without the aforementioned mutex. This can improve
   -- * performance since now multiple connections can happen concurrently
   -- * instead of being serialized.
   -- *
   -- * \warning The very first SSL handshake will be done under the protection
   -- * of the mutex, which means other connections (that share the same
   -- * #natsOptions object) will not be able to perform their SSL handshake
   -- * until the very first is complete. This is because of OpenSSL internal
   -- * initialization that is performed during the first handshake. Once that
   -- * is done, other SSL handshakes will be done concurrently.
   -- *
   -- * \note If each connection has its own configured #natsOptions, then there is
   -- * no concurrency issue and the SSL handshakes are already performed concurrently,
   -- * and therefore this option has no effect. Of course, if SSL verification
   -- * callback is passed to different #natsOptions objects, then the callback
   -- * has to be thread safe. Even without this option, the risk of data race
   -- * would have already existed.
   -- *
   -- * @param opts the pointer to the #natsOptions obbject.
   --

   function natsOptions_AllowConcurrentTLSHandshakes
     (opts : access natsOptions)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:3379
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsOptions_AllowConcurrentTLSHandshakes";

   --* \brief Loads the trusted CA certificates from a file.
   -- *
   -- * Loads the trusted CA certificates from a file.
   -- *
   -- * Note that the certificates are added to a SSL context for this #natsOptions
   -- * object at the time of this call, so possible errors while loading the
   -- * certificates will be reported now instead of when a connection is created.
   -- * You can get extra information by calling #nats_GetLastError.
   -- *
   -- * \warning See warning in #natsOptions_SetSecure.
   -- *
   -- * @param opts the pointer to the #natsOptions object.
   -- * @param fileName the file containing the CA certificates.
   -- *
   --

   function natsOptions_LoadCATrustedCertificates
     (opts : access natsOptions; fileName : Interfaces.C.Strings.chars_ptr)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:3397
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsOptions_LoadCATrustedCertificates";

   --* \brief Loads the trusted CA certificates from a directory.
   -- *
   -- * Loads the trusted CA certificates from a directory.
   -- *
   -- * Note that the certificates are added to a SSL context for this #natsOptions
   -- * object at the time of this call, so possible errors while loading the
   -- * certificates will be reported now instead of when a connection is created.
   -- * You can get extra information by calling #nats_GetLastError.
   -- *
   -- * \warning See warning in #natsOptions_SetSecure.
   -- *
   -- * @param opts the pointer to the #natsOptions object.
   -- * @param path the path containing the CA certificates.
   -- *
   --

   function natsOptions_LoadCATrustedCertificatesPath
     (opts : access natsOptions; path : Interfaces.C.Strings.chars_ptr)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:3415
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsOptions_LoadCATrustedCertificatesPath";

   --* \brief Sets the trusted CA certificates from memory.
   -- *
   -- * Similar to #natsOptions_LoadCATrustedCertificates expect that instead
   -- * of loading from file, this loads from the given memory location.
   -- *
   -- * If more than one certificate need to be provided, they need to be
   -- * concatenated. For instance:
   -- *
   -- * \code{.unparsed}
   -- * const char *certs =
   -- *    "-----BEGIN CERTIFICATE-----\n"
   -- *    "MIIGjzCCBHegAwIBAgIJAKT2W9SKY7o4MA0GCSqGSIb3DQEBCwUAMIGLMQswCQYD\n"
   -- *    (...)
   -- *    "-----END CERTIFICATE-----\n"
   -- *    "-----BEGIN CERTIFICATE-----\n"
   -- *    "MIIXyz...\n"
   -- *    (...)
   -- *    "-----END CERTIFICATE-----\n"
   -- * \endcode
   -- *
   -- * @see natsOptions_LoadCATrustedCertificates
   -- *
   -- * \warning See warning in #natsOptions_SetSecure.
   -- *
   -- * @param opts the pointer to the #natsOptions object.
   -- * @param certificates the string containing the concatenated CA certificates.
   --

   function natsOptions_SetCATrustedCertificates
     (opts : access natsOptions; certificates : Interfaces.C.Strings.chars_ptr)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:3445
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsOptions_SetCATrustedCertificates";

   --* \brief Loads the certificate chain from a file, using the given key.
   -- *
   -- * The certificates must be in PEM format and must be sorted starting with
   -- * the subject's certificate, followed by intermediate CA certificates if
   -- * applicable, and ending at the highest level (root) CA.
   -- *
   -- * The private key file format supported is also PEM.
   -- *
   -- * See #natsOptions_LoadCATrustedCertificates regarding error reports.
   -- *
   -- * \warning See warning in #natsOptions_SetSecure.
   -- *
   -- * @param opts the pointer to the #natsOptions object.
   -- * @param certsFileName the file containing the client certificates.
   -- * @param keyFileName the file containing the client private key.
   --

   function natsOptions_LoadCertificatesChain
     (opts          : access natsOptions;
      certsFileName : Interfaces.C.Strings.chars_ptr;
      keyFileName   : Interfaces.C.Strings.chars_ptr)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:3464
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsOptions_LoadCertificatesChain";

   --* \brief Loads the certificate chain and key from a file on every connection attempt.
   -- *
   -- * Similar to #natsOptions_LoadCertificatesChain expect that instead of loading
   -- * from file just once, the key and certificate is read on every connection attempt.
   -- * This is useful when the certificate is renewed and the application
   -- * needs to pick up the new certificate without restarting.
   -- *
   -- * @see natsOptions_LoadCertificatesChain
   -- *
   -- * \warning See warning in #natsOptions_SetSecure.
   -- *
   -- * @param opts the pointer to the #natsOptions object.
   -- * @param certsFileName the file containing the client certificates.
   -- * @param keyFileName the file containing the client private key.
   --

   function natsOptions_LoadCertificatesChainDynamic
     (opts          : access natsOptions;
      certsFileName : Interfaces.C.Strings.chars_ptr;
      keyFileName   : Interfaces.C.Strings.chars_ptr)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:3484
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsOptions_LoadCertificatesChainDynamic";

   --* \brief Sets the client certificate and key.
   -- *
   -- * Similar to #natsOptions_LoadCertificatesChain expect that instead
   -- * of loading from file, this loads from the given memory locations.
   -- *
   -- * @see natsOptions_LoadCertificatesChain
   -- *
   -- * \warning See warning in #natsOptions_SetSecure.
   -- *
   -- * @param opts the pointer to the #natsOptions object.
   -- * @param cert the memory location containing the client certificates.
   -- * @param key the memory location containing the client private key.
   --

   function natsOptions_SetCertificatesChain
     (opts : access natsOptions;
      cert : Interfaces.C.Strings.chars_ptr;
      key  : Interfaces.C.Strings.chars_ptr)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:3502
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsOptions_SetCertificatesChain";

   --* \brief Sets the list of available ciphers.
   -- *
   -- * \note This function does not impact TLSv1.3 ciphersuites.
   -- *
   -- * Sets the list of available ciphers.
   -- * Check https://www.openssl.org/docs/man1.1.1/man1/ciphers.html for the
   -- * proper syntax. Here is an example:
   -- *
   -- * > "-ALL:HIGH"
   -- *
   -- * See #natsOptions_LoadCATrustedCertificates regarding error reports.
   -- *
   -- * \warning See warning in #natsOptions_SetSecure.
   -- *
   -- * @param opts the pointer to the #natsOptions object.
   -- * @param ciphers the ciphers suite.
   --

   function natsOptions_SetCiphers
     (opts : access natsOptions; ciphers : Interfaces.C.Strings.chars_ptr)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:3524
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsOptions_SetCiphers";

   --* \brief Sets the list of available ciphers for TLSv1.3.
   -- *
   -- * Sets the list of available ciphers.
   -- * Check https://www.openssl.org/docs/man1.1.1/man3/SSL_CTX_set_ciphersuites.html for the
   -- * proper syntax. Here is an example:
   -- *
   -- * > "TLS_AES_256_GCM_SHA384:TLS_CHACHA20_POLY1305_SHA256:TLS_AES_128_GCM_SHA256"
   -- *
   -- * See #natsOptions_LoadCATrustedCertificates regarding error reports.
   -- *
   -- * \warning See warning in #natsOptions_SetSecure.
   -- *
   -- * @param opts the pointer to the #natsOptions object.
   -- * @param ciphers the ciphers suite.
   --

   function natsOptions_SetCipherSuites
     (opts : access natsOptions; ciphers : Interfaces.C.Strings.chars_ptr)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:3542
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsOptions_SetCipherSuites";

   --* \brief Sets the server certificate's expected hostname.
   -- *
   -- * If set, the library will check that the hostname in the server
   -- * certificate matches the given `hostname`. This will occur when a connection
   -- * is created, not at the time of this call.
   -- *
   -- * \warning See warning in #natsOptions_SetSecure.
   -- *
   -- * @param opts the pointer to the #natsOptions object.
   -- * @param hostname the expected server certificate hostname.
   --

   function natsOptions_SetExpectedHostname
     (opts : access natsOptions; hostname : Interfaces.C.Strings.chars_ptr)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:3556
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsOptions_SetExpectedHostname";

   --* \brief Switch server certificate verification.
   -- *
   -- * By default, the server certificate is verified. You can disable the verification
   -- * by passing <c>true</c> to this function.
   -- *
   -- * \note Setting this to true will clear SSL verification callback set via natsOptions_SetSSLVerificationCallback().
   -- *
   -- * \warning This is fine for tests but use with caution since this is not secure.
   -- *
   -- * \warning See warning in #natsOptions_SetSecure.
   -- *
   -- * @param opts the pointer to the #natsOptions object.
   -- * @param skip set it to <c>true</c> to disable - or skip - server certificate verification.
   --

   function natsOptions_SkipServerVerification
     (opts : access natsOptions; skip : Extensions.bool)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:3573
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsOptions_SkipServerVerification";

   --* \brief EXPERIMENTAL Sets the certificate validation callback.
   -- *
   -- * Sets a callback used to verify the SSL certificate.
   -- *
   -- * \note Setting a callback will enable SSL verification if disabled via
   -- * #natsOptions_SkipServerVerification.
   -- *
   -- * \warning See warning in #natsOptions_SetSecure.
   -- *
   -- * @param opts the pointer to the #natsOptions object.
   -- * @param callback the custom SSL verification handler to invoke.
   --

   function natsOptions_SetSSLVerificationCallback
     (opts : access natsOptions; callback : natsSSLVerifyCb)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:3588
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsOptions_SetSSLVerificationCallback";

   --* \brief Sets the verbose mode.
   -- *
   -- * Sets the verbose mode. If `true`, sends are echoed by the server with
   -- * an `OK` protocol message.
   -- *
   -- * The default is `false`.
   -- *
   -- * @param opts the pointer to the #natsOptions object.
   -- * @param verbose `true` for a verbose protocol, `false` otherwise.
   --

   function natsOptions_SetVerbose
     (opts : access natsOptions; verbose : Extensions.bool)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:3601
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsOptions_SetVerbose";

   --* \brief Sets the pedantic mode.
   -- *
   -- * Sets the pedantic mode. If `true` some extra checks will be performed
   -- * by the server.
   -- *
   -- * The default is `false`
   -- *
   -- * @param opts the pointer to the #natsOptions object.
   -- * @param pedantic `true` for a pedantic protocol, `false` otherwise.
   --

   function natsOptions_SetPedantic
     (opts : access natsOptions; pedantic : Extensions.bool)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:3614
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsOptions_SetPedantic";

   --* \brief Sets the ping interval.
   -- *
   -- * Interval, expressed in milliseconds, in which the client sends `PING`
   -- * protocols to the `NATS Server`.
   -- *
   -- * @param opts the pointer to the #natsOptions object.
   -- * @param interval the interval, in milliseconds, at which the connection
   -- * will send `PING` protocols to the server.
   --

   function natsOptions_SetPingInterval
     (opts : access natsOptions; interval : Interfaces.Integer_64)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:3626
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsOptions_SetPingInterval";

   --* \brief Sets the limit of outstanding `PING`s without corresponding `PONG`s.
   -- *
   -- * Specifies the maximum number of `PING`s without corresponding `PONG`s (which
   -- * should be received from the server) before closing the connection with
   -- * the #NATS_STALE_CONNECTION status. If reconnection is allowed, the client
   -- * library will try to reconnect.
   -- *
   -- * @param opts the pointer to the #natsOptions object.
   -- * @param maxPingsOut the maximum number of `PING`s without `PONG`s
   -- * (positive number).
   --

   function natsOptions_SetMaxPingsOut
     (opts : access natsOptions; maxPingsOut : int)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:3640
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsOptions_SetMaxPingsOut";

   --* \brief Indicates if the connection should abort on authentication error or not.
   -- *
   -- * If set to true, client opts out of the default connect behavior of aborting
   -- * subsequent reconnect attempts if server returns the same auth error twice
   -- * (regardless of reconnect policy).
   -- *
   -- * @param opts the pointer to the #natsOptions object.
   -- * @param ignore `true` if the connection should stay opened when receiving
   -- * authentication errors, `false` if it should close after two errors (default behavior).
   --

   function natsOptions_SetIgnoreAuthErrorAbort
     (opts : access natsOptions; ignore : Extensions.bool)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:3653
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsOptions_SetIgnoreAuthErrorAbort";

   --* \brief Sets the size of the internal read/write buffers.
   -- *
   -- * Sets the size, in bytes, of the internal read/write buffers used for
   -- * reading/writing data from a socket.
   -- * If not specified, or the value is 0, the library will use a default value,
   -- * currently set to 32KB.
   -- *
   -- * @param opts the pointer to the #natsOptions object.
   -- * @param ioBufSize the size, in bytes, of the internal buffer for read/write
   -- * operations.
   --

   function natsOptions_SetIOBufSize
     (opts : access natsOptions; ioBufSize : int)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:3667
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsOptions_SetIOBufSize";

   --* \brief Indicates if the connection will be allowed to reconnect.
   -- *
   -- * Specifies whether or not the client library should try to reconnect when
   -- * losing the connection to the `NATS Server`.
   -- *
   -- * The default is `true`.
   -- *
   -- * @param opts the pointer to the #natsOptions object.
   -- * @param allow `true` if the connection is allowed to reconnect, `false`
   -- * otherwise.
   --

   function natsOptions_SetAllowReconnect
     (opts : access natsOptions; allow : Extensions.bool)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:3681
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsOptions_SetAllowReconnect";

   --* \brief Controls whether a generic server protocol error triggers a reconnect
   -- *  instead of permanently closing the connection.
   -- *
   -- * When a `NATS Server` sends a generic `-ERR` on an established connection —
   -- * for example `'Maximum Connections Exceeded'` when the server's connection
   -- * limit is briefly hit — the default behaviour is to call the closed callback
   -- * and stop all reconnect attempts, regardless of
   -- * #natsOptions_SetAllowReconnect() or #natsOptions_SetMaxReconnect() settings.
   -- *
   -- * Setting this option to `true` changes that behaviour: the library treats
   -- * such errors the same as a dropped connection and routes them through the
   -- * normal reconnect path. The disconnected callback fires and the library
   -- * attempts to reconnect according to the configured reconnect settings (see
   -- * #natsOptions_SetMaxReconnect() and #natsOptions_SetReconnectWait()). With
   -- * `maxReconnect` set to `-1` (unlimited retries) this means the client will
   -- * keep retrying indefinitely until the server becomes reachable again.
   -- *
   -- * \note This option only affects generic `-ERR` messages that are not
   -- * otherwise handled. `'Stale Connection'` already triggers a reconnect
   -- * unconditionally; authorization errors and permissions violations cause
   -- * an immediate close regardless of this setting.
   -- *
   -- * \note The default is `false`, preserving the original behaviour so that
   -- * existing users are unaffected.
   -- *
   -- * @param opts the pointer to the #natsOptions object.
   -- * @param reconnect `true` to reconnect on generic protocol errors,
   -- * `false` (default) to permanently close the connection.
   -- *
   -- * @see natsOptions_SetAllowReconnect()
   -- * @see natsOptions_SetMaxReconnect()
   --

   function natsOptions_SetReconnectOnProtocolError
     (opts : access natsOptions; reconnect : Extensions.bool)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:3716
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsOptions_SetReconnectOnProtocolError";

   --* \brief Sets the maximum number of reconnect attempts.
   -- *
   -- * Specifies the maximum number of reconnect attempts.
   -- *
   -- * @param opts the pointer to the #natsOptions object.
   -- * @param maxReconnect the maximum number of reconnects (positive number).
   --

   function natsOptions_SetMaxReconnect
     (opts : access natsOptions; maxReconnect : int)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:3726
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsOptions_SetMaxReconnect";

   --* \brief Sets the time between reconnect attempts.
   -- *
   -- * Specifies how long to wait between two reconnect attempts from the same
   -- * server. This means that if you have a list with S1,S2 and are currently
   -- * connected to S1, and get disconnected, the library will immediately
   -- * attempt to connect to S2. If this fails, it will go back to S1, and this
   -- * time will wait for `reconnectWait` milliseconds since the last attempt
   -- * to connect to S1.
   -- *
   -- * @param opts the pointer to the #natsOptions object.
   -- * @param reconnectWait the time, in milliseconds, to wait between attempts
   -- * to reconnect to the same server.
   --

   function natsOptions_SetReconnectWait
     (opts : access natsOptions; reconnectWait : Interfaces.Integer_64)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:3742
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsOptions_SetReconnectWait";

   --* \brief Set the upper bound of a random delay added to reconnect wait.
   -- *
   -- * After a disconnect, the library will try to reconnect to any server URLs
   -- * in its list (the URLs are either provided by the user or discovered through
   -- * gossip protocol).
   -- *
   -- * After the library failed to reconnect to every server in the list, it
   -- * will wait for `reconnectWait` as specified with #natsOptions_SetReconnectWait().
   -- * This option adds some random jitter to the reconnect wait delay.
   -- *
   -- * This will help minimize the thundering herd phenomenon. For instance, suppose
   -- * a server has 1000 connections, all were created at different times, but
   -- * have the same reconnect wait option. If this server suddenly stops, then all
   -- * connections will detect the failure and initiate a reconnect at the same time.
   -- * The issue is even greater when those connections are TLS because of the added
   -- * cost of the TLS handshake.
   -- *
   -- * @see natsOptions_SetReconnectWait()
   -- *
   -- * @param opts the pointer to the #natsOptions object.
   -- * @param jitter the jitter in milliseconds for non TLS connections.
   -- * @param jitterTLS the jitter in milliseconds for TLS connections.
   --

   function natsOptions_SetReconnectJitter
     (opts      : access natsOptions;
      jitter    : Interfaces.Integer_64;
      jitterTLS : Interfaces.Integer_64)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:3768
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsOptions_SetReconnectJitter";

   --* \brief Sets the handler to invoke when the library needs to wait before the next reconnect attempts.
   -- *
   -- * This callback is invoked after the library tried every URL in the server list
   -- * and failed to reconnect. It passes to the user the current number of attempts.
   -- * This function shall return the amount of time the library will sleep before attempting
   -- * to reconnect again.
   -- *
   -- * It is strongly recommended that this value contains some jitter to prevent all
   -- * connections to attempt reconnecting at the same time.
   -- *
   -- * \note When using this approach, the reconnect wait as specified by #natsOptions_SetReconnectWait()
   -- * is ignored.
   -- *
   -- * @param opts the pointer to the #natsOptions object.
   -- * @param cb the custom reconnect delay handler to invoke.
   -- * @param closure a pointer to an user defined object (can be `NULL`). See
   -- * the #natsCustomReconnectDelayHandler prototype.
   --

   function natsOptions_SetCustomReconnectDelay
     (opts    : access natsOptions;
      cb      : natsCustomReconnectDelayHandler;
      closure : System.Address)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:3789
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsOptions_SetCustomReconnectDelay";

   --* \brief Sets the size of the backing buffer used during reconnect.
   -- *
   -- * Sets the size, in bytes, of the backing buffer holding published data
   -- * while the library is reconnecting. Once this buffer has been exhausted,
   -- * publish operations will return the #NATS_INSUFFICIENT_BUFFER error.
   -- * If not specified, or the value is 0, the library will use a default value,
   -- * currently set to 8MB.
   -- *
   -- * @param opts the pointer to the #natsOptions object.
   -- * @param reconnectBufSize the size, in bytes, of the backing buffer for
   -- * write operations during a reconnect.
   --

   function natsOptions_SetReconnectBufSize
     (opts : access natsOptions; reconnectBufSize : int)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:3806
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsOptions_SetReconnectBufSize";

   --* \brief Sets the maximum number of pending messages per subscription.
   -- *
   -- * Specifies the maximum number of inbound messages that can be buffered in the
   -- * library, for each subscription, before inbound messages are dropped and
   -- * #NATS_SLOW_CONSUMER status is reported to the #natsErrHandler callback (if
   -- * one has been set).
   -- *
   -- * @see natsOptions_SetErrorHandler()
   -- *
   -- * @param opts the pointer to the #natsOptions object.
   -- * @param maxPending the number of messages allowed to be buffered by the
   -- * library before triggering a slow consumer scenario.
   --

   function natsOptions_SetMaxPendingMsgs
     (opts : access natsOptions; maxPending : int)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:3822
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsOptions_SetMaxPendingMsgs";

   --* \brief Sets the maximum number of pending bytes per subscription.
   -- *
   -- * Specifies the maximum number of inbound bytes that can be buffered in the
   -- * library, for each subscription, before inbound messages are dropped and
   -- * #NATS_SLOW_CONSUMER status is reported to the #natsErrHandler callback (if
   -- * one has been set).
   -- *
   -- * @see natsOptions_SetErrorHandler()
   -- *
   -- * @param opts the pointer to the #natsOptions object.
   -- * @param maxPending the number of bytes allowed to be buffered by the
   -- * library before triggering a slow consumer scenario.
   --

   function natsOptions_SetMaxPendingBytes
     (opts : access natsOptions; maxPending : Interfaces.Integer_64)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:3838
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsOptions_SetMaxPendingBytes";

   --* \brief Sets the proxy connection handler.
   -- *
   -- * Specifies the callback to invoke for proxy connection returning the socket to use.
   -- *
   -- * @see natsProxyConnHandler
   -- *
   -- * @param opts the pointer to the #natsOptions object.
   -- * @param proxyConnHandler the proxy connection handler callback.
   -- * @param closure a pointer to an user object that will be passed to
   -- * the callback. `closure` can be `NULL`.
   --

   function natsOptions_SetProxyConnHandler
     (opts             : access natsOptions;
      proxyConnHandler : natsProxyConnHandler;
      closure          : System.Address)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:3852
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsOptions_SetProxyConnHandler";

   --* \brief Sets the error handler for asynchronous events.
   -- *
   -- * Specifies the callback to invoke when an asynchronous error
   -- * occurs. This is used by applications having only asynchronous
   -- * subscriptions that would not know otherwise that a problem with the
   -- * connection occurred.
   -- *
   -- * @see natsErrHandler
   -- *
   -- * @param opts the pointer to the #natsOptions object.
   -- * @param errHandler the error handler callback.
   -- * @param closure a pointer to an user object that will be passed to
   -- * the callback. `closure` can be `NULL`.
   --

   function natsOptions_SetErrorHandler
     (opts       : access natsOptions;
      errHandler : natsErrHandler;
      closure    : System.Address)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:3870
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsOptions_SetErrorHandler";

   --* \brief Sets the callback to be invoked when a connection to a server
   -- *         is permanently lost.
   -- *
   -- * Specifies the callback to invoke when a connection is terminally closed,
   -- * that is, after all reconnect attempts have failed (when reconnection is
   -- * allowed).
   -- *
   -- * @param opts the pointer to the #natsOptions object.
   -- * @param closedCb the callback to be invoked when the connection is closed.
   -- * @param closure a pointer to an user object that will be passed to
   -- * the callback. `closure` can be `NULL`.
   --

   function natsOptions_SetClosedCB
     (opts     : access natsOptions;
      closedCb : natsConnectionHandler;
      closure  : System.Address)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:3886
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsOptions_SetClosedCB";

   --* \brief Sets the callback to be invoked when the connection to a server is
   -- *         lost.
   -- *
   -- * Specifies the callback to invoke when a connection to the `NATS Server`
   -- * is lost.
   -- *
   -- * \warning Invocation of this callback is asynchronous, which means that
   -- * the state of the connection may have changed when this callback is
   -- * invoked.
   -- *
   -- * @param opts the pointer to the #natsOptions object.
   -- * @param disconnectedCb the callback to be invoked when a connection to
   -- * a server is lost
   -- * @param closure a pointer to an user object that will be passed to
   -- * the callback. `closure` can be `NULL`.
   --

   function natsOptions_SetDisconnectedCB
     (opts           : access natsOptions;
      disconnectedCb : natsConnectionHandler;
      closure        : System.Address)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:3906
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsOptions_SetDisconnectedCB";

   --* \brief Sets the callback to be invoked when the connection has reconnected.
   -- *
   -- * Specifies the callback to invoke when the client library has successfully
   -- * reconnected to a `NATS Server`.
   -- *
   -- * \warning Invocation of this callback is asynchronous, which means that
   -- * the state of the connection may have changed when this callback is
   -- * invoked.
   -- *
   -- * @param opts the pointer to the #natsOptions object.
   -- * @param reconnectedCb the callback to be invoked when the connection to
   -- * a server has been re-established.
   -- * @param closure a pointer to an user object that will be passed to
   -- * the callback. `closure` can be `NULL`.
   --

   function natsOptions_SetReconnectedCB
     (opts          : access natsOptions;
      reconnectedCb : natsConnectionHandler;
      closure       : System.Address)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:3926
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsOptions_SetReconnectedCB";

   --* \brief Sets the callback to be invoked when new servers are discovered.
   -- *
   -- * Specifies the callback to invoke when the client library has been notified
   -- * of one or more new `NATS Servers`.
   -- *
   -- * \warning Invocation of this callback is asynchronous, which means that
   -- * the state may have changed when this callback is invoked.
   -- *
   -- * @param opts the pointer to the #natsOptions object.
   -- * @param discoveredServersCb the callback to be invoked when new servers
   -- * have been discovered.
   -- * @param closure a pointer to an user object that will be passed to
   -- * the callback. `closure` can be `NULL`.
   --

   function natsOptions_SetDiscoveredServersCB
     (opts                : access natsOptions;
      discoveredServersCb : natsConnectionHandler;
      closure             : System.Address)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:3945
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsOptions_SetDiscoveredServersCB";

   --* \brief Sets if the library should ignore or not discovered servers.
   -- *
   -- * By default, when a server joins a cluster, a client is notified
   -- * of the new URL and added to the list so it can be used in case
   -- * of a reconnect.
   -- *
   -- * The servers can be configured to disable this gossip, however, if
   -- * not done at the servers level, this option allows the discovered
   -- * servers to be ignored.
   -- *
   -- * @param opts the pointer to the #natsOptions object.
   -- * @param ignore if discovered server should be ignored or not.
   --

   function natsOptions_SetIgnoreDiscoveredServers
     (opts : access natsOptions; ignore : Extensions.bool)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:3963
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsOptions_SetIgnoreDiscoveredServers";

   --* \brief Sets the callback to be invoked when server enters lame duck mode.
   -- *
   -- * Specifies the callback to invoke when the server notifies
   -- * the connection that it entered lame duck mode, that is, going to
   -- * gradually disconnect all its connections before shutting down. This is
   -- * often used in deployments when upgrading NATS Servers.
   -- *
   -- * \warning Invocation of this callback is asynchronous, which means that
   -- * the state may have changed when this callback is invoked.
   -- *
   -- * @param opts the pointer to the #natsOptions object.
   -- * @param lameDuckCb the callback to be invoked when server enters
   -- * lame duck mode.
   -- * @param closure a pointer to an user object that will be passed to
   -- * the callback. `closure` can be `NULL`.
   --

   function natsOptions_SetLameDuckModeCB
     (opts       : access natsOptions;
      lameDuckCb : natsConnectionHandler;
      closure    : System.Address)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:3982
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsOptions_SetLameDuckModeCB";

   --* \brief Sets the external event loop and associated callbacks.
   -- *
   -- * If you want to use an external event loop, the `NATS` library will not
   -- * create a thread to read data from the socket, and will not directly write
   -- * data to the socket. Instead, the library will invoke those callbacks
   -- * for various events.
   -- *
   -- * @param opts the pointer to the #natsOptions object.
   -- * @param loop the `void*` pointer to the external event loop.
   -- * @param attachCb the callback invoked after the connection is connected,
   -- * or reconnected.
   -- * @param readCb the callback invoked when the event library should start or
   -- * stop polling for read events.
   -- * @param writeCb the callback invoked when the event library should start or
   -- * stop polling for write events.
   -- * @param detachCb the callback invoked when a connection is closed.
   --

   function natsOptions_SetEventLoop
     (opts     : access natsOptions;
      c_loop   : System.Address;
      attachCb : natsEvLoop_Attach;
      readCb   : natsEvLoop_ReadAddRemove;
      writeCb  : natsEvLoop_WriteAddRemove;
      detachCb : natsEvLoop_Detach)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:4004
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsOptions_SetEventLoop";

   --* \brief Switch on/off the use of a central message delivery thread pool.
   -- *
   -- * Normally, each asynchronous subscriber that is created has its own
   -- * message delivery thread. The advantage is that it reduces lock
   -- * contentions, therefore improving performance.<br>
   -- * However, if an application creates many subscribers, this is not scaling
   -- * well since the process would use too many threads.
   -- *
   -- * When a connection is created from a `nats_Options` that has enabled
   -- * global message delivery, asynchronous subscribers from this connection
   -- * will use a shared thread pool responsible for message delivery.
   -- *
   -- * \note The message order per subscription is still guaranteed.
   -- *
   -- * @see nats_SetMessageDeliveryPoolSize()
   -- * @see \ref envVariablesGroup
   -- *
   -- * @param opts the pointer to the #natsOptions object.
   -- * @param global if `true`, uses the global message delivery thread pool,
   -- * otherwise, each asynchronous subscriber will create their own message
   -- * delivery thread.
   --

   function natsOptions_UseGlobalMessageDelivery
     (opts : access natsOptions; global : Extensions.bool)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:4034
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsOptions_UseGlobalMessageDelivery";

   --* \brief Dictates the order in which host name are resolved during connect.
   -- *
   -- * The library would previously favor IPv6 addresses during the connect process.
   -- * <br>
   -- * You can now change the order, or even exclude a family of addresses, using
   -- * this option. Here is the list of possible values:
   -- * <br>
   -- * Value | Meaning
   -- * ------|--------
   -- * 46 | try IPv4 first, if it fails try IPv6
   -- * 64 | try IPv6 first, if it fails try IPv4
   -- * 4 | use only IPv4
   -- * 6 | use only IPv6
   -- * 0 | any family, no specific order
   -- *
   -- * \note If this option is not set, or you specify `0` for the order, the
   -- * library will use the first IP (based on the DNS configuration) for which
   -- * a successful connection can be made.
   -- *
   -- * @param opts the pointer to the #natsOptions object.
   -- * @param order a string representing the order for the IP resolution.
   --

   function natsOptions_IPResolutionOrder
     (opts : access natsOptions; order : int)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:4059
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsOptions_IPResolutionOrder";

   --* \brief Sets if Publish calls should send data right away.
   -- *
   -- * For throughput performance, the client library tries by default to buffer
   -- * as much data as possible before sending it over TCP.
   -- *
   -- * Setting this option to `true` will make Publish calls send the
   -- * data right away, reducing latency, but also throughput.
   -- *
   -- * A good use-case would be a connection used to solely send replies.
   -- * Imagine, a requestor sending a request, waiting for the reply before
   -- * sending the next request.<br>
   -- * The replier application will send only one reply at a time (since
   -- * it will not receive the next request until the requestor receives
   -- * the reply).<br>
   -- * In such case, it makes sense for the reply to be sent right away.
   -- *
   -- * The alternative would be to call #natsConnection_Flush(),
   -- * but this call requires a round-trip with the server, which is less
   -- * efficient than using this option. Setting the flusher wait to `0`
   -- * (see #natsOptions_SetFlusherWaitMicros()) avoids the round-trip too,
   -- * but the data is still handed to the flusher thread, so each publish
   -- * costs a thread wake-up before it reaches the socket. With this option
   -- * the publishing thread writes the data itself.
   -- *
   -- * Note that the Request() call already automatically sends the request
   -- * as fast as possible, there is no need to set an option for that.
   -- *
   -- * @param opts the pointer to the #natsOptions object.
   -- * @param sendAsap a boolean indicating if published data should be
   -- * sent right away or be buffered.
   --

   function natsOptions_SetSendAsap
     (opts : access natsOptions; sendAsap : Extensions.bool)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:4093
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsOptions_SetSendAsap";

   --* \brief Sets the maximum time the flusher thread waits to accumulate data.
   -- *
   -- * When data is published, the library buffers it and signals a flusher
   -- * thread that writes it to the socket. When writes are frequent, the
   -- * flusher waits a little before flushing so that more data can be
   -- * accumulated and sent in fewer system calls, improving throughput of
   -- * small messages at the expense of latency.
   -- *
   -- * This option controls the maximum duration of that wait, expressed
   -- * in **microseconds** (unlike other time-based options, which are
   -- * expressed in milliseconds). The default is 1000 (1 millisecond).
   -- *
   -- * The wait only applies when the connection is busy: writes continue to
   -- * come in after the flusher is signaled, and a
   -- * flush occurred within the last `flusherWaitUs` microseconds. A lone
   -- * pending write is always flushed right away, so sparse traffic and a
   -- * single synchronous request/reply loop do not pay the
   -- * accumulation delay.
   -- *
   -- * Setting this option to `0` makes the flusher flush as soon as it is
   -- * signaled, regardless of activity, which minimizes latency in all
   -- * cases, but can significantly reduce the maximum throughput of small
   -- * messages published from a tight loop (more system calls, each writing
   -- * less data). The default adaptive behavior provides the same latency
   -- * benefit for sparse and request/reply style traffic without that
   -- * throughput cost, so `0` is rarely needed.
   -- *
   -- * \note This option has no effect if #natsOptions_SetSendAsap is set to
   -- * `true`, since in that case the flusher thread is not used.
   -- *
   -- * \note The value that yields the highest throughput depends on the
   -- * machine, the message size and the publishing pattern - in our
   -- * benchmarks the best value moved between 250 and 1000 microseconds
   -- * across different hosts. Applications that need both maximum throughput
   -- * and minimal latency should benchmark their own workload rather
   -- * than assume the default is optimal.
   -- *
   -- * \warning On Windows, waits have millisecond granularity: positive values
   -- * are rounded up to the nearest millisecond, so any value between `1` and
   -- * `1000` behaves like `1000` - tuning below 1 millisecond has no effect on
   -- * Windows. A value of `0` fully applies on all platforms.
   -- *
   -- * @param opts the pointer to the #natsOptions object.
   -- * @param flusherWaitUs the maximum accumulation wait, in microseconds.
   -- * Must be `>= 0`.
   --

   function natsOptions_SetFlusherWaitMicros
     (opts : access natsOptions; flusherWaitUs : Interfaces.Integer_64)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:4142
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsOptions_SetFlusherWaitMicros";

   --* \brief Switches the use of old style requests.
   -- *
   -- * Setting `useOldStyle` to `true` forces the request calls to use the original
   -- * behavior, which is to create a new inbox, a new subscription on that inbox
   -- * and set auto-unsubscribe to 1.
   -- *
   -- * @param opts the pointer to the #natsOptions object.
   -- * @param useOldStyle a boolean indicating if old request style should be used.
   --

   function natsOptions_UseOldRequestStyle
     (opts : access natsOptions; useOldStyle : Extensions.bool)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:4154
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsOptions_UseOldRequestStyle";

   --* \brief Fails pending requests on disconnect event.
   -- *
   -- * If this option is enabled, all pending #natsConnection_Request() family
   -- * calls will fail with the #NATS_CONNECTION_DISCONNECTED status.
   -- *
   -- * \note This does not apply to requests from connections that use the
   -- * old style requests.
   -- *
   -- * @see natsOptions_UseOldRequestStyle
   -- *
   -- * @param opts the pointer to the #natsOptions object.
   -- * @param failRequests a boolean indicating if pending requests should fail
   -- * when a disconnect event occurs.
   --

   function natsOptions_SetFailRequestsOnDisconnect
     (opts : access natsOptions; failRequests : Extensions.bool)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:4171
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsOptions_SetFailRequestsOnDisconnect";

   --* \brief Sets if connection receives its own messages.
   -- *
   -- * This configures whether the server will echo back messages
   -- * that are sent on this connection if there is also matching subscriptions.
   -- *
   -- * Set this to `true` to prevent the server from sending back messages
   -- * produced by this connection. The default is false, that is, messages
   -- * originating from this connection will be sent by the server if the
   -- * connection has matching subscriptions.
   -- *
   -- * \note This is supported on servers >= version 1.2.0. Calling
   -- * #natsConnection_Connect() with the option set to `true` to server below
   -- * this version will return the `NATS_NO_SERVER_SUPPORT` error.
   -- *
   -- * @param opts the pointer to the #natsOptions object.
   -- * @param noEcho a boolean indicating if sent messages can be delivered back
   -- * to this connection or not.
   --

   function natsOptions_SetNoEcho
     (opts : access natsOptions; noEcho : Extensions.bool)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:4192
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsOptions_SetNoEcho";

   --* \brief Indicates if initial connect failure should be retried or not.
   -- *
   -- * By default, #natsConnection_Connect() attempts to connect to a server
   -- * specified in provided list of servers. If it cannot connect and the list has been
   -- * fully tried, the function returns an error.
   -- *
   -- * This option is used to changed this default behavior.
   -- *
   -- * If `retry` is set to `true` and connection cannot be established right away, the
   -- * library will attempt to connect based on the reconnect attempts
   -- * and delay settings.
   -- *
   -- * \note The connect retry logic uses reconnect settings even if #natsOptions_SetAllowReconnect()
   -- * has been set to false. In other words, a failed connect may be retried even though
   -- * a reconnect will not be allowed should the connection to the server be lost
   -- * after initial connect.
   -- *
   -- * The behavior will then depend on the value of the `connectedCb` parameter:
   -- *
   -- * * If `NULL`, then the call blocks until it can connect
   -- * or exhausts the reconnect attempts.
   -- *
   -- * * If not `NULL`, and no connection can be immediately
   -- * established, the #natsConnection_Connect() calls returns #NATS_NOT_YET_CONNECTED
   -- * to indicate that no connection is currently established, but will
   -- * try asynchronously to connect using the reconnect attempts/delay settings. If
   -- * the connection is later established, the specified callback will be
   -- * invoked. If no connection can be made and the retry attempts are exhausted,
   -- * the callback registered with #natsOptions_SetClosedCB(), if any, will be
   -- * invoked.
   -- *
   -- * \note If #natsConnection_Connect() returns `NATS_OK` (that is, a connection to
   -- * a `NATS Server` was established in that call), then the `connectedCb` callback
   -- * will not be invoked.
   -- *
   -- * If `retry` is set to false, #natsConnection_Connect() behaves as originally
   -- * designed, that is, returns an error and no connection object if failing to connect
   -- * to any server in the list.
   -- *
   -- * \note The `connectedCb` parameter is ignored and set to `NULL` in the options object
   -- * when `retry` is set to `false`.
   -- *
   -- * @see natsOptions_SetMaxReconnect()
   -- * @see natsOptions_SetReconnectWait()
   -- * @see natsOptions_SetClosedCB()
   -- *
   -- * @param opts the pointer to the #natsOptions object.
   -- * @param retry a boolean indicating if a failed connect should be retried.
   -- * @param connectedCb if `retry` is true and this is not `NULL`, then the
   -- * connect may be asynchronous and this callback will be invoked if the connect
   -- * succeeds.
   -- * @param closure a pointer to an user object that will be passed to the callback. `closure` can be `NULL`.
   --

   function natsOptions_SetRetryOnFailedConnect
     (opts        : access natsOptions;
      retry       : Extensions.bool;
      connectedCb : natsConnectionHandler;
      closure     : System.Address)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:4248
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsOptions_SetRetryOnFailedConnect";

   --* \brief Sets the callbacks to fetch user JWT and sign server's nonce.
   -- *
   -- * Any time the library creates a TCP connection to the server, the server
   -- * in response sends an `INFO` protocol. That `INFO` protocol, for NATS Server
   -- * at v2.0.0+, may include a `nonce` for the client to sign.
   -- *
   -- * If this option is set, the library will invoke the two handlers to fetch
   -- * the user JWT and sign the server's nonce.
   -- *
   -- * This is an option that will be used only by users that are able to
   -- * sign using Ed25519 (public-key signature system). Most users will probably
   -- * prefer the user of #natsOptions_SetUserCredentialsFromFiles().
   -- *
   -- * \note natsOptions_SetUserCredentialsCallbacks() and natsOptions_SetNKey()
   -- * are mutually exclusive. Calling this function will remove the NKey and
   -- * replace the signature handler, that was set with natsOptions_SetNKey(),
   -- * with this one.
   -- *
   -- * @see natsUserJWTHandler
   -- * @see natsSignatureHandler
   -- * @see natsOptions_SetUserCredentialsFromFiles()
   -- *
   -- * @param opts the pointer to the #natsOptions object.
   -- * @param ujwtCB the callback to invoke to fetch the user JWT.
   -- * @param ujwtClosure the closure that will be passed to the `ujwtCB` callback.
   -- * @param sigCB the callback to invoke to sign the server nonce.
   -- * @param sigClosure the closure that will be passed to the `sigCB` callback.
   --

   function natsOptions_SetUserCredentialsCallbacks
     (opts        : access natsOptions;
      ujwtCB      : natsUserJWTHandler;
      ujwtClosure : System.Address;
      sigCB       : natsSignatureHandler;
      sigClosure  : System.Address)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:4280
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsOptions_SetUserCredentialsCallbacks";

   --* \brief Sets the file(s) to use to fetch user JWT and seed required to sign nonce.
   -- *
   -- * This is a convenient option that specifies the files(s) to use to fetch
   -- * the user JWT and the user seed to be used to sign the server's nonce.
   -- *
   -- * The `userOrChainedFile` contains the user JWT token and possibly the user
   -- * NKey seed. Note the format of this file:
   -- *
   -- * \code{.unparsed}
   -- * -----BEGIN NATS USER JWT-----
   -- * ...an user JWT token...
   -- * ------END NATS USER JWT------
   -- *
   -- * ************************* IMPORTANT *************************
   -- * NKEY Seed printed below can be used to sign and prove identity.
   -- * NKEYs are sensitive and should be treated as secrets.
   -- *
   -- * -----BEGIN USER NKEY SEED-----
   -- * SU...
   -- * ------END USER NKEY SEED------
   -- * \endcode
   -- *
   -- * The `---BEGIN NATS USER JWT---` header is used to detect where the user
   -- * JWT is in this file.
   -- *
   -- * If the file does not contain the user NKey seed, then the `seedFile` file
   -- * name must be specified and must contain the user NKey seed.
   -- *
   -- * \note natsOptions_SetUserCredentialsFromFiles() and natsOptions_SetNKey()
   -- * are mutually exclusive. Calling this function will remove the NKey and
   -- * replace the signature handler, that was set with natsOptions_SetNKey(),
   -- * with an internal one that will handle the signature.
   -- *
   -- * @param opts the pointer to the #natsOptions object.
   -- * @param userOrChainedFile the name of the file containing the user JWT and
   -- * possibly the user NKey seed.
   -- * @param seedFile the name of the file containing the user NKey seed.
   --

   function natsOptions_SetUserCredentialsFromFiles
     (opts              : access natsOptions;
      userOrChainedFile : Interfaces.C.Strings.chars_ptr;
      seedFile          : Interfaces.C.Strings.chars_ptr)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:4325
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsOptions_SetUserCredentialsFromFiles";

   --* \brief Sets JWT handler and handler to sign nonce that uses seed.
   -- *
   -- * This function acts similarly to natsOptions_SetUserCredentialsFromFiles() but reads from memory instead
   -- * from a file. Also it assumes that `jwtAndSeedContent` contains both the JWT and NKey seed.
   -- *
   -- * As for the format, see natsOptions_SetUserCredentialsFromFiles() documentation.
   -- *
   -- * @see natsOptions_SetUserCredentialsFromFiles()
   -- *
   -- * @param opts the pointer to the #natsOptions object.
   -- * @param jwtAndSeedContent string containing user JWT and user NKey seed.
   --

   function natsOptions_SetUserCredentialsFromMemory
     (opts              : access natsOptions;
      jwtAndSeedContent : Interfaces.C.Strings.chars_ptr)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:4342
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsOptions_SetUserCredentialsFromMemory";

   --* \brief Sets the NKey public key and signature callback.
   -- *
   -- * Any time the library creates a TCP connection to the server, the server
   -- * in response sends an `INFO` protocol. That `INFO` protocol, for NATS Server
   -- * at v2.0.0+, may include a `nonce` for the client to sign.
   -- *
   -- * If this option is set, the library will add the NKey public key `pubKey`
   -- * to the `CONNECT` protocol along with the server's nonce signature resulting
   -- * from the invocation of the signature handler `sigCB`.
   -- *
   -- * \note natsOptions_SetNKey() and natsOptions_SetUserCredentialsCallbacks()
   -- * or natsOptions_SetUserCredentialsFromFiles() are mutually exclusive.
   -- * Calling this function will remove the user JWT callback and replace the
   -- * signature handler, that was set with one of the user credentials options,
   -- * with this one.
   -- *
   -- * @see natsSignatureHandler
   -- *
   -- * @param opts the pointer to the #natsOptions object.
   -- * @param pubKey the user NKey public key.
   -- * @param sigCB the callback to invoke to sign the server nonce.
   -- * @param sigClosure the closure that will be passed to the `sigCB` callback.
   --

   function natsOptions_SetNKey
     (opts       : access natsOptions;
      pubKey     : Interfaces.C.Strings.chars_ptr;
      sigCB      : natsSignatureHandler;
      sigClosure : System.Address)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:4369
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsOptions_SetNKey";

   --* \brief Sets the NKey public key and its seed file.
   -- *
   -- * Any time the library creates a TCP connection to the server, the server
   -- * in response sends an `INFO` protocol. That `INFO` protocol, for NATS Server
   -- * at v2.0.0+, may include a `nonce` for the client to sign.
   -- *
   -- * If this option is set, the library will add the NKey public key `pubKey`
   -- * to the `CONNECT` protocol along with the server's nonce signature signed
   -- * using the private key from the provided seed file. The library takes care
   -- * of clearing the memory holding the private key read from the file as soon
   -- * as it is no longer needed.
   -- *
   -- * \note natsOptions_SetNKeyFromSeed() and natsOptions_SetUserCredentialsCallbacks()
   -- * or natsOptions_SetUserCredentialsFromFiles() are mutually exclusive.
   -- * Calling this function will remove the user JWT callback and replace the
   -- * signature handler, that was set with one of the user credentials options,
   -- * with this one.
   -- *
   -- * @see natsSignatureHandler
   -- *
   -- * @param opts the pointer to the #natsOptions object.
   -- * @param pubKey the user NKey public key.
   -- * @param seedFile the name of the file containing the user NKey seed.
   --

   function natsOptions_SetNKeyFromSeed
     (opts     : access natsOptions;
      pubKey   : Interfaces.C.Strings.chars_ptr;
      seedFile : Interfaces.C.Strings.chars_ptr)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:4399
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsOptions_SetNKeyFromSeed";

   --* \brief Sets the write deadline.
   -- *
   -- * If this is set, the socket is set to non-blocking mode and
   -- * write will have a deadline set. If the deadline is reached,
   -- * the write call will return an error which will translate
   -- * to publish calls, or any library call trying to send data
   -- * to the server, to possibly fail.
   -- *
   -- * @param opts the pointer to the #natsOptions object.
   -- * @param deadline the write deadline expressed in milliseconds.
   -- * If set to 0, it means that there is no deadline and socket
   -- * is in blocking mode.
   --

   function natsOptions_SetWriteDeadline
     (opts : access natsOptions; deadline : Interfaces.Integer_64)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:4417
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsOptions_SetWriteDeadline";

   --* \brief Enable/Disable the "no responders" feature.
   -- *
   -- * By default, when a connection to a NATS Server v2.2.0+ is made,
   -- * the library signals to the server that it supports the "no responders"
   -- * feature, which means that if a request is made, and there are
   -- * no subscriptions on the request subject (no responders), then
   -- * the server sends back an empty message with the header "Status"
   -- * and value "503". The request APIs capture this message and
   -- * instead return a #NATS_NO_RESPONDERS status, instead of waiting
   -- * for the timeout to occur and return #NATS_TIMEOUT.
   -- *
   -- * In case where users set up their own asynchronous subscription
   -- * on the reply subject and publish the request with #natsConnection_PublishRequest
   -- * and the like, then the message callback may be invoked with this
   -- * "no responders" message, which can be checked with #natsMsg_IsNoResponders.
   -- *
   -- * However, if users don't want to have to deal with that, it is
   -- * possible to instruct the server to disable this feature for
   -- * a given connection. If that is the case, requests will behave
   -- * as with pre-v2.2.0 servers, in that the request will timeout
   -- * when there are no responders.
   -- *
   -- * \note This function is to disable the feature that is normally
   -- * enabled by default. Passing `false` means that it would enable
   -- * it again if you had previously disable the option. However, the
   -- * feature may still be disabled when connecting to a server that
   -- * does not support it.
   -- *
   -- * @see natsMsg_IsNoResponders()
   -- *
   -- * @param opts the pointer to the #natsOptions object.
   -- * @param disabled the boolean to indicate if the feature should be
   -- * disabled or not.
   --

   function natsOptions_DisableNoResponders
     (opts : access natsOptions; disabled : Extensions.bool)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:4454
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsOptions_DisableNoResponders";

   --* \brief Sets a custom inbox prefix
   -- *
   -- * The default inbox prefix is "_INBOX", but you can change it
   -- * using this option. This can be useful when setting permissions
   -- * and/or with import/exports across different accounts.
   -- *
   -- * The prefix must be a valid subject and not contain any of the
   -- * wildcards tokens `*` nor `>`.
   -- *
   -- * To clear the custom inbox prefix, call this function with `NULL`
   -- * or the empty string.
   -- *
   -- * @param opts the pointer to the #natsOptions object.
   -- * @param inboxPrefix the desired inbox prefix.
   --

   function natsOptions_SetCustomInboxPrefix
     (opts : access natsOptions; inboxPrefix : Interfaces.C.Strings.chars_ptr)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:4472
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsOptions_SetCustomInboxPrefix";

   --* \brief Sets a custom padding when allocating buffer for incoming messages
   -- *
   -- * By default library allocates natsMsg with payload buffer size
   -- * equal to payload size. Sometimes it can be useful to add some
   -- * padding to the end of the buffer which can be tweaked using
   -- * this option.
   -- *
   -- * To clear the custom message buffer padding, call this function with 0.
   -- * Changing this option has no effect on existing NATS connections.
   -- *
   -- * @param opts the pointer to the #natsOptions object.
   -- * @param paddingSize the desired inbox prefix.
   --

   function natsOptions_SetMessageBufferPadding
     (opts : access natsOptions; paddingSize : int)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:4488
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsOptions_SetMessageBufferPadding";

   --* \brief Destroys a #natsOptions object.
   -- *
   -- * Destroys the natsOptions object, freeing used memory. See the note in
   -- * the natsOptions_Create() call.
   -- *
   -- * @param opts the pointer to the #natsOptions object to destroy.
   --

   procedure natsOptions_Destroy
     (opts : access natsOptions)  -- nats/nats.h:4498
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsOptions_Destroy";

   --* @}
   -- end of optsGroup
   --* \defgroup stanConnOptsGroup Streaming Connection Options
   -- *
   -- *   NATS Streaming Connection Options.
   -- *   @{
   --

   --* \brief Creates a #stanConnOptions object.
   -- *
   -- * Creates a #stanConnOptions object. This object is used when one wants to set
   -- * specific options prior to connecting to the `NATS Streaning Server`.
   -- *
   -- * After making the appropriate `stanConnOptions_SetXXX()` calls, this object is passed
   -- * to the #stanConnection_Connect() call, which will clone this object. After
   -- * #stanConnection_Connect() returns, modifications to the options object
   -- * will not affect the connection.
   -- *
   -- * The default options set in this call are:
   -- * url: `nats://localhost:4222`
   -- * connection wait: 2 seconds
   -- * publish ack wait: 30 seconds
   -- * discovery prefix: `_STAN.discovery`
   -- * maximum publish acks inflight and percentage: 16384, 50%
   -- * ping interval: 5 seconds
   -- * max ping out without response: 3
   -- *
   -- * \note The object needs to be destroyed when no longer needed.
   -- *
   -- * @see stanConnection_Connect()
   -- * @see stanConnOptions_Destroy()
   -- *
   -- * @param newOpts the location where store the pointer to the newly created
   -- * #stanConnOptions object.
   --

   --* \brief Sets the URL to connect to.
   -- *
   -- * Sets the URL of the `NATS Streaming Server` the client should try to connect to.
   -- * The URL can contain optional user name and password. You can provide a comma
   -- * separated list of URLs too.
   -- *
   -- * Some valid URLS:
   -- *
   -- * - nats://localhost:4222
   -- * - nats://user\@localhost:4222
   -- * - nats://user:password\@localhost:4222
   -- * - nats://host1:4222,nats://host2:4222,nats://host3:4222
   -- *
   -- * \note This option takes precedence over #natsOptions_SetURL when NATS options
   -- * are passed with #stanConnOptions_SetNATSOptions.
   -- *
   -- * @param opts the pointer to the #stanConnOptions object.
   -- * @param url the string representing the URL the connection should use
   -- * to connect to the server.
   -- *
   --

   --* \brief Sets the NATS Options to use to create the connection.
   -- *
   -- * The Streaming client connects to the NATS Streaming Server through
   -- * a regular NATS Connection (#natsConnection). To configure this connection
   -- * create a #natsOptions and configure it as needed, then call this function.
   -- *
   -- * This function clones the passed options, so after this call, any
   -- * changes to the given #natsOptions will not affect the #stanConnOptions.
   -- *
   -- * \note If both #natsOptions_SetURL and #stanConnOptions_SetURL are used
   -- * the URL(s) set in the later take precedence.
   -- *
   -- * @param opts the pointer to the #stanConnOptions object.
   -- * @param nOpts the pointer to the #natsOptions object to use to create
   -- * the connection to the server.
   --

   --* \brief Sets the timeout for establishing a connection.
   -- *
   -- * Value expressed in milliseconds.
   -- *
   -- * Default is 2000 milliseconds (2 seconds).
   -- *
   -- * @param opts the pointer to the #stanConnOptions object.
   -- * @param wait how long to wait for a response from the streaming server.
   --

   --* \brief Sets the timeout for waiting for an ACK for a published message.
   -- *
   -- * Value expressed in milliseconds.
   -- *
   -- * Default is 30000 milliseconds (30 seconds).
   -- *
   -- * @param opts the pointer to the #stanConnOptions object.
   -- * @param wait how long to wait for a response from the streaming server.
   --

   --* \brief Sets the subject prefix the library sends the connect request to.
   -- *
   -- * Default is `_STAN.discovery`
   -- *
   -- * @param opts the pointer to the #stanConnOptions object.
   -- * @param prefix the subject prefix the library sends the connect request to.
   --

   --* \brief Sets the maximum number of published messages without outstanding ACKs from the server.
   -- *
   -- * A connection will block #stanConnection_Publish() or #stanConnection_PublishAsync calls
   -- * if the number of outstanding published messages has reached this number.
   -- *
   -- * When the connection receives ACKs, the number of outstanding messages will decrease.
   -- * If the number falls between `maxPubAcksInflight * percentage`, then the blocked publish
   -- * calls will be released.
   -- *
   -- * @param opts the pointer to the #stanConnOptions object.
   -- * @param maxPubAcksInflight the maximum number of published messages without ACKs from the server.
   -- * @param percentage the percentage (expressed as a float between ]0.0 and 1.0]) of the maxPubAcksInflight
   -- * number below which a blocked publish call is released.
   --

   --* \brief Sets the ping interval and max out values.
   -- *
   -- * Value expressed in number of seconds.
   -- *
   -- * Default is 5 seconds and 3 missed PONGs.
   -- *
   -- * The interval needs to be at least 1 and represents the number of seconds.
   -- * The maxOut needs to be at least 2, since the count of sent PINGs increase
   -- * whenever a PING is sent and reset to 0 when a response is received.
   -- * Setting to 1 would cause the library to close the connection right away.
   -- *
   -- * @param opts the pointer to the #stanConnOptions object.
   -- * @param interval the number of seconds between each PING.
   -- * @param maxOut the maximum number of PINGs without receiving a PONG back.
   --

   --* \brief Sets the connection lost handler.
   -- *
   -- * This callback will be invoked should the client permanently lose
   -- * contact with the server (or another client replaces it while being
   -- * disconnected). The callback will not be invoked on normal #stanConnection_Close().
   -- *
   -- * @param opts the pointer to the #stanConnOptions object.
   -- * @param handler the handler to be invoked when the connection to the streaming server is lost.
   -- * @param closure the closure the library will pass to the callback.
   --

   --* \brief Destroys a #stanConnOptions object.
   -- *
   -- * Destroys the #stanConnOptions object, freeing used memory. See the note in
   -- * the #stanConnOptions_Create() call.
   -- *
   -- * @param opts the pointer to the #stanConnOptions object to destroy.
   --

   --* @}
   -- end of stanConnOptsGroup
   --* \defgroup stanSubOptsGroup Streaming Subscription Options
   -- *
   -- *   NATS Streaming Subscription Options.
   -- *   @{
   --

   --* \brief Creates a #stanSubOptions object.
   -- *
   -- * Creates a #stanSubOptions object. This object is used when one wants to set
   -- * specific options prior to create a subscription.
   -- *
   -- * After making the appropriate `stanSubOptions_SetXXX()` calls, this object is passed
   -- * to the #stanConnection_Subscribe() or #stanConnection_QueueSubscribe() call, which
   -- * will clone this object. It means that modifications to the options object will not
   -- * affect the created subscription.
   -- *
   -- * The default options set in this call are:
   -- * ackWait: 30000 milliseconds (30 seconds)
   -- * maxIinflight: 1024
   -- * start position: new only
   -- *
   -- * \note The object needs to be destroyed when no longer needed.
   -- *
   -- * @see stanConnection_Subscribe()
   -- * @see stanConnection_QueueSubscribe()
   -- * @see stanSubOptions_Destroy()
   -- *
   -- * @param newOpts the location where store the pointer to the newly created
   -- * #stanSubOptions object.
   --

   --* \brief Sets the Durable Name for this subscription.
   -- *
   -- * If a durable name is set, this subscription will be durable. It means that
   -- * if the application stops and re-create the same subscription with the
   -- * same connection client ID and durable name (or simply durable name for
   -- * queue subscriptions), then the server will resume (re)delivery of messages
   -- * from the last known position in the steam for that durable.
   -- *
   -- * It means that the start position, if provided, is used only when the durable
   -- * subscription is first created, then is ignored by the server for the rest
   -- * of the durable subscription lifetime.
   -- *
   -- * \note Durable names should be alphanumeric and not contain the character `:`.
   -- *
   -- * @param opts the pointer to the #stanSubOptions object.
   -- * @param durableName the string representing the name of the durable subscription.
   -- *
   --

   --* \brief Sets the timeout for waiting for an ACK from the cluster's point of view for delivered messages.
   -- *
   -- * Value expressed in milliseconds.
   -- *
   -- * Default is 30000 milliseconds (30 seconds).
   -- *
   -- * If the server does not receive an acknowledgment from the subscription for
   -- * a delivered message after this amount of time, the server will re-deliver
   -- * the unacknowledged message.
   -- *
   -- * @param opts the pointer to the #stanSubOptions object.
   -- * @param wait how long the server will wait for an acknowledgment from the subscription.
   --

   --* \brief Sets the the maximum number of messages the cluster will send without an ACK.
   -- *
   -- * Default is 1024.
   -- *
   -- * If a subscription receives messages but does not acknowledge them, the server will
   -- * stop sending new messages when it reaches this number. Unacknowledged messages are
   -- * re-delivered regardless of that setting.
   -- *
   -- * @param opts the pointer to the #stanSubOptions object.
   -- * @param maxInflight the maximum number of messages the subscription will receive without sending back ACKs.
   --

   --* \brief Sets the desired start position based on the given sequence number.
   -- *
   -- * This allows the subscription to start at a specific sequence number in
   -- * the channel's message log.
   -- *
   -- * If the sequence is smaller than the first available message in the
   -- * message log (old messages dropped due to channel limits),
   -- * the subscription will be created with the first available sequence.
   -- *
   -- * Conversely, if the given sequence is higher than the currently
   -- * last sequence number, the subscription will receive only new published messages.
   -- *
   -- * @param opts the pointer to the #stanSubOptions object.
   -- * @param seq the starting sequence.
   --

   --* \brief Sets the desired start position based on the given time.
   -- *
   -- * When the subscription is created, the server will send messages starting
   -- * with the message which timestamp is at least the given time. The time
   -- * is expressed in number of milliseconds since the EPOCH, as given by
   -- * nats_Now() for instance.
   -- *
   -- * If the time is in the past and the most recent message's timestamp is older
   -- * than the given time, or if the time is in the future, the subscription
   -- * will receive only new messages.
   -- *
   -- * @param opts the pointer to the #stanSubOptions object.
   -- * @param time the start time, expressed in milliseconds since the EPOCH.
   --

   --* \brief Sets the desired start position based on the given delta.
   -- *
   -- * When the subscription is created, the server will send messages starting
   -- * with the message which timestamp is at least now minus `delta`. In other words,
   -- * this means start receiving messages that were sent n milliseconds ago.
   -- *
   -- * The delta is expressed in milliseconds.
   -- *
   -- * @param opts the pointer to the #stanSubOptions object.
   -- * @param delta he historical time delta (from now) from which to start receiving messages.
   --

   --* \brief The subscription should start with the last message in the channel.
   -- *
   -- * When the subscription is created, the server will start sending messages
   -- * starting with the last message currently in the channel message's log.
   -- * The subscription will then receive any new published message.
   -- *
   -- * @param opts the pointer to the #stanSubOptions object.
   --

   --* \brief The subscription should start with the first message in the channel.
   -- *
   -- * When the subscription is created, the server will start sending messages
   -- * starting with the first message currently in the channel message's log.
   -- *
   -- * @param opts the pointer to the #stanSubOptions object.
   --

   --* \brief Sets the subscription's acknowledgment mode.
   -- *
   -- * By default, a subscription will automatically send a message acknowledgment
   -- * after the #stanMsgHandler callback returns.
   -- *
   -- * In order to control when the acknowledgment is sent, set the acknowledgment
   -- * mode to `manual` and call #stanSubscription_AckMsg().
   -- *
   -- * @see #stanSubscription_AckMsg()
   -- *
   -- * @param opts the pointer to the #stanSubOptions object.
   -- * @param manual a boolean indicating if the subscription should auto-acknowledge
   -- * or if the user will.
   --

   --* \brief Destroys a #stanSubOptions object.
   -- *
   -- * Destroys the #stanSubOptions object, freeing used memory. See the note in
   -- * the #stanSubOptions_Create() call.
   -- *
   -- * @param opts the pointer to the #stanSubOptions object to destroy.
   --

   --* @}
   -- end of stanSubOptsGroup
   --* \defgroup inboxGroup Inboxes
   -- *
   -- *   NATS Inboxes.
   -- *   @{
   --

   --* \brief Creates an inbox.
   -- *
   -- * Returns an inbox string which can be used for directed replies from
   -- * subscribers. These are guaranteed to be unique, but can be shared
   -- * and subscribed to by others.
   -- *
   -- * \note The inbox needs to be destroyed when no longer needed.
   -- *
   -- * @see #natsInbox_Destroy()
   -- *
   -- * @param newInbox the location where to store a pointer to the newly
   -- * created #natsInbox.
   --

   function natsInbox_Create
     (newInbox : System.Address)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:4881
   with Import => True, Convention => C, External_Name => "natsInbox_Create";

   --* \brief Destroys the inbox.
   -- *
   -- * Destroys the inbox.
   -- *
   -- * @param inbox the pointer to the #natsInbox object to destroy.
   --

   procedure natsInbox_Destroy (inbox : access natsInbox)  -- nats/nats.h:4890
   with Import => True, Convention => C, External_Name => "natsInbox_Destroy";

   --* @}
   -- end of inboxGroup
   --* \defgroup headerGroup Header
   -- *
   -- * This is represented as a map, with the key being a string and value being an array of strings.
   -- *
   -- * @{
   --

   --* \brief Creates an header object.
   -- *
   -- * Creates an header object that is empty.
   -- *
   -- * \note The returned #natsHeader object needs be destroyed using #natsHeader_Destroy
   -- * when no longer needed to free allocated memory.
   -- *
   -- * @see natsHeader_Destroy
   -- *
   -- * @param new_header the location where to store the pointer to the #natsHeader object.
   --

   function natsHeader_New
     (new_header : System.Address)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:4913
   with Import => True, Convention => C, External_Name => "natsHeader_New";

   --* \brief Set the header entries associated with `key` to the single element `value`.
   -- *
   -- * It will replace any existing value associated with `key`.
   -- *
   -- * \warning Headers are not thread-safe, that is, you must not set/add/get values or
   -- * delete keys for the same message from different threads.
   -- *
   -- * @param h the pointer to the #natsHeader object.
   -- * @param key the key under which the `value` will be stored. It can't ne `NULL` or empty.
   -- * @param value the string to store under the given `key`. The value can be `NULL` or empty string.
   --

   function natsHeader_Set
     (h     : access natsHeader;
      key   : Interfaces.C.Strings.chars_ptr;
      value : Interfaces.C.Strings.chars_ptr)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:4927
   with Import => True, Convention => C, External_Name => "natsHeader_Set";

   --* \brief Add `value` to the header associated with `key`.
   -- *
   -- * It will append to any existing values associated with `key`.
   -- *
   -- * \warning Headers are not thread-safe, that is, you must not set/add/get values or
   -- * delete keys for the same message from different threads.
   -- *
   -- * @param h the pointer to the #natsHeader object.
   -- * @param key the key under which the `value` will be stored. It can't ne `NULL` or empty.
   -- * @param value the string to add to the values associated with the given `key`. The value can be `NULL` or empty string.
   --

   function natsHeader_Add
     (h     : access natsHeader;
      key   : Interfaces.C.Strings.chars_ptr;
      value : Interfaces.C.Strings.chars_ptr)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:4941
   with Import => True, Convention => C, External_Name => "natsHeader_Add";

   --* \brief Get the header entry associated with `key`.
   -- *
   -- * If more than one entry for the `key` is available, the first is returned.
   -- *
   -- * \warning The returned value is owned by the library and MUST not be freed or altered.
   -- *
   -- * \warning Headers are not thread-safe, that is, you must not set/add/get values or
   -- * delete keys for the same message from different threads.
   -- *
   -- * @param h the pointer to the #natsHeader object.
   -- * @param key the key for which the value is requested.
   -- * @param value the memory location where the library will store the pointer to the first
   -- * value (if more than one is found) associated with the `key`.
   -- * @return #NATS_NOT_FOUND if `key` is not present in the headers.
   --

   function natsHeader_Get
     (h     : access natsHeader;
      key   : Interfaces.C.Strings.chars_ptr;
      value : System.Address)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:4959
   with Import => True, Convention => C, External_Name => "natsHeader_Get";

   --* \brief Get all header values associated with `key`.
   -- *
   -- * \warning The returned strings are own by the library and MUST not be freed or altered.
   -- * However, the returned array `values` MUST be freed by the user.
   -- *
   -- * \code{.c}
   -- * const char* *values = NULL;
   -- * int         count   = 0;
   -- *
   -- * s = natsHeader_Values(h, "My-Key", &values, &count);
   -- * if (s == NATS_OK)
   -- * {
   -- *      // do something with the values
   -- *
   -- *      // then free the array of pointers.
   -- *      free((void*) values);
   -- * }
   -- * \endcode
   -- *
   -- * \warning Headers are not thread-safe, that is, you must not set/add/get values or
   -- * delete keys for the same message from different threads.
   -- *
   -- * @param h the pointer to the #natsHeader object.
   -- * @param key the key for which the values are requested.
   -- * @param values the memory location where the library will store the pointer to the array
   -- * of values.
   -- * @param count the memory location where the library will store the number of values returned.
   -- * @return #NATS_NOT_FOUND if `key` is not present in the headers.
   --

   function natsHeader_Values
     (h      : access natsHeader;
      key    : Interfaces.C.Strings.chars_ptr;
      values : System.Address;
      count  : access int)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:4991
   with Import => True, Convention => C, External_Name => "natsHeader_Values";

   --* \brief Get all header keys.
   -- *
   -- * \warning The returned strings are own by the library and MUST not be freed or altered.
   -- * However, the returned array `keys` MUST be freed by the user.
   -- *
   -- * \code{.c}
   -- * const char* *keys = NULL;
   -- * int         count   = 0;
   -- *
   -- * s = natsMsgHeader_Keys(h, &keys, &count);
   -- * if (s == NATS_OK)
   -- * {
   -- *      // do something with the keys
   -- *
   -- *      // then free the array of pointers.
   -- *      free((void*) keys);
   -- * }
   -- * \endcode
   -- *
   -- * \warning Headers are not thread-safe, that is, you must not set/add/get values or
   -- * delete keys for the same message from different threads.
   -- *
   -- * @param h the pointer to the #natsHeader object.
   -- * @param keys the memory location where the library will store the pointer to the array
   -- * of keys.
   -- * @param count the memory location where the library will store the number of keys returned.
   -- * @return #NATS_NOT_FOUND if no key is present.
   --

   function natsHeader_Keys
     (h : access natsHeader; keys : System.Address; count : access int)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:5022
   with Import => True, Convention => C, External_Name => "natsHeader_Keys";

   --* \brief Returns the number of keys.
   -- *
   -- * @param h the pointer to the #natsHeader object.
   -- * @return The number of keys. If `h` is `NULL`, returns 0.
   --

   function natsHeader_KeysCount
     (h : access natsHeader) return int  -- nats/nats.h:5030
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsHeader_KeysCount";

   --* \brief Delete the value(s) associated with `key`.
   -- *
   -- * Delete the value(s) associated with `key`.
   -- *
   -- * \warning Headers are not thread-safe, that is, you must not set/add/get values or
   -- * delete keys for the same message from different threads.
   -- *
   -- * @param h the pointer to the #natsHeader object.
   -- * @param key the key to delete from the headers map.
   -- * @return #NATS_NOT_FOUND if `key` is not present in the headers.
   --

   function natsHeader_Delete
     (h : access natsHeader; key : Interfaces.C.Strings.chars_ptr)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:5044
   with Import => True, Convention => C, External_Name => "natsHeader_Delete";

   --* \brief Destroys the #natsHeader object.
   -- *
   -- * Releases memory allocated for this #natsHeader object.
   -- *
   -- * @param h the pointer to the #natsHeader object.
   --

   procedure natsHeader_Destroy (h : access natsHeader)  -- nats/nats.h:5053
   with Import => True, Convention => C, External_Name => "natsHeader_Destroy";

   --* @}
   -- end of headerGroup
   --* \defgroup msgGroup Message
   -- *
   -- *  NATS Message.
   -- *  @{
   --

   --* \brief  Destroys this list of messages.
   -- *
   -- * This function iterates through the list of all messages and call #natsMsg_Destroy
   -- * for each valid (not set to `NULL`) message. It then frees the array that was
   -- * allocated to hold pointers to those messages.
   -- *
   -- * \note The #natsMsgList object itself is not freed since it is expected that
   -- * users will pass a pointer to a stack object. Should the user create its own
   -- * object, it will be the user responsibility to free this object.
   -- *
   -- * @param list the #natsMsgList list of #natsMsg objects to destroy.
   --

   procedure natsMsgList_Destroy
     (list : access natsMsgList)  -- nats/nats.h:5076
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsMsgList_Destroy";

   --* \brief Creates a #natsMsg object.
   -- *
   -- * Creates a #natsMsg object. This is used by the subscription related calls
   -- * and by #natsConnection_PublishMsg().
   -- *
   -- * \note Messages need to be destroyed with #natsMsg_Destroy() when no
   -- * longer needed.
   -- *
   -- * @see natsMsg_Destroy()
   -- *
   -- * @param newMsg the location where to store the pointer to the newly created
   -- * #natsMsg object.
   -- * @param subj the subject this message will be sent to. Cannot be `NULL`.
   -- * @param reply the optional reply for this message.
   -- * @param data the optional message payload.
   -- * @param dataLen the size of the payload.
   --

   function natsMsg_Create
     (newMsg  : System.Address;
      subj    : Interfaces.C.Strings.chars_ptr;
      reply   : Interfaces.C.Strings.chars_ptr;
      data    : Interfaces.C.Strings.chars_ptr;
      dataLen : int)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:5096
   with Import => True, Convention => C, External_Name => "natsMsg_Create";

   --* \brief Returns the subject set in this message.
   -- *
   -- * Returns the subject set on that message.
   -- *
   -- * \warning The string belongs to the message and must not be freed.
   -- * Copy it if needed.
   -- * @param msg the pointer to the #natsMsg object.
   --

   function natsMsg_GetSubject
     (msg : access constant natsMsg)
      return Interfaces.C.Strings.chars_ptr  -- nats/nats.h:5108
   with Import => True, Convention => C, External_Name => "natsMsg_GetSubject";

   --* \brief Returns the reply set in this message.
   -- *
   -- * Returns the reply, possibly `NULL`.
   -- *
   -- * \warning The string belongs to the message and must not be freed.
   -- * Copy it if needed.
   -- *
   -- * @param msg the pointer to the #natsMsg object.
   --

   function natsMsg_GetReply
     (msg : access constant natsMsg)
      return Interfaces.C.Strings.chars_ptr  -- nats/nats.h:5120
   with Import => True, Convention => C, External_Name => "natsMsg_GetReply";

   --* \brief Sets the message payload.
   -- *
   -- * Users can use this function to set the data of a message after it has
   -- * been created with #natsMsg_Create.
   -- *
   -- * \warning The data is not copied and must remain valid and not mutated
   -- * while the message has a reference to it. The user owns the data and it
   -- * will not be freed when #natsMsg_Destroy is called.
   -- *
   -- * @param msg the pointer to the #natsMsg object.
   -- * @param data the pointer to the data.
   -- * @param len the length of the data that this message references.
   --

   function natsMsg_SetData
     (msg : access natsMsg; data : System.Address; len : int)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:5136
   with Import => True, Convention => C, External_Name => "natsMsg_SetData";

   --* \brief Returns the message payload.
   -- *
   -- * Returns the message payload, possibly `NULL`.
   -- *
   -- * Note that although the data sent and received from the server is not `NULL`
   -- * terminated, the NATS C Client does add a `NULL` byte to the received payload.
   -- * If you expect the received data to be a "string", then this conveniently
   -- * allows you to call #natsMsg_GetData() without having to copy the returned
   -- * data to a buffer to add the `NULL` byte at the end.
   -- *
   -- * \warning Unless the payload was set using #natsMsg_SetData, the string belongs
   -- * to the message and must not be freed. Copy it if needed.
   -- *
   -- * \note Returns `NULL` if the message is `NULL` or has no payload (created with
   -- * `dataLen == 0`).
   -- *
   -- * @see natsMsg_SetData
   -- *
   -- * @param msg the pointer to the #natsMsg object.
   --

   function natsMsg_GetData
     (msg : access constant natsMsg)
      return Interfaces.C.Strings.chars_ptr  -- nats/nats.h:5159
   with Import => True, Convention => C, External_Name => "natsMsg_GetData";

   --* \brief Returns the message length.
   -- *
   -- * Returns the message's payload length, possibly 0.
   -- *
   -- * @param msg the pointer to the #natsMsg object.
   --

   function natsMsg_GetDataLength
     (msg : access constant natsMsg) return int  -- nats/nats.h:5168
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsMsg_GetDataLength";

   --* \brief Set the header entries associated with `key` to the single element `value`.
   -- *
   -- * It will replace any existing value associated with `key`.
   -- *
   -- * \warning Prior to v3.0.0, the `key` was stored in its canonical form, this is no
   -- * longer the case. Header keys are now case sensitive.
   -- *
   -- * \warning Headers are not thread-safe, that is, you must not set/add/get values or
   -- * delete keys for the same message from different threads. The internal structure
   -- * of `natsMsg` may possible be altered during this call.
   -- *
   -- * @param msg the pointer to the #natsMsg object.
   -- * @param key the key under which the `value` will be stored. It can't ne `NULL` or empty.
   -- * @param value the string to store under the given `key`. The value can be `NULL` or empty string.
   --

   function natsMsgHeader_Set
     (msg   : access natsMsg;
      key   : Interfaces.C.Strings.chars_ptr;
      value : Interfaces.C.Strings.chars_ptr)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:5186
   with Import => True, Convention => C, External_Name => "natsMsgHeader_Set";

   --* \brief Add `value` to the header associated with `key`.
   -- *
   -- * It will append to any existing values associated with `key`.
   -- *
   -- * \warning Prior to v3.0.0, the `key` was stored in its canonical form, this is no
   -- * longer the case. Header keys are now case sensitive.
   -- *
   -- * \warning Headers are not thread-safe, that is, you must not set/add/get values or
   -- * delete keys for the same message from different threads. The internal structure
   -- * of `natsMsg` may possible be altered during this call.
   -- *
   -- * @param msg the pointer to the #natsMsg object.
   -- * @param key the key under which the `value` will be stored. It can't ne `NULL` or empty.
   -- * @param value the string to add to the values associated with the given `key`. The value can be `NULL` or empty string.
   --

   function natsMsgHeader_Add
     (msg   : access natsMsg;
      key   : Interfaces.C.Strings.chars_ptr;
      value : Interfaces.C.Strings.chars_ptr)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:5204
   with Import => True, Convention => C, External_Name => "natsMsgHeader_Add";

   --* \brief Get the header entry associated with `key`.
   -- *
   -- * If more than one entry for the `key` is available, the first is returned.
   -- * The returned value is owned by the library and MUST not be freed or altered.
   -- *
   -- * \warning Prior to v3.0.0, the `key` was stored in its canonical form, this is no
   -- * longer the case. Header keys are now case sensitive.
   -- *
   -- * \warning Headers are not thread-safe, that is, you must not set/add/get values or
   -- * delete keys for the same message from different threads. The internal structure
   -- * of `natsMsg` may possible be altered during this call.
   -- *
   -- * @param msg the pointer to the #natsMsg object.
   -- * @param key the key for which the value is requested.
   -- * @param value the memory location where the library will store the pointer to the first
   -- * value (if more than one is found) associated with the `key`.
   -- * @return #NATS_NOT_FOUND if `key` is not present in the headers.
   --

   function natsMsgHeader_Get
     (msg   : access natsMsg;
      key   : Interfaces.C.Strings.chars_ptr;
      value : System.Address)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:5225
   with Import => True, Convention => C, External_Name => "natsMsgHeader_Get";

   --* \brief Get all header values associated with `key`.
   -- *
   -- * The returned strings are own by the library and MUST not be freed or altered.
   -- * However, the returned array `values` MUST be freed by the user.
   -- *
   -- * \code{.c}
   -- * const char* *values = NULL;
   -- * int         count   = 0;
   -- *
   -- * s = natsMsgHeader_Values(msg, "My-Key", &values, &count);
   -- * if (s == NATS_OK)
   -- * {
   -- *      // do something with the values
   -- *
   -- *      // then free the array of pointers.
   -- *      free((void*) values);
   -- * }
   -- * \endcode
   -- *
   -- * \warning Prior to v3.0.0, the `key` was stored in its canonical form, this is no
   -- * longer the case. Header keys are now case sensitive.
   -- *
   -- * \warning Headers are not thread-safe, that is, you must not set/add/get values or
   -- * delete keys for the same message from different threads. The internal structure
   -- * of `natsMsg` may possible be altered during this call.
   -- *
   -- * @param msg the pointer to the #natsMsg object.
   -- * @param key the key for which the values are requested.
   -- * @param values the memory location where the library will store the pointer to the array
   -- * of values.
   -- * @param count the memory location where the library will store the number of values returned.
   -- * @return #NATS_NOT_FOUND if `key` is not present in the headers.
   --

   function natsMsgHeader_Values
     (msg    : access natsMsg;
      key    : Interfaces.C.Strings.chars_ptr;
      values : System.Address;
      count  : access int)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:5261
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsMsgHeader_Values";

   --* \brief Get all header keys.
   -- *
   -- * The returned strings are own by the library and MUST not be freed or altered.
   -- * However, the returned array `keys` MUST be freed by the user.
   -- *
   -- * \code{.c}
   -- * const char* *keys = NULL;
   -- * int         count   = 0;
   -- *
   -- * s = natsMsgHeader_Keys(msg, &keys, &count);
   -- * if (s == NATS_OK)
   -- * {
   -- *      // do something with the keys
   -- *
   -- *      // then free the array of pointers.
   -- *      free((void*) keys);
   -- * }
   -- * \endcode
   -- *
   -- * \warning Headers are not thread-safe, that is, you must not set/add/get values or
   -- * delete keys for the same message from different threads. The internal structure
   -- * of `natsMsg` may possible be altered during this call.
   -- *
   -- * @param msg the pointer to the #natsMsg object.
   -- * @param keys the memory location where the library will store the pointer to the array
   -- * of keys.
   -- * @param count the memory location where the library will store the number of keys returned.
   -- * @return #NATS_NOT_FOUND if no key is present.
   --

   function natsMsgHeader_Keys
     (msg : access natsMsg; keys : System.Address; count : access int)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:5293
   with Import => True, Convention => C, External_Name => "natsMsgHeader_Keys";

   --* \brief Delete the value(s) associated with `key`.
   -- *
   -- * \warning Prior to v3.0.0, the `key` was stored in its canonical form, this is no
   -- * longer the case. Header keys are now case sensitive.
   -- *
   -- * \warning Headers are not thread-safe, that is, you must not set/add/get values or
   -- * delete keys for the same message from different threads. The internal structure
   -- * of `natsMsg` may possible be altered during this call.
   -- *
   -- * @param msg the pointer to the #natsMsg object.
   -- * @param key the key to delete from the headers map.
   -- * @return #NATS_NOT_FOUND if `key` is not present in the headers.
   --

   function natsMsgHeader_Delete
     (msg : access natsMsg; key : Interfaces.C.Strings.chars_ptr)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:5309
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsMsgHeader_Delete";

   --* \brief Returns the encoded length of the message headers.
   -- *
   -- * Returns the encoded length of the message headers.
   -- *
   -- * \note Returns 0 if the message is `NULL` or no headers are set.
   -- *
   -- * @param msg the pointer to the #natsMsg object.
   --

   function natsMsgHeader_EncodedLength
     (msg : access constant natsMsg) return int  -- nats/nats.h:5320
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsMsgHeader_EncodedLength";

   --* \brief Indicates if this message is a "no responders" message from the server.
   -- *
   -- * Starting with the NATS Server v2.2.0+ and the C client v2.2.0+ releases, which
   -- * introduced support for message headers and the "no responders" feature, if a
   -- * request is received by the server and there are no subscriptions on the
   -- * request's subject, the server sends a message with no payload but with a header
   -- * "Status" with value "503".
   -- *
   -- * The call #natsConnection_Request() and its variants intercept this special
   -- * message and instead of returning it to the user, they return #NATS_NO_RESPONDERS.
   -- *
   -- * If a synchronous subscription is created on a subject used as a reply subject
   -- * to a #natsConnection_PublishRequest call (and its variants), #natsSubscription_NextMsg
   -- * also detects this message and returns #NATS_NO_RESPONDERS (but it was not from
   -- * release v2.2.0 to v2.4.1).
   -- *
   -- * For asynchronous subscriptions, the user may want to know that the request
   -- * failed because there are no responders. For that reason, the message is passed
   -- * to the message callback, and this function can be used to detect that this
   -- * is a "no responders" message from the server and act accordingly.
   -- *
   -- * @param msg the pointer to the #natsMsg object.
   -- * @return `true` if this message is a "no responders" message from the server,
   -- * that is, has no payload and the "Status" header with "503" as the value.
   --

   function natsMsg_IsNoResponders
     (msg : access natsMsg) return Extensions.bool  -- nats/nats.h:5348
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsMsg_IsNoResponders";

   --* \brief Destroys the message object.
   -- *
   -- * Destroys the message, freeing memory.
   -- *
   -- * @param msg the pointer to the #natsMsg object to destroy.
   --

   procedure natsMsg_Destroy (msg : access natsMsg)  -- nats/nats.h:5357
   with Import => True, Convention => C, External_Name => "natsMsg_Destroy";

   --* @}
   -- end of msgGroup
   --* \defgroup stanMsgGroup Streaming Message
   -- *
   -- *  NATS Streaming Message.
   -- *  @{
   --

   --* \brief Returns the message's sequence number.
   -- *
   -- * Returns the message's sequence number (as assigned by the cluster).
   -- *
   -- * @param msg the pointer to the #stanMsg object.
   --

   --* \brief Returns the message's timestamp.
   -- *
   -- * Returns the message's timestamp (as assigned by the cluster).
   -- *
   -- * @param msg the pointer to the #stanMsg object.
   --

   --* \brief Returns the message's redelivered flag.
   -- *
   -- * Returns the message's redelivered flag. This can help detect if this
   -- * message is a possible duplicate (due to redelivery and at-least-once
   -- * semantic).
   -- *
   -- * @param msg the pointer to the #stanMsg object.
   --

   --* \brief Returns the message payload.
   -- *
   -- * Returns the message payload, possibly `NULL`.
   -- *
   -- * Note that although the data sent and received from the server is not `NULL`
   -- * terminated, the NATS C Client does add a `NULL` byte to the received payload.
   -- * If you expect the received data to be a "string", then this conveniently
   -- * allows you to call #stanMsg_GetData() without having to copy the returned
   -- * data to a buffer to add the `NULL` byte at the end.
   -- *
   -- * \warning The string belongs to the message and must not be freed.
   -- * Copy it if needed.
   -- *
   -- * @param msg the pointer to the #stanMsg object.
   --

   --* \brief Returns the message length.
   -- *
   -- * Returns the message's payload length, possibly 0.
   -- *
   -- * @param msg the pointer to the #stanMsg object.
   --

   --* \brief Destroys the message object.
   -- *
   -- * Destroys the message, freeing memory.
   -- *
   -- * @param msg the pointer to the #stanMsg object to destroy.
   --

   --* @}
   -- end of stanMsgGroup
   --* \defgroup connGroup Connection
   -- *
   -- * NATS Connection
   -- * @{
   --

   --* \defgroup connMgtGroup Management
   -- *
   -- *  Functions related to connection management.
   -- *  @{
   --

   --* \brief Connects to a `NATS Server` using the provided options.
   -- *
   -- * Attempts to connect to a `NATS Server` with multiple options.
   -- *
   -- * This call is cloning the #natsOptions object. Once this call returns,
   -- * changes made to the `options` will not have an effect to this
   -- * connection. The `options` can however be changed prior to be
   -- * passed to another #natsConnection_Connect() call if desired.
   -- *
   -- * @see #natsOptions
   -- * @see #natsConnection_Destroy()
   -- *
   -- * @param nc the location where to store the pointer to the newly created
   -- * #natsConnection object.
   -- * @param options the options to use for this connection. If `NULL`
   -- * this call is equivalent to #natsConnection_ConnectTo() with #NATS_DEFAULT_URL.
   -- *
   --

   function natsConnection_Connect
     (nc : System.Address; options : access natsOptions)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:5467
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsConnection_Connect";

   --* \brief Drops the current connection, reconnects including re-subscribing.
   -- *
   -- * Causes the client to drop the connection to the current server and to
   -- * initiate the standard reconnection process. This means that all subscriptions
   -- * and consumers will be resubscribed and their work resumed after successful
   -- * reconnect where all reconnect options are respected.
   -- *
   -- * @param nc the pointer to the #natsConnection object.
   --

   function natsConnection_Reconnect
     (nc : access natsConnection)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:5479
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsConnection_Reconnect";

   --* \brief Process a read event when using external event loop.
   -- *
   -- * When using an external event loop, and the callback indicating that
   -- * the socket is ready for reading, this call will read data from the
   -- * socket and process it.
   -- *
   -- * @param nc the pointer to the #natsConnection object.
   -- *
   -- * \warning This API is reserved for external event loop adapters.
   --

   procedure natsConnection_ProcessReadEvent
     (nc : access natsConnection)  -- nats/nats.h:5492
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsConnection_ProcessReadEvent";

   --* \brief Process a socket close event when using external event loop.
   -- *
   -- * When using an external event loop, and the library wants to close
   -- * the connection, the event loop adapter will ensure that the event
   -- * loop library stops polling, and then will invoke this function
   -- * so that the socket can be safely closed.
   -- *
   -- * @param socket the pointer to the #natsSock object.
   -- *
   -- * \warning This API is reserved for external event loop adapters.
   --

   procedure natsConnection_ProcessCloseEvent
     (socket : access natsSock)  -- nats/nats.h:5506
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsConnection_ProcessCloseEvent";

   --* \brief Process a write event when using external event loop.
   -- *
   -- * When using an external event loop, and the callback indicating that
   -- * the socket is ready for writing, this call will write data to the
   -- * socket.
   -- *
   -- * @param nc the pointer to the #natsConnection object.
   -- *
   -- * \warning This API is reserved for external event loop adapters.
   --

   procedure natsConnection_ProcessWriteEvent
     (nc : access natsConnection)  -- nats/nats.h:5519
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsConnection_ProcessWriteEvent";

   --* \brief Process a detach event when using external event loop.
   -- *
   -- * When a connection is closed, the library will invoke the adapter's
   -- * #natsEvLoop_Detach callback. But the code in the adapter may run
   -- * asynchronously. The adapter will invoke this function when the
   -- * adapter has fully detached the NATS connection from the event loop,
   -- * so that resources held by the library for this connection can be released.
   -- *
   -- * @param nc the pointer to the #natsConnection object.
   --

   procedure natsConnection_ProcessDetachedEvent
     (nc : access natsConnection)  -- nats/nats.h:5532
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsConnection_ProcessDetachedEvent";

   --* \brief Connects to a `NATS Server` using any of the URL from the given list.
   -- *
   -- * Attempts to connect to a `NATS Server`.
   -- *
   -- * This call supports multiple comma separated URLs. If more than one is
   -- * specified, it behaves as if you were using a #natsOptions object and
   -- * called #natsOptions_SetServers() with the equivalent array of URLs.
   -- * The list is randomized before the connect sequence starts.
   -- *
   -- * @see #natsConnection_Destroy()
   -- * @see #natsOptions_SetServers()
   -- *
   -- * @param nc the location where to store the pointer to the newly created
   -- * #natsConnection object.
   -- * @param urls the URL to connect to, or the list of URLs to chose from.
   -- * If `NULL` this call is equivalent to #natsConnection_ConnectTo()
   -- * with #NATS_DEFAULT_URL
   --

   function natsConnection_ConnectTo
     (nc : System.Address; urls : Interfaces.C.Strings.chars_ptr)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:5553
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsConnection_ConnectTo";

   --* \brief Test if connection has been closed.
   -- *
   -- * Tests if connection has been closed.
   -- *
   -- * @param nc the pointer to the #natsConnection object.
   --

   function natsConnection_IsClosed
     (nc : access natsConnection) return Extensions.bool  -- nats/nats.h:5562
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsConnection_IsClosed";

   --* \brief Test if connection is reconnecting.
   -- *
   -- * Tests if connection is reconnecting.
   -- *
   -- * @param nc the pointer to the #natsConnection object.
   --

   function natsConnection_IsReconnecting
     (nc : access natsConnection) return Extensions.bool  -- nats/nats.h:5571
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsConnection_IsReconnecting";

   --* \brief Test if connection is draining.
   -- *
   -- * Tests if connection is draining.
   -- *
   -- * @param nc the pointer to the #natsConnection object.
   --

   function natsConnection_IsDraining
     (nc : access natsConnection) return Extensions.bool  -- nats/nats.h:5580
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsConnection_IsDraining";

   --* \brief Returns the current state of the connection.
   -- *
   -- * Returns the current state of the connection.
   -- *
   -- * @see #natsConnStatus
   -- *
   -- * @param nc the pointer to the #natsConnection object.
   --

   function natsConnection_Status
     (nc : access natsConnection)
      return NATS.Low_Level.nats_status_h.natsConnStatus  -- nats/nats.h:5591
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsConnection_Status";

   --* \brief Returns the number of bytes to be sent to the server.
   -- *
   -- * When calling any of the publish functions, data is not necessarily
   -- * immediately sent to the server. Some buffering occurs, allowing
   -- * for better performance. This function indicates if there is any
   -- * data not yet transmitted to the server.
   -- *
   -- * @param nc the pointer to the #natsConnection object.
   -- * @return the number of bytes to be sent to the server, or -1 if the
   -- * connection is closed.
   --

   function natsConnection_Buffered
     (nc : access natsConnection) return int  -- nats/nats.h:5605
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsConnection_Buffered";

   --* \brief Flushes the connection.
   -- *
   -- * Performs a round trip to the server and return when it receives the
   -- * internal reply.
   -- *
   -- * Note that if this call occurs when the connection to the server is
   -- * lost, the `PING` will not be echoed even if the library can connect
   -- * to a new (or the same) server. Therefore, in such situation, this
   -- * call will fail with the status #NATS_CONNECTION_DISCONNECTED.
   -- *
   -- * If the connection is closed while this call is in progress, then the
   -- * status #NATS_CONN_STATUS_CLOSED would be returned instead.
   -- *
   -- * @param nc the pointer to the #natsConnection object.
   --

   function natsConnection_Flush
     (nc : access natsConnection)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:5623
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsConnection_Flush";

   --* \brief Flushes the connection with a given timeout.
   -- *
   -- * Performs a round trip to the server and return when it receives the
   -- * internal reply, or if the call times-out (timeout is expressed in
   -- * milliseconds).
   -- *
   -- * See possible failure case described in #natsConnection_Flush().
   -- *
   -- * @param nc the pointer to the #natsConnection object.
   -- * @param timeout in milliseconds, is the time allowed for the flush
   -- * to complete before #NATS_TIMEOUT error is returned.
   --

   function natsConnection_FlushTimeout
     (nc : access natsConnection; timeout : Interfaces.Integer_64)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:5638
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsConnection_FlushTimeout";

   --* \brief Returns the maximum message payload.
   -- *
   -- * Returns the maximum message payload accepted by the server. The
   -- * information is gathered from the `NATS Server` when the connection is
   -- * first established.
   -- *
   -- * @param nc the pointer to the #natsConnection object.
   -- * @return the maximum message payload.
   --

   function natsConnection_GetMaxPayload
     (nc : access natsConnection)
      return Interfaces.Integer_64  -- nats/nats.h:5650
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsConnection_GetMaxPayload";

   --* \brief Gets the connection statistics.
   -- *
   -- * Copies in the provided statistics structure, a snapshot of the statistics for
   -- * this connection.
   -- *
   -- * @param nc the pointer to the #natsConnection object.
   -- * @param stats the pointer to a #natsStatistics object in which statistics
   -- * will be copied.
   --

   function natsConnection_GetStats
     (nc : access natsConnection; stats : access natsStatistics)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:5662
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsConnection_GetStats";

   --* \brief Gets the URL of the currently connected server.
   -- *
   -- * Copies in the given buffer, the connected server's Url. If the buffer is
   -- * too small, an error is returned.
   -- *
   -- * @param nc the pointer to the #natsConnection object.
   -- * @param buffer the buffer in which the URL is copied.
   -- * @param bufferSize the size of the buffer.
   --

   function natsConnection_GetConnectedUrl
     (nc         : access natsConnection;
      buffer     : Interfaces.C.Strings.chars_ptr;
      bufferSize : size_t)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:5674
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsConnection_GetConnectedUrl";

   --* \brief Gets the server Id.
   -- *
   -- * Copies in the given buffer, the connected server's Id. If the buffer is
   -- * too small, an error is returned.
   -- *
   -- * @param nc the pointer to the #natsConnection object.
   -- * @param buffer the buffer in which the server id is copied.
   -- * @param bufferSize the size of the buffer.
   --

   function natsConnection_GetConnectedServerId
     (nc         : access natsConnection;
      buffer     : Interfaces.C.Strings.chars_ptr;
      bufferSize : size_t)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:5686
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsConnection_GetConnectedServerId";

   --* \brief Gets the server name.
   -- *
   -- * Copies in the given buffer, the connected server's name, as reported by
   -- * the server in the `INFO` protocol (the `server_name` field). If the buffer
   -- * is too small, an error is returned.
   -- *
   -- * \note Servers prior to v2.0.0 do not report a name. In this case, the
   -- * buffer is set to the empty string and #NATS_OK is returned.
   -- *
   -- * @param nc the pointer to the #natsConnection object.
   -- * @param buffer the buffer in which the server name is copied.
   -- * @param bufferSize the size of the buffer.
   --

   function natsConnection_GetConnectedServerName
     (nc         : access natsConnection;
      buffer     : Interfaces.C.Strings.chars_ptr;
      bufferSize : size_t)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:5702
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsConnection_GetConnectedServerName";

   --* \brief Returns the list of server URLs known to this connection.
   -- *
   -- * Returns the list of known servers, including additional servers
   -- * discovered after a connection has been established (with servers
   -- * version 0.9.2 and above).
   -- *
   -- * No credential information is included in any of the server URLs
   -- * returned by this call.<br>
   -- * If you want to use any of these URLs to connect to a server that
   -- * requires authentication, you will need to use #natsOptions_SetUserInfo
   -- * or #natsOptions_SetToken.
   -- *
   -- * \note The user is responsible for freeing the memory of the returned array.
   -- *
   -- * @param nc the pointer to the #natsConnection object.
   -- * @param servers the location where to store the pointer to the array
   -- * of server URLs.
   -- * @param count the location where to store the number of elements of the
   -- * returned array.
   --

   function natsConnection_GetServers
     (nc : access natsConnection; servers : System.Address; count : access int)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:5725
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsConnection_GetServers";

   --* \brief Returns the list of discovered server URLs.
   -- *
   -- * Unlike #natsConnection_GetServers, this function only returns
   -- * the list of servers that have been discovered after the a connection
   -- * has been established (with servers version 0.9.2 and above).
   -- *
   -- * No credential information is included in any of the server URLs
   -- * returned by this call.<br>
   -- * If you want to use any of these URLs to connect to a server that
   -- * requires authentication, you will need to use #natsOptions_SetUserInfo
   -- * or #natsOptions_SetToken.
   -- *
   -- * \note The user is responsible for freeing the memory of the returned array.
   -- *
   -- * @param nc the pointer to the #natsConnection object.
   -- * @param servers the location where to store the pointer to the array
   -- * of server URLs.
   -- * @param count the location where to store the number of elements of the
   -- * returned array.
   --

   function natsConnection_GetDiscoveredServers
     (nc : access natsConnection; servers : System.Address; count : access int)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:5748
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsConnection_GetDiscoveredServers";

   --* \brief Gets the last connection error.
   -- *
   -- * Returns the last known error as a 'natsStatus' and the location to the
   -- * null-terminated error string.
   -- *
   -- * \deprecated Returns an internal pointer, with potential for race conditions.
   -- * Please use natsConnection_ReadLastError instead.
   -- *
   -- * \warning The returned string is owned by the connection object and must not
   -- * be freed.
   -- *
   -- * @param nc the pointer to the #natsConnection object.
   -- * @param lastError the location where the pointer to the connection's last
   -- * error string is copied.
   --

   function natsConnection_GetLastError
     (nc : access natsConnection; lastError : System.Address)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:5767
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsConnection_GetLastError";

   --* \brief Read the last connection error into a user provided buffer.
   -- *
   -- * Returns the last known error as a 'natsStatus' and copies the description
   -- * into a user-provided buffer. If the buffer is too small, the error is
   -- * truncated.
   -- *
   -- * @param nc the pointer to the #natsConnection object.
   -- * @param buf buffer to receive the error string. If NULL, nothing will be
   -- * copied, only the status returned
   -- * @param n size of the buffer. If 0, nothing will be copied, only the status
   -- * returned
   -- *
   -- * \note This deprecates #natsConnection_GetLastError.
   -- *
   -- * \note If n is greater than 0, the buffer will be null-terminated. If the
   -- * message does not fit in the buffer, the last 3 characters will be replaced
   -- * with "..."".
   -- *
   -- * \note We recommend a buffer size of at least 256 bytes. There is currently no
   -- * way for the user to obtain the length of the full error string, without
   -- * supplying a buffer large enough to fit it.
   --

   function natsConnection_ReadLastError
     (nc  : access natsConnection;
      buf : Interfaces.C.Strings.chars_ptr;
      n   : size_t)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:5792
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsConnection_ReadLastError";

   --* \brief Gets the current client ID assigned by the server.
   -- *
   -- * Returns the client ID assigned by the server to which the client is
   -- * currently connected to.
   -- *
   -- * \note The value may change if the client reconnects.
   -- *
   -- * This function returns #NATS_NO_SERVER_SUPPORT if the server's version
   -- * is less than 1.2.0.
   -- *
   -- * @param nc the pointer to the #natsConnection object.
   -- * @param cid the location where to store the client ID.
   --

   function natsConnection_GetClientID
     (nc : access natsConnection; cid : access Interfaces.Unsigned_64)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:5808
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsConnection_GetClientID";

   --* \brief Drains the connection with default timeout.
   -- *
   -- * Drain will put a connection into a drain state. All subscriptions will
   -- * immediately be put into a drain state. Upon completion, the publishers
   -- * will be drained and can not publish any additional messages. Upon draining
   -- * of the publishers, the connection will be closed. Use the #natsOptions_SetClosedCB()
   -- * option to know when the connection has moved from draining to closed.
   -- *
   -- * This call uses a default drain timeout of 30 seconds.
   -- *
   -- * \warning This function does not block waiting for the draining operation
   -- * to complete.
   -- *
   -- * @see natsOptions_SetClosedCB
   -- * @see natsConnection_DrainTimeout
   -- *
   -- * @param nc the pointer to the #natsConnection object.
   --

   function natsConnection_Drain
     (nc : access natsConnection)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:5829
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsConnection_Drain";

   --* \brief Drains the connection with given timeout.
   -- *
   -- * Identical to #natsConnection_Drain but the timeout can be specified here.
   -- *
   -- * The value is expressed in milliseconds. Zero or negative value means
   -- * that the operation will not timeout.
   -- *
   -- * \warning This function does not block waiting for the draining operation
   -- * to complete.
   -- *
   -- * @see natsOptions_SetClosedCB
   -- * @see natsConnection_Drain
   -- *
   -- * @param nc the pointer to the #natsConnection object.
   -- * @param timeout the allowed time for a drain operation to complete, expressed
   -- * in milliseconds.
   --

   function natsConnection_DrainTimeout
     (nc : access natsConnection; timeout : Interfaces.Integer_64)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:5849
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsConnection_DrainTimeout";

   --* \brief Signs any 'message' using the connection's user credentials.
   -- *
   -- * The connection must have been created with the #natsOptions_SetUserCredentialsFromFiles.
   -- *
   -- * This call will sign the given message with the private key extracted through
   -- * the user credentials file(s).
   -- *
   -- * @param nc the pointer to the #natsConnection object.
   -- * @param message the byte array to sign.
   -- * @param messageLen the length of the given byte array.
   -- * @param sig an array of 64 bytes in which the signature will be copied.
   --

   function natsConnection_Sign
     (nc         : access natsConnection;
      message    : access unsigned_char;
      messageLen : int;
      sig        : access unsigned_char)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:5864
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsConnection_Sign";

   --* \brief Returns the client's IP address as reported by the server.
   -- *
   -- * When a connection is created to the server, the server identifies
   -- * the connection's remote IP address and return it back to the client.
   -- *
   -- * \note The user is responsible for freeing the memory allocated for the
   -- * returned client IP address string.
   -- *
   -- * \note This is supported on servers >= version 2.1.6. Calling
   -- * #natsConnection_GetClientIP() with server below this version will
   -- * return the #NATS_NO_SERVER_SUPPORT error.
   -- *
   -- * @see natsConnection_GetLocalIPAndPort to get the local IP and port instead.
   -- * @see natsConnection_GetRemoteIPAndPort to get the remote (server) IP and port instead.
   -- *
   -- * @param nc the pointer to the #natsConnection object.
   -- * @param ip the memory location where to store the client's IP string.
   -- * The user is responsible for freeing this memory.
   --

   function natsConnection_GetClientIP
     (nc : access natsConnection; ip : System.Address)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:5888
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsConnection_GetClientIP";

   --* \brief Returns the name of this connection.
   -- *
   -- * Returns the name of the connection set with the option #natsOptions_SetName,
   -- * or `NULL` if none were set.
   -- *
   -- * \warning The returned string is owned by the connection and MUST NOT be freed.
   -- * The returned string should be copied if it is needed past the connection's
   -- * lifetime.
   -- *
   -- * @see natsOptions_SetName
   -- *
   -- * @param nc the pointer to the #natsConnection object.
   --

   function natsConnection_GetName
     (nc : access natsConnection)
      return Interfaces.C.Strings.chars_ptr  -- nats/nats.h:5904
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsConnection_GetName";

   --* \brief Returns the round trip time between this client and the server.
   -- *
   -- * The value returned is in nanoseconds.
   -- *
   -- * \note If the library is currently trying to reconnect, this call will
   -- * return #NATS_CONNECTION_DISCONNECTED.
   -- *
   -- * @param nc the pointer to the #natsConnection object.
   -- * @param rtt the memory location where to store the rtt.
   --

   function natsConnection_GetRTT
     (nc : access natsConnection; rtt : access Interfaces.Integer_64)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:5917
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsConnection_GetRTT";

   --* \brief Returns if the connection to current server supports headers.
   -- *
   -- * Returns NATS_OK if the server this client is currently connected to
   -- * supports headers, NATS_NO_SERVER_SUPPORT otherwise.
   -- *
   -- * @param nc the pointer to the #natsConnection object.
   --

   function natsConnection_HasHeaderSupport
     (nc : access natsConnection)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:5927
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsConnection_HasHeaderSupport";

   --* \brief Returns the connection local IP and port.
   -- *
   -- * Unlike #natsConnection_GetClientIP, this function returns the
   -- * connection's local IP and port.
   -- *
   -- * \note The user is responsible for freeing the memory allocated
   -- * for the returned IP string.
   -- *
   -- * @see natsConnection_GetRemoteIPAndPort to get the remote IP and port instead.
   -- *
   -- * @param nc the pointer of the #natsConnection object.
   -- * @param ip the memory location where to store the local IP string.
   -- * The user is responsible for freeing this memory.
   -- * @param port the memory location where to store the local port.
   -- *
   -- * @return #NATS_OK on success.
   -- * @return #NATS_CONNECTION_DISCONNECTED if disconnected.
   -- * @return #NATS_CONNECTION_CLOSED if connection is closed.
   -- * @return #NATS_SYS_ERROR if a system error getting the IP and port occurred.
   -- * @return #NATS_NO_MEMORY if the library was unable to allocate memory for the returned IP string.
   --

   function natsConnection_GetLocalIPAndPort
     (nc : access natsConnection; ip : System.Address; port : access int)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:5951
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsConnection_GetLocalIPAndPort";

   --* \brief Returns the connection remote IP and port.
   -- *
   -- * Returns the IP and port of the server this connection is currently
   -- * connected to, as seen from the connection's socket.
   -- *
   -- * \note If the connection goes through a proxy (see #natsOptions_SetProxyConnHandler),
   -- * the returned IP and port are the proxy's, not the NATS server's.
   -- *
   -- * \note The user is responsible for freeing the memory allocated
   -- * for the returned IP string.
   -- *
   -- * @see natsConnection_GetLocalIPAndPort to get the local IP and port instead.
   -- *
   -- * @param nc the pointer of the #natsConnection object.
   -- * @param ip the memory location where to store the remote IP string.
   -- * The user is responsible for freeing this memory.
   -- * @param port the memory location where to store the remote port.
   -- *
   -- * @return #NATS_OK on success.
   -- * @return #NATS_CONNECTION_DISCONNECTED if disconnected.
   -- * @return #NATS_CONNECTION_CLOSED if connection is closed.
   -- * @return #NATS_SYS_ERROR if a system error getting the IP and port occurred.
   -- * @return #NATS_NO_MEMORY if the library was unable to allocate memory for the returned IP string.
   --

   function natsConnection_GetRemoteIPAndPort
     (nc : access natsConnection; ip : System.Address; port : access int)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:5978
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsConnection_GetRemoteIPAndPort";

   --* \brief Closes the connection.
   -- *
   -- * Closes the connection to the server. This call will release all blocking
   -- * calls, such as #natsConnection_Flush() and #natsSubscription_NextMsg().
   -- * The connection object is still usable until the call to
   -- * #natsConnection_Destroy().
   -- *
   -- * @param nc the pointer to the #natsConnection object.
   --

   procedure natsConnection_Close
     (nc : access natsConnection)  -- nats/nats.h:5990
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsConnection_Close";

   --* \brief Destroys the connection object.
   -- *
   -- * Destroys the connection object, freeing up memory.
   -- * If not already done, this call first closes the connection to the server.
   -- *
   -- * @param nc the pointer to the #natsConnection object.
   --

   procedure natsConnection_Destroy
     (nc : access natsConnection)  -- nats/nats.h:6000
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsConnection_Destroy";

   --* @}
   -- end of connMgtGroup
   --* \defgroup connPubGroup Publishing
   -- *
   -- *  Publishing functions
   -- *  @{
   --

   --* \brief Publishes data on a subject.
   -- *
   -- * Publishes the data argument to the given subject. The data argument is left
   -- * untouched and needs to be correctly interpreted on the receiver.
   -- *
   -- * \note Unless the connection is created with the #natsOptions_SetSendAsap, the data
   -- * is added to an internal buffer. If the buffer is considered full, then it is written
   -- * to the TCP socket within this function, otherwise, the connection's flusher thread is
   -- * notified. In order to maximize throughput, that thread tries to gather more data from
   -- * future publish calls before writing to the TCP socket. This has an impact on latency.
   -- * If latency is more important, use #natsConnection_Send instead.
   -- *
   -- * @param nc the pointer to the #natsConnection object.
   -- * @param subj the subject the data is sent to.
   -- * @param data the data to be sent, can be `NULL`.
   -- * @param dataLen the length of the data to be sent.
   --

   function natsConnection_Publish
     (nc      : access natsConnection;
      subj    : Interfaces.C.Strings.chars_ptr;
      data    : System.Address;
      dataLen : int)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:6028
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsConnection_Publish";

   --* \brief Publishes a string on a subject.
   -- *
   -- * Convenient function to publish a string. This call is equivalent to:
   -- *
   -- * \code{.c}
   -- * const char* myString = "hello";
   -- *
   -- * natsConnection_Publish(nc, subj, (const void*) myString, (int) strlen(myString));
   -- * \endcode
   -- *
   -- * See #natsConnection_Publish note regarding when the data is sent.
   -- *
   -- * @param nc the pointer to the #natsConnection object.
   -- * @param subj the subject the data is sent to.
   -- * @param str the string to be sent.
   --

   function natsConnection_PublishString
     (nc   : access natsConnection;
      subj : Interfaces.C.Strings.chars_ptr;
      str  : Interfaces.C.Strings.chars_ptr)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:6048
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsConnection_PublishString";

   --* \brief Publishes a message on a subject.
   -- *
   -- * Publishes the #natsMsg, which includes the subject, an optional reply and
   -- * optional data.
   -- *
   -- * See #natsConnection_Publish note regarding when the data is sent.
   -- *
   -- * @see #natsMsg_Create()
   -- *
   -- * @param nc the pointer to the #natsConnection object.
   -- * @param msg the pointer to the #natsMsg object to send.
   --

   function natsConnection_PublishMsg
     (nc : access natsConnection; msg : access natsMsg)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:6064
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsConnection_PublishMsg";

   --* \brief Publishes data on a subject expecting replies on the given reply.
   -- *
   -- * Publishes the data argument to the given subject expecting a response on
   -- * the reply subject. Use #natsConnection_Request() for automatically waiting
   -- * for a response inline.
   -- *
   -- * See #natsConnection_Publish note regarding when the data is sent.
   -- *
   -- * @param nc the pointer to the #natsConnection object.
   -- * @param subj the subject the request is sent to.
   -- * @param reply the reply on which responses are expected.
   -- * @param data the data to be sent, can be `NULL`.
   -- * @param dataLen the length of the data to be sent.
   --

   function natsConnection_PublishRequest
     (nc      : access natsConnection;
      subj    : Interfaces.C.Strings.chars_ptr;
      reply   : Interfaces.C.Strings.chars_ptr;
      data    : System.Address;
      dataLen : int)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:6081
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsConnection_PublishRequest";

   --* \brief Publishes a string on a subject expecting replies on the given reply.
   -- *
   -- * Convenient function to publish a request as a string. This call is
   -- * equivalent to:
   -- *
   -- * \code{.c}
   -- * const char* myString = "hello";
   -- *
   -- * natsPublishRequest(nc, subj, reply, (const void*) myString, (int) strlen(myString));
   -- * \endcode
   -- *
   -- * See #natsConnection_Publish note regarding when the data is sent.
   -- *
   -- * @param nc the pointer to the #natsConnection object.
   -- * @param subj the subject the request is sent to.
   -- * @param reply the reply on which responses are expected.
   -- * @param str the string to send.
   --

   function natsConnection_PublishRequestString
     (nc    : access natsConnection;
      subj  : Interfaces.C.Strings.chars_ptr;
      reply : Interfaces.C.Strings.chars_ptr;
      str   : Interfaces.C.Strings.chars_ptr)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:6103
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsConnection_PublishRequestString";

   --* \brief Sends a request and waits for a reply.
   -- *
   -- * Sends a request payload and delivers the first response message,
   -- * or an error, including a timeout if no message was received properly.
   -- *
   -- * \note See #natsConnection_Publish note regarding how data is normally
   -- * sent to the server. However, this call causes the internal buffer (along
   -- * with this data) to be written to the server within this call. The rationale
   -- * is that we don't want the connection to wait for more data to be sent, but
   -- * instead for the request to be sent as soon as possible so that the latency
   -- * waiting for the reply is reduced to a minimum.
   -- *
   -- * \warning If connected to a NATS Server v2.2.0+ with no responder running
   -- * when the request is received, this call will return a #NATS_NO_RESPONDERS error.
   -- *
   -- * @param replyMsg the location where to store the pointer to the received
   -- * #natsMsg reply.
   -- * @param nc the pointer to the #natsConnection object.
   -- * @param subj the subject the request is sent to.
   -- * @param data the data of the request, can be `NULL`.
   -- * @param dataLen the length of the data to send.
   -- * @param timeout in milliseconds, before this call returns #NATS_TIMEOUT
   -- * if no response is received in this allotted time.
   --

   function natsConnection_Request
     (replyMsg : System.Address;
      nc       : access natsConnection;
      subj     : Interfaces.C.Strings.chars_ptr;
      data     : System.Address;
      dataLen  : int;
      timeout  : Interfaces.Integer_64)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:6131
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsConnection_Request";

   --* \brief Sends a request (as a string) and waits for a reply.
   -- *
   -- * Convenient function to send a request as a string. This call is
   -- * equivalent to:
   -- *
   -- * \code{.c}
   -- * const char* myString = "hello";
   -- *
   -- * natsConnection_Request(replyMsg, nc, subj, (const void*) myString, (int) strlen(myString));
   -- * \endcode
   -- *
   -- * See #natsConnection_Request note regarding when data is sent.
   -- *
   -- * \warning See warning about no responders in #natsConnection_Request().
   -- *
   -- * @param replyMsg the location where to store the pointer to the received
   -- * #natsMsg reply.
   -- * @param nc the pointer to the #natsConnection object.
   -- * @param subj the subject the request is sent to.
   -- * @param str the string to send.
   -- * @param timeout in milliseconds, before this call returns #NATS_TIMEOUT
   -- * if no response is received in this allotted time.
   --

   function natsConnection_RequestString
     (replyMsg : System.Address;
      nc       : access natsConnection;
      subj     : Interfaces.C.Strings.chars_ptr;
      str      : Interfaces.C.Strings.chars_ptr;
      timeout  : Interfaces.Integer_64)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:6158
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsConnection_RequestString";

   --* \brief Sends a request based on the given `requestMsg` and waits for a reply.
   -- *
   -- * Similar to #natsConnection_Request but uses `requestMsg` to extract subject,
   -- * and payload to send.
   -- *
   -- * See #natsConnection_Request note regarding when data is sent.
   -- *
   -- * \warning See warning about no responders in #natsConnection_Request().
   -- *
   -- * @param replyMsg the location where to store the pointer to the received
   -- * #natsMsg reply.
   -- * @param nc the pointer to the #natsConnection object.
   -- * @param requestMsg the message used for the request.
   -- * @param timeout in milliseconds, before this call returns #NATS_TIMEOUT
   -- * if no response is received in this allotted time.
   --

   function natsConnection_RequestMsg
     (replyMsg   : System.Address;
      nc         : access natsConnection;
      requestMsg : access natsMsg;
      timeout    : Interfaces.Integer_64)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:6179
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsConnection_RequestMsg";

   --* \brief Sends data on a subject with reduced latency.
   -- *
   -- * This is similar to #natsConnection_Publish but the data is written to
   -- * the TCP socket within this function.
   -- *
   -- * See #natsConnection_Publish note for more information about how
   -- * data is normally sent to the server.
   -- *
   -- * \note The data is still added to the internal buffer and is written to the
   -- * socket from the function itself. It means that if the application mixes "publish"
   -- * and "send" calls, it is possible that the "send" function writes a much bigger buffer
   -- * than the data it is trying to send. In other words, this function doe not
   -- * send the data out-of-order with regards to the "publish" calls.
   -- *
   -- * @see natsConnection_SendMsg
   -- * @see natsConnection_SendRequest
   -- *
   -- * @param nc the pointer to the #natsConnection object.
   -- * @param subj the subject the data is sent to.
   -- * @param data the data to send, can be `NULL`.
   -- * @param dataLen the length of the data to send.
   --

   function natsConnection_Send
     (nc      : access natsConnection;
      subj    : Interfaces.C.Strings.chars_ptr;
      data    : System.Address;
      dataLen : int)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:6205
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsConnection_Send";

   --* \brief Sends a message with reduced latency.
   -- *
   -- * This is similar to #natsConnection_Send but uses a #natsMsg which
   -- * includes the subject, an optional reply and optional data.
   -- *
   -- * This is needed if the application wants to send a message with headers.
   -- *
   -- * See #natsConnection_Send for more details.
   -- *
   -- * @see natsConnection_Send
   -- * @see natsConnection_SendRequest
   -- *
   -- * @param nc the pointer to the #natsConnection object.
   -- * @param msg the #natsMsg to send.
   --

   function natsConnection_SendMsg
     (nc : access natsConnection; msg : access natsMsg)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:6224
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsConnection_SendMsg";

   --* \brief Sends data with a reply subject with reduced latency.
   -- *
   -- * This is similar to #natsConnection_Send but requires a reply subject.
   -- *
   -- * See #natsConnection_Send for more details.
   -- *
   -- * @see natsConnection_Send
   -- * @see natsConnection_SendMsg
   -- *
   -- * @param nc the pointer to the #natsConnection object.
   -- * @param subj the subject the request is sent to.
   -- * @param reply the reply subject for this message.
   -- * @param data the data of the request, can be `NULL`.
   -- * @param dataLen the length of the data to send.
   --

   function natsConnection_SendRequest
     (nc      : access natsConnection;
      subj    : Interfaces.C.Strings.chars_ptr;
      reply   : Interfaces.C.Strings.chars_ptr;
      data    : System.Address;
      dataLen : int)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:6242
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsConnection_SendRequest";

   --* @}
   -- end of connPubGroup
   --* \defgroup connSubGroup Subscribing
   -- *
   -- *  Subscribing functions.
   -- *  @{
   --

   --* \brief Creates an asynchronous subscription.
   -- *
   -- * Expresses interest in the given subject. The subject can have wildcards
   -- * (see \ref wildcardsGroup). Messages will be delivered to the associated
   -- * #natsMsgHandler.
   -- *
   -- * @param sub the location where to store the pointer to the newly created
   -- * #natsSubscription object.
   -- * @param nc the pointer to the #natsConnection object.
   -- * @param subject the subject this subscription is created for.
   -- * @param cb the #natsMsgHandler callback.
   -- * @param cbClosure a pointer to an user defined object (can be `NULL`). See
   -- * the #natsMsgHandler prototype.
   --

   function natsConnection_Subscribe
     (sub       : System.Address;
      nc        : access natsConnection;
      subject   : Interfaces.C.Strings.chars_ptr;
      cb        : natsMsgHandler;
      cbClosure : System.Address)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:6268
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsConnection_Subscribe";

   --* \brief Creates an asynchronous subscription with a timeout.
   -- *
   -- * Expresses interest in the given subject. The subject can have wildcards
   -- * (see \ref wildcardsGroup). Messages will be delivered to the associated
   -- * #natsMsgHandler.
   -- *
   -- * If no message is received by the given timeout (in milliseconds), the
   -- * message handler is invoked with a `NULL` message.<br>
   -- * You can then destroy the subscription in the callback, or simply
   -- * return, in which case, the message handler will fire again when a
   -- * message is received or the subscription times-out again.
   -- *
   -- * \note Receiving a message reset the timeout. Until all pending messages
   -- * are processed, no timeout will occur. The timeout starts when the
   -- * message handler for the last pending message returns.
   -- *
   -- * \warning If you reuse message handler code between subscriptions with
   -- * and without timeouts, keep in mind that the message passed in the
   -- * message handler may be `NULL`.
   -- *
   -- * @param sub the location where to store the pointer to the newly created
   -- * #natsSubscription object.
   -- * @param nc the pointer to the #natsConnection object.
   -- * @param subject the subject this subscription is created for.
   -- * @param timeout the interval (in milliseconds) after which, if no message
   -- * is received, the message handler is invoked with a `NULL` message.
   -- * @param cb the #natsMsgHandler callback.
   -- * @param cbClosure a pointer to an user defined object (can be `NULL`). See
   -- * the #natsMsgHandler prototype.
   --

   function natsConnection_SubscribeTimeout
     (sub       : System.Address;
      nc        : access natsConnection;
      subject   : Interfaces.C.Strings.chars_ptr;
      timeout   : Interfaces.Integer_64;
      cb        : natsMsgHandler;
      cbClosure : System.Address)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:6303
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsConnection_SubscribeTimeout";

   --* \brief Creates a synchronous subscription.
   -- *
   -- * Similar to #natsConnection_Subscribe, but creates a synchronous subscription
   -- * that can be polled via #natsSubscription_NextMsg().
   -- *
   -- * @param sub the location where to store the pointer to the newly created
   -- * #natsSubscription object.
   -- * @param nc the pointer to the #natsConnection object.
   -- * @param subject the subject this subscription is created for.
   --

   function natsConnection_SubscribeSync
     (sub     : System.Address;
      nc      : access natsConnection;
      subject : Interfaces.C.Strings.chars_ptr)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:6318
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsConnection_SubscribeSync";

   --* \brief Creates an asynchronous queue subscriber.
   -- *
   -- * Creates an asynchronous queue subscriber on the given subject.
   -- * All subscribers with the same queue name will form the queue group and
   -- * only one member of the group will be selected to receive any given
   -- * message asynchronously.
   -- *
   -- * @param sub the location where to store the pointer to the newly created
   -- * #natsSubscription object.
   -- * @param nc the pointer to the #natsConnection object.
   -- * @param subject the subject this subscription is created for.
   -- * @param queueGroup the name of the group.
   -- * @param cb the #natsMsgHandler callback.
   -- * @param cbClosure a pointer to an user defined object (can be `NULL`). See
   -- * the #natsMsgHandler prototype.
   -- *
   --

   function natsConnection_QueueSubscribe
     (sub        : System.Address;
      nc         : access natsConnection;
      subject    : Interfaces.C.Strings.chars_ptr;
      queueGroup : Interfaces.C.Strings.chars_ptr;
      cb         : natsMsgHandler;
      cbClosure  : System.Address)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:6339
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsConnection_QueueSubscribe";

   --* \brief Creates an asynchronous queue subscriber with a timeout.
   -- *
   -- * Creates an asynchronous queue subscriber on the given subject.
   -- * All subscribers with the same queue name will form the queue group and
   -- * only one member of the group will be selected to receive any given
   -- * message asynchronously.
   -- *
   -- * If no message is received by the given timeout (in milliseconds), the
   -- * message handler is invoked with a `NULL` message.<br>
   -- * You can then destroy the subscription in the callback, or simply
   -- * return, in which case, the message handler will fire again when a
   -- * message is received or the subscription times-out again.
   -- *
   -- * \note Receiving a message reset the timeout. Until all pending messages
   -- * are processed, no timeout will occur. The timeout starts when the
   -- * message handler for the last pending message returns.
   -- *
   -- * \warning If you reuse message handler code between subscriptions with
   -- * and without timeouts, keep in mind that the message passed in the
   -- * message handler may be `NULL`.
   -- *
   -- * @param sub the location where to store the pointer to the newly created
   -- * #natsSubscription object.
   -- * @param nc the pointer to the #natsConnection object.
   -- * @param subject the subject this subscription is created for.
   -- * @param queueGroup the name of the group.
   -- * @param timeout the interval (in milliseconds) after which, if no message
   -- * is received, the message handler is invoked with a `NULL` message.
   -- * @param cb the #natsMsgHandler callback.
   -- * @param cbClosure a pointer to an user defined object (can be `NULL`). See
   -- * the #natsMsgHandler prototype.
   --

   function natsConnection_QueueSubscribeTimeout
     (sub        : System.Address;
      nc         : access natsConnection;
      subject    : Interfaces.C.Strings.chars_ptr;
      queueGroup : Interfaces.C.Strings.chars_ptr;
      timeout    : Interfaces.Integer_64;
      cb         : natsMsgHandler;
      cbClosure  : System.Address)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:6376
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsConnection_QueueSubscribeTimeout";

   --* \brief Creates a synchronous queue subscriber.
   -- *
   -- * Similar to #natsConnection_QueueSubscribe, but creates a synchronous
   -- * subscription that can be polled via #natsSubscription_NextMsg().
   -- *
   -- * @param sub the location where to store the pointer to the newly created
   -- * #natsSubscription object.
   -- * @param nc the pointer to the #natsConnection object.
   -- * @param subject the subject this subscription is created for.
   -- * @param queueGroup the name of the group.
   --

   function natsConnection_QueueSubscribeSync
     (sub        : System.Address;
      nc         : access natsConnection;
      subject    : Interfaces.C.Strings.chars_ptr;
      queueGroup : Interfaces.C.Strings.chars_ptr)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:6392
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsConnection_QueueSubscribeSync";

   --* @}
   -- end of connSubGroup
   --* @}
   -- end of connGroup
   --* \defgroup subGroup Subscription
   -- *
   -- *  NATS Subscriptions.
   -- *  @{
   --

   --* \brief Enables the No Delivery Delay mode.
   -- *
   -- * By default, messages that arrive are not immediately delivered. This
   -- * generally improves performance. However, in case of request-reply,
   -- * this delay has a negative impact. In such case, call this function
   -- * to have the subscriber be notified immediately each time a message
   -- * arrives.
   -- *
   -- * @param sub the pointer to the #natsSubscription object.
   -- *
   -- * \deprecated No longer needed. Will be removed in the future.
   --

   function natsSubscription_NoDeliveryDelay
     (sub : access natsSubscription)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:6418
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsSubscription_NoDeliveryDelay";

   --* \brief Returns the next available message.
   -- *
   -- * Return the next message available to a synchronous subscriber or block until
   -- * one is available.
   -- * A timeout (expressed in milliseconds) can be used to return when no message
   -- * has been delivered. If the value is zero, then this call will not wait and
   -- * return the next message that was pending in the client, and #NATS_TIMEOUT
   -- * otherwise.
   -- *
   -- * \note If you create a subscription for a subject used as the reply subject
   -- * of a #natsConnection_PublishRequest call (or any of its variant), and there
   -- * are no responders for the request subject, NATS Servers v2.2.0+ will return
   -- * an empty message with a header "Status" and value "503". The library v2.2.0
   -- * until v2.4.1 would return this message to the user, which was wrong.<br>
   -- * The library now returns no message and #NATS_NO_RESPONDERS status.
   -- *
   -- * @param nextMsg the location where to store the pointer to the next available
   -- * message.
   -- * @param sub the pointer to the #natsSubscription object.
   -- * @param timeout time, in milliseconds, after which this call will return
   -- * #NATS_TIMEOUT if no message is available.
   --

   function natsSubscription_NextMsg
     (nextMsg : System.Address;
      sub     : access natsSubscription;
      timeout : Interfaces.Integer_64)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:6443
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsSubscription_NextMsg";

   --* \brief Unsubscribes.
   -- *
   -- * Removes interest on the subject. Asynchronous subscription may still have
   -- * a callback in progress, in that case, the subscription will still be valid
   -- * until the callback returns.
   -- *
   -- * @param sub the pointer to the #natsSubscription object.
   --

   function natsSubscription_Unsubscribe
     (sub : access natsSubscription)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:6455
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsSubscription_Unsubscribe";

   --* \brief Auto-Unsubscribes.
   -- *
   -- * This call issues an automatic #natsSubscription_Unsubscribe that is
   -- * processed by the server when 'max' messages have been received.
   -- * This can be useful when sending a request to an unknown number
   -- * of subscribers.
   -- *
   -- * @param sub the pointer to the #natsSubscription object.
   -- * @param max the maximum number of message you want this subscription
   -- * to receive.
   --

   function natsSubscription_AutoUnsubscribe
     (sub : access natsSubscription; max : int)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:6469
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsSubscription_AutoUnsubscribe";

   --* \brief Gets the number of pending messages.
   -- *
   -- * Returns the number of queued messages in the client for this subscription.
   -- *
   -- * \deprecated Use #natsSubscription_GetPending instead.
   -- *
   -- * @param sub the pointer to the #natsSubscription object.
   -- * @param queuedMsgs the location where to store the number of queued messages.
   --

   function natsSubscription_QueuedMsgs
     (sub        : access natsSubscription;
      queuedMsgs : access Interfaces.Unsigned_64)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:6481
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsSubscription_QueuedMsgs";

   --* \brief Returns the connection that created this subscription.
   -- *
   -- * Returns the connection that created this subscription. This is the case even
   -- * if the subscription itself is no longer valid, say after #natsSubscription_Unsubscribe.
   -- *
   -- * \note The pointer to the returned #natsConnection object is guaranteed to
   -- * be valid at least until the #natsSubscription itself is destroyed. It can
   -- * still be valid if the #natsConnection has not yet been destroyed.
   -- *
   -- * @param sub the pointer to the #natsSubscription object.
   --

   function natsSubscription_GetConnection
     (sub : access natsSubscription)
      return access natsConnection  -- nats/nats.h:6495
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsSubscription_GetConnection";

   --* \brief Gets the subscription id.
   -- *
   -- * Returns the id of the given subscription.
   -- *
   -- * \note Invalid or closed subscriptions will cause a value of 0 to be returned.
   -- *
   -- * @param sub the pointer to the #natsSubscription object.
   --

   function natsSubscription_GetID
     (sub : access natsSubscription)
      return Interfaces.Integer_64  -- nats/nats.h:6506
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsSubscription_GetID";

   --* \brief Gets the subject name.
   -- *
   -- * Returns the subject of the given subscription.
   -- *
   -- * \note Invalid or closed subscriptions will cause a value of NULL to be returned.
   -- *
   -- * \warning The string belongs to the subscription and must not be freed. Copy it if needed.
   -- *
   -- * @param sub the pointer to the #natsSubscription object.
   --

   function natsSubscription_GetSubject
     (sub : access natsSubscription)
      return Interfaces.C.Strings.chars_ptr  -- nats/nats.h:6519
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsSubscription_GetSubject";

   --* \brief Sets the limit for pending messages and bytes.
   -- *
   -- * Specifies the maximum number and size of incoming messages that can be
   -- * buffered in the library for this subscription, before new incoming messages are
   -- * dropped and #NATS_SLOW_CONSUMER status is reported to the #natsErrHandler
   -- * callback (if one has been set).
   -- *
   -- * If no limit is set at the subscription level, the limit set by #natsOptions_SetMaxPendingMsgs
   -- * before creating the connection will be used.
   -- *
   -- * \note If no option is set, there is still a default of `65536` messages and
   -- * `65536 * 1024` bytes.
   -- *
   -- * @see natsOptions_SetMaxPendingMsgs
   -- * @see natsSubscription_GetPendingLimits
   -- *
   -- * @param sub he pointer to the #natsSubscription object.
   -- * @param msgLimit the limit in number of messages that the subscription can hold.
   -- * @param bytesLimit the limit in bytes that the subscription can hold.
   --

   function natsSubscription_SetPendingLimits
     (sub : access natsSubscription; msgLimit : int; bytesLimit : int)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:6542
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsSubscription_SetPendingLimits";

   --* \brief Returns the current limit for pending messages and bytes.
   -- *
   -- * Regardless if limits have been explicitly set with #natsSubscription_SetPendingLimits,
   -- * this call will store in the provided memory locations, the limits set for
   -- * this subscription.
   -- *
   -- * \note It is possible for `msgLimit` and/or `bytesLimits` to be `NULL`, in which
   -- * case the corresponding value is obviously not stored, but the function will
   -- * not return an error.
   -- *
   -- * @see natsOptions_SetMaxPendingMsgs
   -- * @see natsSubscription_SetPendingLimits
   -- *
   -- * @param sub the pointer to the #natsSubscription object.
   -- * @param msgLimit if not `NULL`, the memory location where to store the maximum
   -- * number of pending messages for this subscription.
   -- * @param bytesLimit if not `NULL`, the memory location where to store the maximum
   -- * size of pending messages for this subscription.
   --

   function natsSubscription_GetPendingLimits
     (sub        : access natsSubscription;
      msgLimit   : access int;
      bytesLimit : access int)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:6564
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsSubscription_GetPendingLimits";

   --* \brief Returns the number of pending messages and bytes.
   -- *
   -- * Returns the total number and size of pending messages on this subscription.
   -- *
   -- * \note It is possible for `msgs` and `bytes` to be NULL, in which case the
   -- * corresponding values are obviously not stored, but the function will not return
   -- * an error.
   -- *
   -- * @param sub the pointer to the #natsSubscription object.
   -- * @param msgs if not `NULL`, the memory location where to store the number of
   -- * pending messages.
   -- * @param bytes if not `NULL`, the memory location where to store the total size of
   -- * pending messages.
   --

   function natsSubscription_GetPending
     (sub : access natsSubscription; msgs : access int; bytes : access int)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:6581
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsSubscription_GetPending";

   --* \brief Returns the number of delivered messages.
   -- *
   -- * Returns the number of delivered messages for this subscription.
   -- *
   -- * @param sub the pointer to the #natsSubscription object.
   -- * @param msgs the memory location where to store the number of
   -- * delivered messages.
   --

   function natsSubscription_GetDelivered
     (sub : access natsSubscription; msgs : access Interfaces.Integer_64)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:6592
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsSubscription_GetDelivered";

   --* \brief Returns the number of dropped messages.
   -- *
   -- * Returns the number of known dropped messages for this subscription. This happens
   -- * when a consumer is not keeping up and the library starts to drop messages
   -- * when the maximum number (and/or size) of pending messages has been reached.
   -- *
   -- * \note If the server declares the connection a slow consumer, this number may
   -- * not be valid.
   -- *
   -- * @see natsOptions_SetMaxPendingMsgs
   -- * @see natsSubscription_SetPendingLimits
   -- *
   -- * @param sub the pointer to the #natsSubscription object.
   -- * @param msgs the memory location where to store the number of dropped messages.
   --

   function natsSubscription_GetDropped
     (sub : access natsSubscription; msgs : access Interfaces.Integer_64)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:6610
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsSubscription_GetDropped";

   --* \brief Returns the maximum number of pending messages and bytes.
   -- *
   -- * Returns the maximum of pending messages and bytes seen so far.
   -- *
   -- * \note `msgs` and/or `bytes` can be NULL.
   -- *
   -- * @param sub the pointer to the #natsSubscription object.
   -- * @param msgs if not `NULL`, the memory location where to store the maximum
   -- * number of pending messages seen so far.
   -- * @param bytes if not `NULL`, the memory location where to store the maximum
   -- * number of bytes pending seen so far.
   --

   function natsSubscription_GetMaxPending
     (sub : access natsSubscription; msgs : access int; bytes : access int)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:6625
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsSubscription_GetMaxPending";

   --* \brief Clears the statistics regarding the maximum pending values.
   -- *
   -- * Clears the statistics regarding the maximum pending values.
   -- *
   -- * @param sub the pointer to the #natsSubscription object.
   --

   function natsSubscription_ClearMaxPending
     (sub : access natsSubscription)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:6634
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsSubscription_ClearMaxPending";

   --* \brief Get various statistics from this subscription.
   -- *
   -- * This is a convenient function to get several subscription's statistics
   -- * in one call.
   -- *
   -- * \note Any or all of the statistics pointers can be `NULL`.
   -- *
   -- * @see natsSubscription_GetPending
   -- * @see natsSubscription_GetMaxPending
   -- * @see natsSubscription_GetDelivered
   -- * @see natsSubscription_GetDropped
   -- *
   -- * @param sub the pointer to the #natsSubscription object.
   -- * @param pendingMsgs if not `NULL`, memory location where to store the
   -- * number of pending messages.
   -- * @param pendingBytes if not `NULL`, memory location where to store the
   -- * total size of pending messages.
   -- * @param maxPendingMsgs if not `NULL`, memory location where to store the
   -- * maximum number of pending messages seen so far.
   -- * @param maxPendingBytes if not `NULL`, memory location where to store the
   -- * maximum total size of pending messages seen so far.
   -- * @param deliveredMsgs if not `NULL`, memory location where to store the
   -- * number of delivered messages.
   -- * @param droppedMsgs if not `NULL`, memory location where to store the
   -- * number of dropped messages.
   --

   function natsSubscription_GetStats
     (sub             : access natsSubscription;
      pendingMsgs     : access int;
      pendingBytes    : access int;
      maxPendingMsgs  : access int;
      maxPendingBytes : access int;
      deliveredMsgs   : access Interfaces.Integer_64;
      droppedMsgs     : access Interfaces.Integer_64)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:6663
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsSubscription_GetStats";

   --* \brief Checks the validity of the subscription.
   -- *
   -- * Returns a boolean indicating whether the subscription is still active.
   -- * This will return false if the subscription has already been closed,
   -- * or auto unsubscribed.
   -- *
   -- * @param sub the pointer to the #natsSubscription object.
   --

   function natsSubscription_IsValid
     (sub : access natsSubscription)
      return Extensions.bool  -- nats/nats.h:6680
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsSubscription_IsValid";

   --* \brief Drains the subscription with a default timeout.
   -- *
   -- * Drain will remove interest but continue to invoke callbacks until all messages
   -- * have been processed.
   -- *
   -- * This call uses a default drain timeout of 30 seconds. See #natsSubscription_DrainTimeout
   -- * for details on behavior when timeout elapses.
   -- *
   -- * \warning This function does not block waiting for the operation
   -- * to complete. To synchronously wait, see #natsSubscription_WaitForDrainCompletion
   -- *
   -- * @see natsSubscription_DrainTimeout
   -- * @see natsSubscription_WaitForDrainCompletion
   -- * @see natsSubscription_DrainCompletionStatus
   -- *
   -- * @param sub the pointer to the #natsSubscription object.
   --

   function natsSubscription_Drain
     (sub : access natsSubscription)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:6700
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsSubscription_Drain";

   --* \brief Drains the subscription with the specified timeout.
   -- *
   -- * Drain will remove interest but continue to invoke callbacks until all messages
   -- * have been processed, or the specified timeout has elapsed. In that case, the
   -- * subscription will be forcibly closed and remaining pending messages (if any)
   -- * will not be processed.
   -- *
   -- * The timeout is expressed in milliseconds. Zero or negative value means that
   -- * the call will not timeout, but see below for more details.
   -- *
   -- * When this call returns, the UNSUBSCRIBE protocol for this subscription has
   -- * been enqueued to the outgoing connection buffer, but not sent to the server,
   -- * ensuring that this call does not block.
   -- *
   -- * The library then asynchronously ensures that this protocol is sent and waits
   -- * for a confirmation from the server. After that, it is guaranteed that no
   -- * new message for this subscription will be received and the library can proceed
   -- * with the rest of the draining.
   -- *
   -- * However, should the "flush" of the protocol fail, the library will ensure that
   -- * no new message is added to the subscription (in the event the server did not
   -- * receive the UNSUBSCRIBE protocol and still attempts to deliver messages), and
   -- * will proceed with the draining of the pending messages. Users can check the
   -- * status of the draining after it has completed by calling #natsSubscription_DrainCompletionStatus.
   -- *
   -- * If no timeout is specified (that is, value is zero or negative), a timeout
   -- * will be used for the "flush" of the protocol. Again, even in case of failure,
   -- * the draining will proceed.
   -- *
   -- * If a timeout is specified, the complete process: "flush" of the protocol
   -- * and draining of messages, must happen before the timeout elapses otherwise the
   -- * subscription will be forcibly closed, and not all message callbacks may be invoked.
   -- *
   -- * Regardless of the presence of a timeout or not, should the subscription or connection
   -- * be closed while draining occurs, the draining process will stop. The
   -- * #natsSubscription_WaitForDrainCompletion call will not report an error. To
   -- * know if an error occurred, the user can call #natsSubscription_DrainCompletionStatus
   -- * after ensuring that the drain has completed.
   -- *
   -- * \warning This function does not block waiting for the operation
   -- * to complete. To synchronously wait, see #natsSubscription_WaitForDrainCompletion
   -- *
   -- * @see natsSubscription_Drain
   -- * @see natsSubscription_WaitForDrainCompletion
   -- * @see natsSubscription_DrainCompletionStatus
   -- *
   -- * @param sub the pointer to the #natsSubscription object.
   -- * @param timeout how long to wait for the operation to complete, expressed in
   -- * milliseconds. If the timeout elapses the subscription will be closed.
   --

   function natsSubscription_DrainTimeout
     (sub : access natsSubscription; timeout : Interfaces.Integer_64)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:6753
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsSubscription_DrainTimeout";

   --* \brief Blocks until the drain operation completes.
   -- *
   -- * This function blocks until the subscription is fully drained.
   -- * Returns no error if the subscription is drained or closed, otherwise
   -- * returns the error if the subscription was not in drained mode (#NATS_ILLEGAL_STATE)
   -- * or if this subscription was not drained or closed prior to the specified
   -- * timeout (#NATS_TIMEOUT).
   -- *
   -- * The timeout is expressed in milliseconds. Zero or negative value
   -- * means that the call will not timeout.
   -- *
   -- * Note that if this call times-out, it does not mean that the drain stops.
   -- * The drain will continue until its own timeout elapses.
   -- *
   -- * @see natsSubscription_Drain
   -- * @see natsSubscription_DrainTimeout
   -- * @see natsSubscription_DrainCompletionStatus
   -- *
   -- * @param sub the pointer to the #natsSubscription object.
   -- * @param timeout how long to wait for the operation to complete, expressed in
   -- * milliseconds.
   --

   function natsSubscription_WaitForDrainCompletion
     (sub : access natsSubscription; timeout : Interfaces.Integer_64)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:6778
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsSubscription_WaitForDrainCompletion";

   --* \brief Returns the status of the drain after completion.
   -- *
   -- * Once the drain has completed, users can use this function to know if the
   -- * drain completed successfully or not.
   -- *
   -- * Possible return values (the list is not exhaustive):
   -- *
   -- * <c>NATS_OK</c> the library sent the UNSUBSCRIBE protocol and finished processing
   -- * all messages that were pending.<br>
   -- * <c>NATS_ILLEGAL_STATE</c> this call was made for a subscription that had not
   -- * started draining or the draining is still in progress.<br>
   -- * <c>NATS_INVALID_SUBSCRIPTION</c> the subscription was closed while draining,
   -- * which means that some messages may not have been processed.<br>
   -- * <c>NATS_CONNECTION_CLOSED</c> the connection was closed while draining, which
   -- * means that some messages may not have been processed.
   -- *
   -- * \note This call does not wait for the drain completion (see #natsSubscription_WaitForDrainCompletion
   -- * for that).
   -- *
   -- * @see natsSubscription_Drain
   -- * @see natsSubscription_DrainTimeout
   -- * @see natsSubscription_WaitForDrainCompletion
   -- *
   -- * @param sub the pointer to the #natsSubscription object.
   --

   function natsSubscription_DrainCompletionStatus
     (sub : access natsSubscription)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:6806
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsSubscription_DrainCompletionStatus";

   --* \brief Sets a completion callback.
   -- *
   -- * In order to make sure that an asynchronous subscription's message handler is no longer invoked once the
   -- * subscription is closed (#natsSubscription_Unsubscribe), the subscription should be closed from the
   -- * message handler itself.
   -- *
   -- * If the application closes the subscription from a different thread and immediately frees resources
   -- * needed in the message handler, there is a risk of a crash since the subscription's message handler
   -- * may still be invoked one last time or already in the process of executing.
   -- *
   -- * To address this, the user can set a callback that will be invoked after the subscription is closed and the
   -- * message handler has returned. This applies to asynchronous subscriptions using their own dispatcher or using
   -- * the library's delivery thread pool.
   -- *
   -- * \note You don't need to call this function if you are not freeing resources needed in the message handler or if
   -- * you always close the subscription from the message handler itself.
   -- *
   -- * \note If you plan on calling this function, you should do so before calling #natsSubscription_AutoUnsubscribe, since
   -- * there is a risk that the subscription be removed as soon as #natsSubscription_AutoUnsubscribe returns.
   -- *
   -- * Calling this function on a synchronous or closed subscription will return #NATS_INVALID_SUBSCRIPTION.
   -- *
   -- * @see natsOnCompleteCB
   -- *
   -- * @param sub the pointer to the #natsSubscription object
   -- * @param cb the callback to invoke when the last message of a closed subscription has been dispatched
   -- * @param closure the pointer to a user defined object (possibly `NULL`) that will be passed to the callback
   --

   function natsSubscription_SetOnCompleteCB
     (sub     : access natsSubscription;
      cb      : natsOnCompleteCB;
      closure : System.Address)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:6837
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsSubscription_SetOnCompleteCB";

   --* \brief Destroys the subscription.
   -- *
   -- * Destroys the subscription object, freeing up memory.
   -- * If not already done, this call will removes interest on the subject.
   -- *
   -- * @param sub the pointer to the #natsSubscription object to destroy.
   --

   procedure natsSubscription_Destroy
     (sub : access natsSubscription)  -- nats/nats.h:6847
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsSubscription_Destroy";

   --* @}
   -- end of subGroup
   --* \defgroup stanConnGroup Streaming Connection
   -- *
   -- * NATS Streaming Connection
   -- * @{
   --

   --* \defgroup stanConnMgtGroup Management
   -- *
   -- *  Functions related to connection management.
   -- *  @{
   --

   --* \brief Connects to a `NATS Streaming Server` using the provided options.
   -- *
   -- * Attempts to connect to a `NATS Streaming Server`.
   -- *
   -- * This call is cloning the #stanConnOptions object, if given. Once this call returns,
   -- * changes made to the `options` will not have an effect to this connection.
   -- * The `options` can however be changed prior to be passed to another
   -- * #stanConnection_Connect() call if desired.
   -- *
   -- * \note The Streaming connection does not honor the NATS Connection option
   -- * #natsOptions_SetRetryOnFailedConnect(). If you pass NATS Options with
   -- * this option enabled, no error is returned, but if the connection cannot
   -- * be established "right away", the connect call will return an error.
   -- *
   -- * \warning If connecting to a NATS Server v2.2.0+ and there is no Streaming server
   -- * listening on the connect request subject, this call will return #NATS_NO_RESPONDERS,
   -- * not #NATS_TIMEOUT.
   -- *
   -- * @see #stanConnOptions
   -- * @see #stanConnection_Destroy()
   -- *
   -- * @param sc the location where to store the pointer to the newly created
   -- * #natsConnection object.
   -- * @param clusterID the name of the cluster this connection is for.
   -- * @param clientID the client ID for this connection. Only one connection
   -- * with this ID will be accepted by the server. Use only a-zA-Z0-9_- characters.
   -- * @param options the options to use for this connection (can be `NULL`).
   --

   --* \brief Returns the underlying NATS Connection.
   -- *
   -- * This can be used if the application needs to do non streaming messaging
   -- * but does not want to create a separate NATS Connection.
   -- *
   -- * Obtain a NATS connection from a NATS streaming connection. The NATS
   -- * connection can be used to perform regular NATS operations, but it is owned
   -- * and managed by the NATS streaming connection. It cannot be closed,
   -- * which will happen when the NATS streaming connection is closed.
   -- *
   -- * \note For each call to this function, the user must call
   -- * #stanConnection_ReleaseNATSConnection() when access to the NATS Connection
   -- * is no longer needed.
   -- *
   -- * \warning The returned connection cannot be closed, drained nor destroyed.
   -- * Calling corresponding functions will have no effect or return #NATS_ILLEGAL_STATE.
   -- *
   -- * @see stanConnection_ReleaseNATSConnection()
   -- *
   -- * @param sc the pointer to the #stanConnection object.
   -- * @param nc the location where to store the pointer of the #natsConnection object.
   --

   --* \brief Releases the NATS Connection.
   -- *
   -- * This should be paired with the #stanConnection_GetNATSConnection() call.
   -- * That is, after getting a reference to the underlying NATS Connection and
   -- * once that connection is no longer needed, calling this function will
   -- * allow resources to be properly released when the streaming connection is destroyed.
   -- *
   -- * You would normally call #stanConnection_GetNATSConnection() and this function
   -- * only once.
   -- *
   -- * After the last #stanConnection_ReleaseNATSConnection() call is made, you
   -- * must no longer use the NATS Connection because if #stanConnection_Destroy()
   -- * is called, that could make the pointer to the NATS Connection invalid.
   -- *
   -- * \note If the streaming connection is closed/destroyed before the last
   -- * call to #stanConnection_ReleaseNATSConnection, the pointer to the NATS
   -- * connection will still be valid, although all calls will fail since the
   -- * connection is now closed. Calling this function will release the streaming
   -- * object allowing memory to be freed.
   -- *
   -- * @see stanConnection_GetNATSConnection
   -- *
   -- * @param sc the pointer to the #stanConnection object.
   --

   --* \brief Closes the connection.
   -- *
   -- * Closes the connection to the server. This call will release all blocking
   -- * calls. The connection object is still usable until the call to
   -- * #stanConnection_Destroy().
   -- *
   -- * \warning See warning about connecting to a NATS Server v2.2.0+ in #stanConnection_Connect().
   -- *
   -- * @param sc the pointer to the #stanConnection object.
   --

   --* \brief Destroys the connection object.
   -- *
   -- * Destroys the connection object, freeing up memory.
   -- * If not already done, this call first closes the connection to the server.
   -- *
   -- * @param sc the pointer to the #stanConnection object.
   --

   --* @}
   -- end of stanConnMgtGroup
   --* \defgroup stanConnPubGroup Publishing
   -- *
   -- *  Publishing functions
   -- *  @{
   --

   --* \brief Publishes data on a channel.
   -- *
   -- * Publishes the data argument to the given channel. The data argument is left
   -- * untouched and needs to be correctly interpreted on the receiver.
   -- *
   -- * @param sc the pointer to the #stanConnection object.
   -- * @param channel the channel name the data is sent to.
   -- * @param data the data to be sent, can be `NULL`.
   -- * @param dataLen the length of the data to be sent.
   --

   --* \brief Asynchronously publishes data on a channel.
   -- *
   -- * Publishes the data argument to the given channel. The data argument is left
   -- * untouched and needs to be correctly interpreted on the receiver.
   -- *
   -- * This function does not wait for an acknowledgment back from the server.
   -- * Instead, the library will invoke the provided callback when that acknowledgment
   -- * comes.
   -- *
   -- * In order to correlate the acknowledgment with the published message, you
   -- * can use the `ahClosure` since this will be passed to the #stanPubAckHandler
   -- * on every invocation. In other words, you should use a unique closure for
   -- * each published message.
   -- *
   -- * @param sc the pointer to the #natsConnection object.
   -- * @param channel the channel name the data is sent to.
   -- * @param data the data to be sent, can be `NULL`.
   -- * @param dataLen the length of the data to be sent.
   -- * @param ah the publish acknowledgment callback. If `NULL` the user will not
   -- * be notified of the publish result.
   -- * @param ahClosure the closure the library will pass to the `ah` callback if
   -- * one has been set.
   --

   --* @}
   -- end of stanConnPubGroup
   --* \defgroup stanConnSubGroup Subscribing
   -- *
   -- *  Subscribing functions.
   -- *  @{
   --

   --* \brief Creates a subscription.
   -- *
   -- * Expresses interest in the given subject. The subject can NOT have wildcards.
   -- * Messages will be delivered to the associated #stanMsgHandler.
   -- *
   -- * \warning See warning about connecting to a NATS Server v2.2.0+ in #stanConnection_Connect().
   -- *
   -- * @param sub the location where to store the pointer to the newly created
   -- * #natsSubscription object.
   -- * @param sc the pointer to the #natsConnection object.
   -- * @param channel the channel this subscription is created for.
   -- * @param cb the #stanMsgHandler callback.
   -- * @param cbClosure a pointer to an user defined object (can be `NULL`). See
   -- * the #stanMsgHandler prototype.
   -- * @param options the optional to further configure the subscription.
   --

   --* \brief Creates a queue subscription.
   -- *
   -- * Creates a queue subscriber on the given channel.
   -- * All subscribers with the same queue name will form the queue group and
   -- * only one member of the group will be selected to receive any given
   -- * message asynchronously.
   -- *
   -- * \warning See warning about connecting to a NATS Server v2.2.0+ in #stanConnection_Connect().
   -- *
   -- * @param sub the location where to store the pointer to the newly created
   -- * #natsSubscription object.
   -- * @param sc the pointer to the #natsConnection object.
   -- * @param channel the channel name this subscription is created for.
   -- * @param queueGroup the name of the group.
   -- * @param cb the #natsMsgHandler callback.
   -- * @param cbClosure a pointer to an user defined object (can be `NULL`). See
   -- * the #natsMsgHandler prototype.
   -- * @param options the optional options to further configure this queue subscription.
   --

   --* @}
   -- end of stanConnSubGroup
   --* @}
   -- end of stanConnGroup
   --* \defgroup stanSubGroup Streaming Subscription
   -- *
   -- *  NATS Streaming Subscriptions.
   -- *  @{
   --

   --* \brief Sets a completion callback.
   -- *
   -- * In order to make sure that an asynchronous subscription's message handler is no longer invoked once the
   -- * subscription is closed (or unsubscribed) (#stanSubscription_Close, #stanSubscription_Unsubscribe), the
   -- * subscription should be closed from the message handler itself.
   -- *
   -- * If the application closes the subscription from a different thread and immediately frees resources
   -- * needed in the message handler, there is a risk of a crash since the subscription's message handler
   -- * may still be invoked one last time or already in the process of executing.
   -- *
   -- * To address this, the user can set a callback that will be invoked after the subscription is closed and the
   -- * message handler has returned.
   -- *
   -- * \note You don't need to call this function if you are not freeing resources needed in the message handler or if
   -- * you always close the subscription from the message handler itself.
   -- *
   -- * @see natsOnCompleteCB
   -- *
   -- * @param sub the pointer to the #stanSubscription object
   -- * @param cb the callback to invoke when the last message of a closed subscription has been dispatched
   -- * @param closure the pointer to a user defined object (possibly `NULL`) that will be passed to the callback
   --

   --* \brief Acknowledge a message.
   -- *
   -- * If the subscription is created with manual acknowledgment mode (see #stanSubOptions_SetManualAckMode)
   -- * then it is the user responsibility to acknowledge received messages when
   -- * appropriate.
   -- *
   -- * @param sub the pointer to the #stanSubscription object.
   -- * @param msg the message to acknowledge.
   --

   --* \brief Permanently remove a subscription.
   -- *
   -- * Removes interest on the channel. The subscription may still have
   -- * a callback in progress, in that case, the subscription will still be valid
   -- * until the callback returns.
   -- *
   -- * For non-durable subscriptions, #stanSubscription_Unsubscribe and #stanSubscription_Close
   -- * have the same effect.
   -- *
   -- * For durable subscriptions, calling this function causes the server
   -- * to remove the durable subscription (instead of simply suspending it).
   -- * It means that once this call is made, calling #stanConnection_Subscribe() with
   -- * the same durable name creates a brand new durable subscription, instead
   -- * of simply resuming delivery.
   -- *
   -- * \warning See warning about connecting to a NATS Server v2.2.0+ in #stanConnection_Connect().
   -- *
   -- * @param sub the pointer to the #stanSubscription object.
   --

   --* \brief Closes the subscription.
   -- *
   -- * Similar to #stanSubscription_Unsubscribe() except that durable interest
   -- * is not removed in the server. The durable subscription can therefore be
   -- * resumed.
   -- *
   -- * \warning See warning about connecting to a NATS Server v2.2.0+ in #stanConnection_Connect().
   -- *
   -- * @param sub the pointer to the #stanSubscription object.
   --

   --* \brief Destroys the subscription.
   -- *
   -- * Destroys the subscription object, freeing up memory.
   -- * If not already done, this call will removes interest on the subject.
   -- *
   -- * @param sub the pointer to the #stanSubscription object to destroy.
   --

   --* @}
   -- end of stanSubGroup
   --* \defgroup jsGroup JetStream
   -- *
   -- *  JetStream.
   -- *  @{
   --

   --* \brief Initializes a streaming context options structure.
   -- *
   -- * Use this before setting specific stream context options and passing it
   -- * to JetStream APIs.
   -- *
   -- * @param opts the pointer to the #jsOptions to initialize.
   --

   function jsOptions_Init
     (opts : access jsOptions)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:7183
   with Import => True, Convention => C, External_Name => "jsOptions_Init";

   --* \brief Returns a new JetStream context.
   -- *
   -- * A JetStream context is used for messaging and assets management.
   -- *
   -- * Since the underlying NATS connection is used for communication, the NATS connection
   -- * should stay valid while using the JetStream context. That is, do not close/destroy
   -- * the NATS connection before destroying the JetStream context.
   -- *
   -- * \note When done, the context should be destroyed to release memory.
   -- *
   -- * @param js the location where to store the pointer to the newly created #jsCtx object.
   -- * @param nc the pointer to the #natsConnection object from which to get the JetStream context.
   -- * @param opts the pointer to the #jsOptions object, possibly `NULL`.
   --

   function natsConnection_JetStream
     (js : System.Address; nc : access natsConnection; opts : access jsOptions)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:7200
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsConnection_JetStream";

   --* \brief Destroys the JetStream context.
   -- *
   -- * Releases memory used by the context object.
   -- *
   -- * \note Pending asynchronous requests (currently, the gets started with
   -- * #kvStore_GetAsync()) have their callback invoked with #NATS_ILLEGAL_STATE
   -- * from within this call, on the calling thread. Messages published with
   -- * #js_PublishAsync() and still waiting for their acknowledgment are simply
   -- * discarded, without invoking the error handler. This call does not wait for
   -- * a callback already in progress on a library thread to return.
   -- *
   -- * @param js the pointer to the #jsCtx object to destroy.
   --

   procedure jsCtx_Destroy (js : access jsCtx)  -- nats/nats.h:7216
   with Import => True, Convention => C, External_Name => "jsCtx_Destroy";

   --* \defgroup jsAssetsGroup JetStream Assets Management
   -- *
   -- *  JetStream Assets Management
   -- *  @{
   --

   --* \brief Initializes a streaming configuration structure.
   -- *
   -- * Use this before setting specific stream configuration options and passing this
   -- * configuration to some of the stream management APIs.
   -- *
   -- * @param cfg the pointer to the #jsStreamConfig to initialize.
   --

   function jsStreamConfig_Init
     (cfg : access jsStreamConfig)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:7232
   with
     Import        => True,
     Convention    => C,
     External_Name => "jsStreamConfig_Init";

   --* \brief Initializes a placement configuration structure.
   -- *
   -- * Use this before setting specific stream placement options.
   -- *
   -- * @param placement the pointer to the #jsPlacement to initialize.
   --

   function jsPlacement_Init
     (placement : access jsPlacement)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:7241
   with Import => True, Convention => C, External_Name => "jsPlacement_Init";

   --* \brief Initializes a stream source configuration structure.
   -- *
   -- * Use this before setting specific stream source options.
   -- *
   -- * @param source the pointer to the #jsStreamSource to initialize.
   --

   function jsStreamSource_Init
     (source : access jsStreamSource)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:7250
   with
     Import        => True,
     Convention    => C,
     External_Name => "jsStreamSource_Init";

   --* \brief Initializes an external stream configuration structure.
   -- *
   -- * Use this before setting specific external stream options.
   -- *
   -- * @param external the pointer to the #jsExternalStream to initialize.
   --

   function jsExternalStream_Init
     (external : access jsExternalStream)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:7259
   with
     Import        => True,
     Convention    => C,
     External_Name => "jsExternalStream_Init";

   --* \brief Initializes a republish structure.
   -- *
   -- * Use this to set the source, destination and/or headers only for a stream re-publish.
   -- *
   -- * @param rp the pointer to the #jsRePublish to initialize.
   --

   function jsRePublish_Init
     (rp : access jsRePublish)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:7268
   with Import => True, Convention => C, External_Name => "jsRePublish_Init";

   --* \brief Creates a stream.
   -- *
   -- * Creates a stream based on the provided configuration (that cannot be `NULL`).
   -- * The name is mandatory and cannot contain <c>.</c> characters.
   -- *
   -- * \note If you do not need a #jsStreamInfo to be returned, you can pass `NULL`,
   -- * otherwise, on success you are responsible for freeing this object.
   -- *
   -- * @see jsStreamConfig_Init
   -- * @see jsStreamInfo_Destroy
   -- *
   -- * @param si the location where to store the pointer to the new #jsStreamInfo object in
   -- * response to the creation request, or `NULL` if the stream information is not needed.
   -- * @param js the pointer to the #jsCtx context.
   -- * @param cfg the pointer to the #jsStreamConfig.
   -- * @param opts the pointer to the #jsOptions object, possibly `NULL`.
   -- * @param errCode the location where to store the JetStream specific error code, or `NULL`
   -- * if not needed.
   --

   function js_AddStream
     (si      : System.Address;
      js      : access jsCtx;
      cfg     : access jsStreamConfig;
      opts    : access jsOptions;
      errCode : access NATS.Low_Level.nats_status_h.jsErrCode)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:7290
   with Import => True, Convention => C, External_Name => "js_AddStream";

   --* \brief Updates a stream.
   -- *
   -- * Updates a stream based on the provided configuration (that cannot be `NULL`).
   -- * The name is mandatory and cannot contain <c>.</c> characters.
   -- *
   -- * \note If you do not need a #jsStreamInfo to be returned, you can pass `NULL`,
   -- * otherwise, on success you are responsible for freeing this object.
   -- *
   -- * @see jsStreamConfig_Init
   -- * @see jsStreamInfo_Destroy
   -- *
   -- * @param si the location where to store the pointer to the new #jsStreamInfo object in
   -- * response to the creation request, or `NULL` if the stream information is not needed.
   -- * @param js the pointer to the #jsCtx context.
   -- * @param cfg the pointer to the #jsStreamConfig.
   -- * @param opts the pointer to the #jsOptions object, possibly `NULL`.
   -- * @param errCode the location where to store the JetStream specific error code, or `NULL`
   -- * if not needed.
   --

   function js_UpdateStream
     (si      : System.Address;
      js      : access jsCtx;
      cfg     : access jsStreamConfig;
      opts    : access jsOptions;
      errCode : access NATS.Low_Level.nats_status_h.jsErrCode)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:7312
   with Import => True, Convention => C, External_Name => "js_UpdateStream";

   --* \brief Purges a stream.
   -- *
   -- * Purges the stream named <c>stream</c>.
   -- *
   -- * For more advanced purge options, you can specify them through #jsOptions.
   -- *
   -- * \code{.unparsed}
   -- * jsOptions        o;
   -- *
   -- * jsOptions_Init(&o);
   -- * o.Stream.Purge.Subject  = "foo";
   -- * o.Stream.Purge.Sequence = 4;
   -- *
   -- * js_PurgeStream(js, "MY_STREAM", &o, &jerr);
   -- * \endcode
   -- *
   -- * @param js the pointer to the #jsCtx context.
   -- * @param stream the name of the stream to purge.
   -- * @param opts the pointer to the #jsOptions object, possibly `NULL`.
   -- * @param errCode the location where to store the JetStream specific error code, or `NULL`
   -- * if not needed.
   --

   function js_PurgeStream
     (js      : access jsCtx;
      stream  : Interfaces.C.Strings.chars_ptr;
      opts    : access jsOptions;
      errCode : access NATS.Low_Level.nats_status_h.jsErrCode)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:7337
   with Import => True, Convention => C, External_Name => "js_PurgeStream";

   --* \brief Deletes a stream.
   -- *
   -- * Deletes the stream named <c>stream</c>.
   -- *
   -- * @param js the pointer to the #jsCtx context.
   -- * @param stream the name of the stream to delete.
   -- * @param opts the pointer to the #jsOptions object, possibly `NULL`.
   -- * @param errCode the location where to store the JetStream specific error code, or `NULL`
   -- * if not needed.
   --

   function js_DeleteStream
     (js      : access jsCtx;
      stream  : Interfaces.C.Strings.chars_ptr;
      opts    : access jsOptions;
      errCode : access NATS.Low_Level.nats_status_h.jsErrCode)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:7350
   with Import => True, Convention => C, External_Name => "js_DeleteStream";

   --* \brief Retrieves a JetStream message from the stream by sequence.
   -- *
   -- * Retrieves a raw stream message stored in JetStream by sequence number.
   -- *
   -- * \note The message needs to be destroyed by calling #natsMsg_Destroy.
   -- *
   -- * @see js_GetLastMsg
   -- * @see natsMsg_Destroy
   -- *
   -- * @param msg the memory location where the library will store the pointer to the #natsMsg.
   -- * @param js the pointer to the #jsCtx context.
   -- * @param stream the name of the stream.
   -- * @param seq the sequence in the stream of the message being retrieved.
   -- * @param opts the pointer to the #jsOptions object, possibly `NULL`.
   -- * @param errCode the location where to store the JetStream specific error code, or `NULL`
   -- * if not needed.
   --

   function js_GetMsg
     (msg     : System.Address;
      js      : access jsCtx;
      stream  : Interfaces.C.Strings.chars_ptr;
      seq     : Interfaces.Unsigned_64;
      opts    : access jsOptions;
      errCode : access NATS.Low_Level.nats_status_h.jsErrCode)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:7370
   with Import => True, Convention => C, External_Name => "js_GetMsg";

   --* \brief Retrieves the last JetStream message from the stream for a given subject.
   -- *
   -- * Retrieves the last JetStream message from the stream for a given subject.
   -- *
   -- * \note The message needs to be destroyed by calling #natsMsg_Destroy.
   -- *
   -- * @see js_GetMsg
   -- * @see natsMsg_Destroy
   -- *
   -- * @param msg the memory location where the library will store the pointer to the #natsMsg.
   -- * @param js the pointer to the #jsCtx context.
   -- * @param stream the name of the stream.
   -- * @param subject the subject for which the last message is being retrieved.
   -- * @param opts the pointer to the #jsOptions object, possibly `NULL`.
   -- * @param errCode the location where to store the JetStream specific error code, or `NULL`
   -- * if not needed.
   --

   function js_GetLastMsg
     (msg     : System.Address;
      js      : access jsCtx;
      stream  : Interfaces.C.Strings.chars_ptr;
      subject : Interfaces.C.Strings.chars_ptr;
      opts    : access jsOptions;
      errCode : access NATS.Low_Level.nats_status_h.jsErrCode)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:7390
   with Import => True, Convention => C, External_Name => "js_GetLastMsg";

   --* \brief Initializes a direct get message options structure.
   -- *
   -- * Use this before setting specific direct get message options and passing it
   -- * to #js_DirectGetMsg API.
   -- *
   -- * @param opts the pointer to the #jsDirectGetMsgOptions object.
   --

   function jsDirectGetMsgOptions_Init
     (opts : access jsDirectGetMsgOptions)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:7400
   with
     Import        => True,
     Convention    => C,
     External_Name => "jsDirectGetMsgOptions_Init";

   --* \brief Retrieves directly a JetStream message based on provided options.
   -- *
   -- * If a stream is created with `AllowDirect`, it is possible to retrieve a message
   -- * without going through the leader.
   -- *
   -- * To specify the options, call #jsDirectGetMsgOptions_Init first and the set
   -- * the appropriate options, then invoke this function.
   -- *
   -- * \note Some options are mutually exclusive but the library is not doing the
   -- * check and leave it to the server to do it and return the error returned by
   -- * the server.
   -- *
   -- * \note This API can only be used against servers that support the direct
   -- * get feature, which is `v2.9.0+`. If running against an older server the
   -- * call will likely timeout.
   -- *
   -- * @param msg the location where to store the pointer to the retrieved message.
   -- * @param js  the pointer to the #jsCtx context.
   -- * @param stream the name of the stream.
   -- * @param opts the pointer to the #jsOptions object, possibly `NULL`.
   -- * @param dgOpts the pointer to the #jsDirectGetMsgOptions object, cannot be `NULL`.
   --

   function js_DirectGetMsg
     (msg    : System.Address;
      js     : access jsCtx;
      stream : Interfaces.C.Strings.chars_ptr;
      opts   : access jsOptions;
      dgOpts : access jsDirectGetMsgOptions)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:7425
   with Import => True, Convention => C, External_Name => "js_DirectGetMsg";

   --* \brief Deletes a message from the stream.
   -- *
   -- * Deletes the message at sequence <c>seq</c> in the stream named <c>stream</c>.
   -- *
   -- * \note To completely erase the content of the deleted message when stored on disk,
   -- * use #js_EraseMsg instead.
   -- *
   -- * @see js_EraseMsg
   -- *
   -- * @param js the pointer to the #jsCtx context.
   -- * @param stream the name of the stream.
   -- * @param seq the sequence in the stream of the message to delete.
   -- * @param opts the pointer to the #jsOptions object, possibly `NULL`.
   -- * @param errCode the location where to store the JetStream specific error code, or `NULL`
   -- * if not needed.
   --

   function js_DeleteMsg
     (js      : access jsCtx;
      stream  : Interfaces.C.Strings.chars_ptr;
      seq     : Interfaces.Unsigned_64;
      opts    : access jsOptions;
      errCode : access NATS.Low_Level.nats_status_h.jsErrCode)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:7444
   with Import => True, Convention => C, External_Name => "js_DeleteMsg";

   --* \brief Erases a message from the stream.
   -- *
   -- * Similar to #js_DeleteMsg except that the content of the deleted message is
   -- * erased from stable storage.
   -- *
   -- * @see js_DeleteMsg
   -- *
   -- * @param js the pointer to the #jsCtx context.
   -- * @param stream the name of the stream.
   -- * @param seq the sequence in the stream of the message to erase.
   -- * @param opts the pointer to the #jsOptions object, possibly `NULL`.
   -- * @param errCode the location where to store the JetStream specific error code, or `NULL`
   -- * if not needed.
   --

   function js_EraseMsg
     (js      : access jsCtx;
      stream  : Interfaces.C.Strings.chars_ptr;
      seq     : Interfaces.Unsigned_64;
      opts    : access jsOptions;
      errCode : access NATS.Low_Level.nats_status_h.jsErrCode)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:7461
   with Import => True, Convention => C, External_Name => "js_EraseMsg";

   --* \brief Retrieves information from a stream.
   -- *
   -- * Returns information about the stream named <c>stream</c>.
   -- *
   -- * \note You need to free the returned object.
   -- *
   -- * To get some detailed information about deleted messages, set this option:
   -- *
   -- * \code{.unparsed}
   -- * jsOptions                o;
   -- *
   -- * jsOptions_Init(&o);
   -- * o.Stream.Info.DeletedDetails = true;
   -- * js_GetStreamInfo(&si, js, "MY_STREAM", &o, &jerr);
   -- * \endcode
   -- *
   -- * @see jsStreamInfo_Destroy
   -- *
   -- * @param si the location where to store the pointer to the new #jsStreamInfo object in
   -- * response to the creation request.
   -- * @param js the pointer to the #jsCtx context.
   -- * @param stream the name of the stream which information is retrieved.
   -- * @param opts the pointer to the #jsOptions object, possibly `NULL`.
   -- * @param errCode the location where to store the JetStream specific error code, or `NULL`
   -- * if not needed.
   --

   function js_GetStreamInfo
     (si      : System.Address;
      js      : access jsCtx;
      stream  : Interfaces.C.Strings.chars_ptr;
      opts    : access jsOptions;
      errCode : access NATS.Low_Level.nats_status_h.jsErrCode)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:7490
   with Import => True, Convention => C, External_Name => "js_GetStreamInfo";

   --* \brief Destroys the stream information object.
   -- *
   -- * Releases memory allocated for this stream information object.
   -- *
   -- * @param si the pointer to the #jsStreamInfo object.
   --

   procedure jsStreamInfo_Destroy
     (si : access jsStreamInfo)  -- nats/nats.h:7499
   with
     Import        => True,
     Convention    => C,
     External_Name => "jsStreamInfo_Destroy";

   --* \brief Retrieves the list of all available streams.
   -- *
   -- * Retrieves the list of all #jsStreamInfo. It is possible to filter
   -- * which streams are to be retrieved based on a subject filter.
   -- *
   -- * \warning The list should be destroyed when no longer used by
   -- * calling #jsStreamInfoList_Destroy.
   -- *
   -- * @param list the location where to store the pointer to the new #jsStreamInfoList object.
   -- * @param js the pointer to the #jsCtx context.
   -- * @param opts the pointer to the #jsOptions object, possibly `NULL`.
   -- * @param errCode the location where to store the JetStream specific error code, or `NULL`
   -- * if not needed.
   --

   function js_Streams
     (list    : System.Address;
      js      : access jsCtx;
      opts    : access jsOptions;
      errCode : access NATS.Low_Level.nats_status_h.jsErrCode)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:7516
   with Import => True, Convention => C, External_Name => "js_Streams";

   --* \brief Destroys the stream information list object.
   -- *
   -- * Releases memory allocated for this stream information list.
   -- *
   -- * \warning All #jsStreamInfo pointers contained in the list will
   -- * be destroyed by this call.
   -- *
   -- * @param list the pointer to the #jsStreamInfoList object.
   --

   procedure jsStreamInfoList_Destroy
     (list : access jsStreamInfoList)  -- nats/nats.h:7528
   with
     Import        => True,
     Convention    => C,
     External_Name => "jsStreamInfoList_Destroy";

   --* \brief Retrieves the list of all available stream names.
   -- *
   -- * Retrieves the list of all stream names. It is possible to filter
   -- * which streams are to be retrieved based on a subject filter.
   -- *
   -- * \warning The list should be destroyed when no longer used by
   -- * calling #jsStreamNamesList_Destroy.
   -- *
   -- * @param list the location where to store the pointer to the new #jsStreamNamesList object.
   -- * @param js the pointer to the #jsCtx context.
   -- * @param opts the pointer to the #jsOptions object, possibly `NULL`.
   -- * @param errCode the location where to store the JetStream specific error code, or `NULL`
   -- * if not needed.
   --

   function js_StreamNames
     (list    : System.Address;
      js      : access jsCtx;
      opts    : access jsOptions;
      errCode : access NATS.Low_Level.nats_status_h.jsErrCode)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:7545
   with Import => True, Convention => C, External_Name => "js_StreamNames";

   --* \brief Destroys the stream names list object.
   -- *
   -- * Releases memory allocated for this list of stream names.
   -- *
   -- * \warning All string pointers contained in the list will
   -- * be destroyed by this call.
   -- *
   -- * @param list the pointer to the #jsStreamNamesList object.
   --

   procedure jsStreamNamesList_Destroy
     (list : access jsStreamNamesList)  -- nats/nats.h:7557
   with
     Import        => True,
     Convention    => C,
     External_Name => "jsStreamNamesList_Destroy";

   --* \brief Initializes a consumer configuration structure.
   -- *
   -- * Use this before adding a consumer.
   -- *
   -- * @see #jsConsumerConfig
   -- *
   -- * @param cc the pointer to the #jsConsumerConfig to initialize.
   --

   function jsConsumerConfig_Init
     (cc : access jsConsumerConfig)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:7568
   with
     Import        => True,
     Convention    => C,
     External_Name => "jsConsumerConfig_Init";

   --* \brief Adds a JetStream consumer.
   -- *
   -- * Adds a consumer based on the provided configuration (that cannot be `NULL`).
   -- *
   -- * \note If you do not need a #jsConsumerInfo to be returned, you can pass `NULL`,
   -- * otherwise, on success you are responsible for freeing this object.
   -- *
   -- * @see jsConsumerConfig_Init
   -- * @see jsConsumerInfo_Destroy
   -- *
   -- * @param ci the location where to store the pointer to the new #jsConsumerInfo object in
   -- * response to the creation request, or `NULL` if the consumer information is not needed.
   -- * @param js the pointer to the #jsCtx context.
   -- * @param stream the name of the stream.
   -- * @param cfg the pointer to the #jsConsumerConfig.
   -- * @param opts the pointer to the #jsOptions object, possibly `NULL`.
   -- * @param errCode the location where to store the JetStream specific error code, or `NULL`
   -- * if not needed.
   --

   function js_AddConsumer
     (ci      : System.Address;
      js      : access jsCtx;
      stream  : Interfaces.C.Strings.chars_ptr;
      cfg     : access jsConsumerConfig;
      opts    : access jsOptions;
      errCode : access NATS.Low_Level.nats_status_h.jsErrCode)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:7590
   with Import => True, Convention => C, External_Name => "js_AddConsumer";

   --* \brief Updates a JetStream consumer.
   -- *
   -- * Updates a consumer based on the provided configuration (that cannot be `NULL`).
   -- *
   -- * \note If you do not need a #jsConsumerInfo to be returned, you can pass `NULL`,
   -- * otherwise, on success you are responsible for freeing this object.
   -- *
   -- * @see jsConsumerConfig_Init
   -- * @see jsConsumerInfo_Destroy
   -- *
   -- * @param ci the location where to store the pointer to the new #jsConsumerInfo object in
   -- * response to the creation request, or `NULL` if the consumer information is not needed.
   -- * @param js the pointer to the #jsCtx context.
   -- * @param stream the name of the stream.
   -- * @param cfg the pointer to the #jsConsumerConfig.
   -- * @param opts the pointer to the #jsOptions object, possibly `NULL`.
   -- * @param errCode the location where to store the JetStream specific error code, or `NULL`
   -- * if not needed.
   --

   function js_UpdateConsumer
     (ci      : System.Address;
      js      : access jsCtx;
      stream  : Interfaces.C.Strings.chars_ptr;
      cfg     : access jsConsumerConfig;
      opts    : access jsOptions;
      errCode : access NATS.Low_Level.nats_status_h.jsErrCode)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:7614
   with Import => True, Convention => C, External_Name => "js_UpdateConsumer";

   --* \brief Retrieves information about a consumer.
   -- *
   -- * \note The returned object should be destroyed using #jsConsumerInfo_Destroy in order
   -- * to free allocated memory.
   -- *
   -- * @param ci the location where to store the pointer to the new #jsConsumerInfo object.
   -- * @param js the pointer to the #jsCtx context.
   -- * @param stream the name of the stream.
   -- * @param consumer the name of the consumer.
   -- * @param opts the pointer to the #jsOptions object, possibly `NULL`.
   -- * @param errCode the location where to store the JetStream specific error code, or `NULL`
   -- * if not needed.
   --

   function js_GetConsumerInfo
     (ci       : System.Address;
      js       : access jsCtx;
      stream   : Interfaces.C.Strings.chars_ptr;
      consumer : Interfaces.C.Strings.chars_ptr;
      opts     : access jsOptions;
      errCode  : access NATS.Low_Level.nats_status_h.jsErrCode)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:7632
   with Import => True, Convention => C, External_Name => "js_GetConsumerInfo";

   --* \brief Deletes a consumer.
   -- *
   -- * Deletes the consumer named <c>consumer</c> from stream named <c>stream</c>.
   -- *
   -- * @param js the pointer to the #jsCtx context.
   -- * @param stream the name of the stream.
   -- * @param consumer the name of the consumer.
   -- * @param opts the pointer to the #jsOptions object, possibly `NULL`.
   -- * @param errCode the location where to store the JetStream specific error code, or `NULL`
   -- * if not needed.
   --

   function js_DeleteConsumer
     (js       : access jsCtx;
      stream   : Interfaces.C.Strings.chars_ptr;
      consumer : Interfaces.C.Strings.chars_ptr;
      opts     : access jsOptions;
      errCode  : access NATS.Low_Level.nats_status_h.jsErrCode)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:7648
   with Import => True, Convention => C, External_Name => "js_DeleteConsumer";

   --* \brief Resets the consumer's delivery state.
   -- *
   -- * Resets the consumer's delivery state without deleting and recreating it.
   -- * Requires nats-server v2.14.0 or later.
   -- *
   -- * @param new_crr if not NULL, will receive the response of the operation.
   -- * @param js the pointer to the #jsCtx context.
   -- * @param stream the name of the stream.
   -- * @param consumer the name of the consumer.
   -- * @param seq stream sequence to reset to. Zero (the default) resets the consumer to its current ack floor.
   -- * @param opts the pointer to the #jsOptions object, possibly `NULL`.
   -- * @param errCode the location where to store the JetStream specific error code, or `NULL`
   -- * if not needed.
   --

   function js_ResetConsumer
     (new_crr  : System.Address;
      js       : access jsCtx;
      stream   : Interfaces.C.Strings.chars_ptr;
      consumer : Interfaces.C.Strings.chars_ptr;
      seq      : Interfaces.Unsigned_64;
      opts     : access jsOptions;
      errCode  : access NATS.Low_Level.nats_status_h.jsErrCode)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:7666
   with Import => True, Convention => C, External_Name => "js_ResetConsumer";

   --* \brief Destroys the ResetConsumer response object.
   -- *
   -- * Releases memory allocated for this object.
   -- *
   -- * @param crr the pointer to the #jsConsumerResetResponse object.
   --

   procedure jsConsumerResetResponse_Destroy
     (crr : access jsConsumerResetResponse)  -- nats/nats.h:7677
   with
     Import        => True,
     Convention    => C,
     External_Name => "jsConsumerResetResponse_Destroy";

   --* \brief Pauses a consumer.
   -- *
   -- * Pauses the consumer named <c>consumer</c> on stream named <c>stream</c>.
   -- *
   -- * @param new_cpr if not NULL, will receive the response of the operation.
   -- * @param js the pointer to the #jsCtx context.
   -- * @param stream the name of the stream.
   -- * @param consumer the name of the consumer.
   -- * @param pauseUntil the time in nanoseconds since the Unix epoch to pause the consumer until.
   -- * @param opts the pointer to the #jsOptions object, possibly `NULL`.
   -- * @param errCode the location where to store the JetStream specific error code, or `NULL`
   -- * if not needed.
   --

   function js_PauseConsumer
     (new_cpr    : System.Address;
      js         : access jsCtx;
      stream     : Interfaces.C.Strings.chars_ptr;
      consumer   : Interfaces.C.Strings.chars_ptr;
      pauseUntil : Interfaces.Unsigned_64;
      opts       : access jsOptions;
      errCode    : access NATS.Low_Level.nats_status_h.jsErrCode)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:7694
   with Import => True, Convention => C, External_Name => "js_PauseConsumer";

   --* \brief Destroys the PauseConsumer response object.
   -- *
   -- * Releases memory allocated for this object.
   -- *
   -- * @param cpr the pointer to the #jsConsumerPauseResponse object.
   --

   procedure jsConsumerPauseResponse_Destroy
     (cpr : access jsConsumerPauseResponse)  -- nats/nats.h:7705
   with
     Import        => True,
     Convention    => C,
     External_Name => "jsConsumerPauseResponse_Destroy";

   --* \brief Destroys the consumer information object.
   -- *
   -- * Releases memory allocated for this consumer information object.
   -- *
   -- * @param ci the pointer to the #jsConsumerInfo object.
   --

   procedure jsConsumerInfo_Destroy
     (ci : access jsConsumerInfo)  -- nats/nats.h:7714
   with
     Import        => True,
     Convention    => C,
     External_Name => "jsConsumerInfo_Destroy";

   --* \brief Retrieves the list of all available consumers for a stream.
   -- *
   -- * Retrieves the list of all #jsConsumerInfo for a given stream.
   -- *
   -- * \warning The list should be destroyed when no longer used by
   -- * calling #jsConsumerInfoList_Destroy.
   -- *
   -- * @param list the location where to store the pointer to the new #jsConsumerInfoList object.
   -- * @param js the pointer to the #jsCtx context.
   -- * @param stream the stream name whose consumer list is requested.
   -- * @param opts the pointer to the #jsOptions object, possibly `NULL`.
   -- * @param errCode the location where to store the JetStream specific error code, or `NULL`
   -- * if not needed.
   --

   function js_Consumers
     (list    : System.Address;
      js      : access jsCtx;
      stream  : Interfaces.C.Strings.chars_ptr;
      opts    : access jsOptions;
      errCode : access NATS.Low_Level.nats_status_h.jsErrCode)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:7731
   with Import => True, Convention => C, External_Name => "js_Consumers";

   --* \brief Destroys the consumer information list object.
   -- *
   -- * Releases memory allocated for this consumer information list.
   -- *
   -- * \warning All #jsConsumerInfo pointers contained in the list will
   -- * be destroyed by this call.
   -- *
   -- * @param list the pointer to the #jsConsumerInfoList object.
   --

   procedure jsConsumerInfoList_Destroy
     (list : access jsConsumerInfoList)  -- nats/nats.h:7743
   with
     Import        => True,
     Convention    => C,
     External_Name => "jsConsumerInfoList_Destroy";

   --* \brief Retrieves the list of all available consumer names for a stream.
   -- *
   -- * Retrieves the list of all consumer names for a given stream.
   -- *
   -- * \warning The list should be destroyed when no longer used by
   -- * calling #jsConsumerNamesList_Destroy.
   -- *
   -- * @param list the location where to store the pointer to the new #jsConsumerNamesList object.
   -- * @param js the pointer to the #jsCtx context.
   -- * @param stream the stream name whose consumer list is requested.
   -- * @param opts the pointer to the #jsOptions object, possibly `NULL`.
   -- * @param errCode the location where to store the JetStream specific error code, or `NULL`
   -- * if not needed.
   --

   function js_ConsumerNames
     (list    : System.Address;
      js      : access jsCtx;
      stream  : Interfaces.C.Strings.chars_ptr;
      opts    : access jsOptions;
      errCode : access NATS.Low_Level.nats_status_h.jsErrCode)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:7760
   with Import => True, Convention => C, External_Name => "js_ConsumerNames";

   --* \brief Destroys the consumer names list object.
   -- *
   -- * Releases memory allocated for this list of consumer names.
   -- *
   -- * \warning All string pointers contained in the list will
   -- * be destroyed by this call.
   -- *
   -- * @param list the pointer to the #jsConsumerNamesList object.
   --

   procedure jsConsumerNamesList_Destroy
     (list : access jsConsumerNamesList)  -- nats/nats.h:7772
   with
     Import        => True,
     Convention    => C,
     External_Name => "jsConsumerNamesList_Destroy";

   --* \brief Retrieves information about the JetStream usage from an account.
   -- *
   -- * Retrieves information about the JetStream usage from an account.
   -- *
   -- * \note The returned object should be destroyed using #jsAccountInfo_Destroy in order
   -- * to free allocated memory.
   -- *
   -- * @param ai the location where to store the pointer to the new #jsAccountInfo object in
   -- * response to the account information request.
   -- * @param js the pointer to the #jsCtx context.
   -- * @param opts the pointer to the #jsOptions object, possibly `NULL`.
   -- * @param errCode the location where to store the JetStream specific error code, or `NULL`
   -- * if not needed.
   --

   function js_GetAccountInfo
     (ai      : System.Address;
      js      : access jsCtx;
      opts    : access jsOptions;
      errCode : access NATS.Low_Level.nats_status_h.jsErrCode)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:7789
   with Import => True, Convention => C, External_Name => "js_GetAccountInfo";

   --* \brief Destroys the account information object.
   -- *
   -- * Releases memory allocated for this account information object.
   -- *
   -- * @param ai the pointer to the #jsAccountInfo object.
   --

   procedure jsAccountInfo_Destroy
     (ai : access jsAccountInfo)  -- nats/nats.h:7798
   with
     Import        => True,
     Convention    => C,
     External_Name => "jsAccountInfo_Destroy";

   --* @}
   -- end of jsAssetsGroup
   --* \defgroup jsPubGroup Publishing
   -- *
   -- *  Publishing functions
   -- *  @{
   --

   --* \brief Initializes a publish options structure.
   -- *
   -- * Use this before setting specific publish options and passing this
   -- * configuration to the JetStream publish APIs.
   -- *
   -- * @param opts the pointer to the #jsPubOptions to initialize.
   --

   function jsPubOptions_Init
     (opts : access jsPubOptions)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:7816
   with Import => True, Convention => C, External_Name => "jsPubOptions_Init";

   --* \brief Publishes data on a subject to JetStream.
   -- *
   -- * Publishes the data to the given subject to JetStream.
   -- *
   -- * See #js_PublishMsg for details.
   -- *
   -- * @param pubAck the location where to store the pub acknowledgment, or `NULL` if not needed.
   -- * @param js the pointer to the #jsCtx object.
   -- * @param subj the subject the data is sent to.
   -- * @param data the data to be sent, can be `NULL`.
   -- * @param dataLen the length of the data to be sent.
   -- * @param opts the publish options, possibly `NULL`.
   -- * @param errCode the location where to store the JetStream specific error code, or `NULL`
   -- * if not needed.
   --

   function js_Publish
     (pubAck  : System.Address;
      js      : access jsCtx;
      subj    : Interfaces.C.Strings.chars_ptr;
      data    : System.Address;
      dataLen : int;
      opts    : access jsPubOptions;
      errCode : access NATS.Low_Level.nats_status_h.jsErrCode)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:7834
   with Import => True, Convention => C, External_Name => "js_Publish";

   --* \brief Publishes a message to JetStream.
   -- *
   -- * Publishes the given message to JetStream.
   -- *
   -- * \note If you are not interested in inspecting the publish acknowledgment, you can
   -- * pass `NULL`, but keep in mind that the publish acknowledgment is still sent by
   -- * the server.
   -- * \note The returned #jsPubAck object needs to be destroyed with #jsPubAck_Destroy
   -- * when no longer needed.
   -- *
   -- * @see jsPubAck_Destroy
   -- *
   -- * @param pubAck the location where to store the pub acknowledgment, or `NULL` if not needed.
   -- * @param js the pointer to the #jsCtx object.
   -- * @param msg the pointer to the #natsMsg object to send.
   -- * @param opts the publish options, possibly `NULL`.
   -- * @param errCode the location where to store the JetStream specific error code, or `NULL`
   -- * if not needed.
   --

   function js_PublishMsg
     (pubAck  : System.Address;
      js      : access jsCtx;
      msg     : access natsMsg;
      opts    : access jsPubOptions;
      errCode : access NATS.Low_Level.nats_status_h.jsErrCode)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:7857
   with Import => True, Convention => C, External_Name => "js_PublishMsg";

   --* \brief Destroys the publish acknowledgment object.
   -- *
   -- * Releases memory allocated for this publish acknowledgment object.
   -- *
   -- * @param pubAck the #jsPubAck object to destroy.
   --

   procedure jsPubAck_Destroy (pubAck : access jsPubAck)  -- nats/nats.h:7867
   with Import => True, Convention => C, External_Name => "jsPubAck_Destroy";

   --* \brief Publishes data to JetStream but does not wait for a #jsPubAck.
   -- *
   -- * See #js_PublishMsgAsync for details.
   -- *
   -- * @param js the pointer to the #jsCtx object.
   -- * @param subj the subject the data is sent to.
   -- * @param data the data to be sent, can be `NULL`.
   -- * @param dataLen the length of the data to be sent.
   -- * @param opts the publish options, possibly `NULL`.
   --

   function js_PublishAsync
     (js      : access jsCtx;
      subj    : Interfaces.C.Strings.chars_ptr;
      data    : System.Address;
      dataLen : int;
      opts    : access jsPubOptions)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:7880
   with Import => True, Convention => C, External_Name => "js_PublishAsync";

   --* \brief Publishes a message to JetStream but does not wait for a #jsPubAck.
   -- *
   -- * Publishes a message asynchronously to JetStream. User can call #js_PublishAsyncComplete
   -- * to be notified when all publish acknowledgments for the pending publish calls
   -- * have been received.
   -- *
   -- * \note If this call is successful, the library takes ownership of the message
   -- * and will destroy it after the acknowledgment has been received, or will
   -- * present it to the user through the #jsPubAckErrHandler callback. To prevent the user
   -- * from accessing/destroying the message while in use by the library, this function
   -- * requires a pointer to the pointer of the message so that it can be cleared.
   -- * That way, the user should always call #natsMsg_Destroy, regardless of success or
   -- * failure, since #natsMsg_Destroy will have no effect if the message pointer is `NULL`.
   -- *
   -- * @see js_PublishAsyncComplete
   -- * @see jsPubAckErrHandler
   -- *
   -- * @param js the pointer to the #jsCtx object.
   -- * @param msg the memory location where the pointer to the #natsMsg object is located.
   -- * If the library takes ownership of the message, this location will be cleared so a following
   -- * call to #natsMsg_Destroy would have no effect.
   -- * @param opts the publish options, possibly `NULL`.
   --

   function js_PublishMsgAsync
     (js : access jsCtx; msg : System.Address; opts : access jsPubOptions)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:7907
   with Import => True, Convention => C, External_Name => "js_PublishMsgAsync";

   --* \brief Wait for all outstanding messages to be acknowledged.
   -- *
   -- * This call will block until the library has received acknowledgment for
   -- * all outstanding published messages.
   -- *
   -- * To limit the wait, user can pass a #jsPubOptions with a `MaxWait` set to the
   -- * maximum number of milliseconds that the call should block.
   -- *
   -- * @param js the pointer to the #jsCtx object.
   -- * @param opts the publish options, possibly `NULL`.
   --

   function js_PublishAsyncComplete
     (js : access jsCtx; opts : access jsPubOptions)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:7921
   with
     Import        => True,
     Convention    => C,
     External_Name => "js_PublishAsyncComplete";

   --* \brief Returns the list of pending messages published asynchronously.
   -- *
   -- * This call returns the list of all asynchronously published messages
   -- * for which no acknowledgment have been received yet.
   -- *
   -- * The user has now back ownership of the messages and can resend send if
   -- * desired or simply destroy them.
   -- *
   -- * \note After this call returns, it is possible that acknowledgments arrive
   -- * from the server but since they have been removed from the pending list, the
   -- * acknowledgments will be discarded (no #jsPubAckErrHandler callback invoked).
   -- * If the server did receive a particular message and the user in the meantime
   -- * has resent that message, it would be a duplicate, so in order for the server
   -- * to detect this duplicate, ensure that the stream's duplicate window setting
   -- * is specified and a unique message ID was set when sending the message.
   -- *
   -- * \warning The user must call #natsMsgList_Destroy to release memory
   -- * allocated by this call and destroy all pending messages still present in the list.
   -- *
   -- * \code{.unparsed}
   -- * natsMsgList pending;
   -- *
   -- * s = js_PublishAsyncGetPendingList(&pending, js);
   -- * if (s == NATS_OK)
   -- * {
   -- *      int i;
   -- *
   -- *      for (i=0; i<pending.Count; i++)
   -- *      {
   -- *              if (your_decision_to_resend(pending.Msgs[i]))
   -- *              {
   -- *                      // If the call is successful, pending.Msgs[i] will
   -- *                      // be set to NULL so the message will not be
   -- *                      // destroyed.
   -- *                      js_PublishMsgAsync(js, &(pending.Msgs[i]), NULL);
   -- *              }
   -- *      }
   -- *
   -- *      // Calling this will release memory allocated to hold the
   -- *      // array of messages but also call natsMsg_Destroy on all
   -- *      // messages still present in the array.
   -- *      natsMsgList_Destroy(&pending);
   -- * }
   -- * \endcode
   -- *
   -- * @param pending pointer to a #natsMsgList object, typically defined on the stack.
   -- * @param js the pointer to the #jsCtx object.
   --

   function js_PublishAsyncGetPendingList
     (pending : access natsMsgList; js : access jsCtx)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:7972
   with
     Import        => True,
     Convention    => C,
     External_Name => "js_PublishAsyncGetPendingList";

   --* \brief Starts an atomic batch publish.
   -- *
   -- * This call initializes an atomic batch publish and sends the first message.
   -- *
   -- * \note The returned context must be destroyed with #jsAtomicBatchCtx_Destroy
   -- * after the publish is committed or aborted.
   -- * \note The returned #jsPubAck object needs to be destroyed with #jsPubAck_Destroy
   -- * when no longer needed.
   -- *
   -- * @param ctx Where to store the atomic batch context for subsequent publishes.
   -- * @param new_puback Where to store the pub ack for the first message, or `NULL` if not needed.
   -- * @param js the pointer to the #jsCtx object.
   -- * @param msg the message to publish as part of this batch.
   -- * @param opts the publish options, possibly `NULL`.
   -- * @param errCode the location where to store the JetStream specific error code, possibly `NULL`.
   --

   function js_BatchPublishStart
     (ctx        : System.Address;
      new_puback : System.Address;
      js         : access jsCtx;
      msg        : access natsMsg;
      opts       : access jsPubOptions;
      errCode    : access NATS.Low_Level.nats_status_h.jsErrCode)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:7991
   with
     Import        => True,
     Convention    => C,
     External_Name => "js_BatchPublishStart";

   --* \brief Adds a message to the batch publish.
   -- *
   -- * This call adds a message to the batch publish initialized by #js_BatchPublishStart.
   -- *
   -- * \note The returned #jsPubAck object needs to be destroyed with #jsPubAck_Destroy.
   -- *
   -- * @param new_puback Where to store the pub ack for this message, or `NULL` if not needed.
   -- * @param ctx the atomic batch context returned by #js_BatchPublishStart.
   -- * @param msg the message to publish as part of this batch.
   -- * @param opts the publish options, possibly `NULL`.
   -- * @param errCode the location where to store the JetStream specific error code, possibly `NULL`.
   --

   function js_BatchPublishAdd
     (new_puback : System.Address;
      ctx        : access jsAtomicBatchCtx;
      msg        : access natsMsg;
      opts       : access jsPubOptions;
      errCode    : access NATS.Low_Level.nats_status_h.jsErrCode)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:8007
   with Import => True, Convention => C, External_Name => "js_BatchPublishAdd";

   --* \brief Commits the batch publish.
   -- *
   -- * This call commits the batch publish initialized by #js_BatchPublishStart
   -- * and added to by #js_BatchPublishAdd.
   -- *
   -- * \note The returned #jsPubAck object needs to be destroyed with #jsPubAck_Destroy.
   -- * \note After this call, the context should be destroyed with #jsAtomicBatchCtx_Destroy.
   -- *
   -- * @param new_puback Where to store the pub ack for the commit, or `NULL` if not needed.
   -- * @param ctx the atomic batch context returned by #js_BatchPublishStart.
   -- * @param msg the message to publish as part of this batch.
   -- * @param opts the publish options, possibly `NULL`.
   -- * @param errCode the location where to store the JetStream specific error code, possibly `NULL`.
   --

   function js_BatchPublishCommit
     (new_puback : System.Address;
      ctx        : access jsAtomicBatchCtx;
      msg        : access natsMsg;
      opts       : access jsPubOptions;
      errCode    : access NATS.Low_Level.nats_status_h.jsErrCode)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:8025
   with
     Import        => True,
     Convention    => C,
     External_Name => "js_BatchPublishCommit";

   --* \brief Destroys the atomic batch context object.
   -- *
   -- * Releases memory allocated for this atomic batch context object.
   -- *
   -- * @param ctx the pointer to the #jsAtomicBatchCtx object.
   --

   procedure jsAtomicBatchCtx_Destroy
     (ctx : access jsAtomicBatchCtx)  -- nats/nats.h:8036
   with
     Import        => True,
     Convention    => C,
     External_Name => "jsAtomicBatchCtx_Destroy";

   --* @}
   -- end of jsPubGroup
   --* \defgroup jsSubGroup Subscribing
   -- *
   -- *  Subscribing functions
   -- *  @{
   --

   --* \brief Initializes a subscribe options structure.
   -- *
   -- * Use this before setting specific subscribe options and passing this
   -- * configuration to the JetStream subscribe APIs.
   -- *
   -- * @param opts the pointer to the #jsSubOptions to initialize.
   --

   function jsSubOptions_Init
     (opts : access jsSubOptions)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:8054
   with Import => True, Convention => C, External_Name => "jsSubOptions_Init";

   --* \brief Create an asynchronous subscription.
   -- *
   -- * Typically the user or administrator will have created a JetStream
   -- * consumer and this call will reference the stream/consumer to bind
   -- * to with the use of #jsSubOptions's `Stream` and `Consumer`.
   -- *
   -- * Without the stream information, the library will use the provided
   -- * `subject` to try figure out which stream this subscription is for.
   -- *
   -- * If a `Durable` is specified (with #jsSubOptions' `Config.Durable`),
   -- * the subscription will be durable. However, note the behavior described
   -- * below regarding JetStream consumers created by this call.
   -- *
   -- * If no `Durable` is specified, the subscription will be ephemeral
   -- * and removed by the server either after calling #natsSubscription_Unsubscribe
   -- * or after the subscription is destroyed and the `InactivityThreshold`
   -- * has elapsed.
   -- *
   -- * \note If a JetStream consumer does not exist and this call creates
   -- * it, it will be removed in the server once the user calls #natsSubscription_Unsubscribe
   -- * or #natsSubscription_Drain, even if this is a `Durable` subscription.
   -- * If the subscription should be maintained, it should be explicitly
   -- * created using #js_AddConsumer and then bound to with the use
   -- * of #jsSubOptions' `Stream` and `Consumer`.
   -- *
   -- * \warning Prior to release v3.4.0, calling #natsSubscription_Destroy
   -- * would delete the JetStream consumer if it was created by this call.
   -- * The original intent was that it would be deleted only with explicit
   -- * calls to unsubscribe or drain. Therefore, starting v3.4.0, if
   -- * the user calls only #natsSubscription_Destroy (to free memory),
   -- * the JetStream consumer will no longer be deleted. The user would
   -- * have to explicitly call #natsSubscription_Unsubscribe or #js_DeleteConsumer.
   -- *
   -- * @param sub the location where to store the pointer to the newly created
   -- * #natsSubscription object.
   -- * @param js the pointer to the #jsCtx object.
   -- * @param subject the subject this subscription is created for.
   -- * @param cb the #natsMsgHandler callback.
   -- * @param cbClosure a pointer to an user defined object (can be `NULL`). See
   -- * the #natsMsgHandler prototype.
   -- * @param opts the pointer to the #jsOptions object, possibly `NULL`.
   -- * @param subOpts the subscribe options, possibly `NULL`.
   -- * @param errCode the location where to store the JetStream specific error code, or `NULL`
   -- * if not needed.
   --

   function js_Subscribe
     (sub       : System.Address;
      js        : access jsCtx;
      subject   : Interfaces.C.Strings.chars_ptr;
      cb        : natsMsgHandler;
      cbClosure : System.Address;
      opts      : access jsOptions;
      subOpts   : access jsSubOptions;
      errCode   : access NATS.Low_Level.nats_status_h.jsErrCode)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:8102
   with Import => True, Convention => C, External_Name => "js_Subscribe";

   --* \brief Create an asynchronous subscription to multiple subjects.
   -- *
   -- * Like #js_Subscribe, but accepts multiple subjects, each can be a wildcard.
   -- *
   -- * @param sub the location where to store the pointer to the newly created
   -- * #natsSubscription object.
   -- * @param js the pointer to the #jsCtx object.
   -- * @param subjects the subject this subscription is created for.
   -- * @param numSubjects the number of subjects for the subscription.
   -- * @param cb the #natsMsgHandler callback.
   -- * @param cbClosure a pointer to an user defined object (can be `NULL`). See
   -- * the #natsMsgHandler prototype.
   -- * @param opts the pointer to the #jsOptions object, possibly `NULL`.
   -- * @param subOpts the subscribe options, possibly `NULL`.
   -- * @param errCode the location where to store the JetStream specific error code, or `NULL`
   -- * if not needed.
   --

   function js_SubscribeMulti
     (sub         : System.Address;
      js          : access jsCtx;
      subjects    : System.Address;
      numSubjects : int;
      cb          : natsMsgHandler;
      cbClosure   : System.Address;
      opts        : access jsOptions;
      subOpts     : access jsSubOptions;
      errCode     : access NATS.Low_Level.nats_status_h.jsErrCode)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:8124
   with Import => True, Convention => C, External_Name => "js_SubscribeMulti";

   --* \brief Create a synchronous subscription.
   -- *
   -- * See important notes in #js_Subscribe.
   -- *
   -- * @param sub the location where to store the pointer to the newly created
   -- * #natsSubscription object.
   -- * @param js the pointer to the #jsCtx object.
   -- * @param subject the subject this subscription is created for (consumer's FilterSubject).
   -- * @param opts the pointer to the #jsOptions object, possibly `NULL`.
   -- * @param subOpts the subscribe options, possibly `NULL`.
   -- * @param errCode the location where to store the JetStream specific error code, or `NULL`
   -- * if not needed.
   --

   function js_SubscribeSync
     (sub     : System.Address;
      js      : access jsCtx;
      subject : Interfaces.C.Strings.chars_ptr;
      opts    : access jsOptions;
      subOpts : access jsSubOptions;
      errCode : access NATS.Low_Level.nats_status_h.jsErrCode)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:8142
   with Import => True, Convention => C, External_Name => "js_SubscribeSync";

   --* \brief Create an asynchronous subscription to multiple subjects.
   -- *
   -- * Like #js_SubscribeSync, but accepts multiple subjects, each can be a
   -- * wildcard.
   -- *
   -- * @param sub the location where to store the pointer to the newly created
   -- * #natsSubscription object.
   -- * @param js the pointer to the #jsCtx object.
   -- * @param subjects the subjects this subscription is created for (consumer's FilterSubjects).
   -- * @param numSubjects the number of subjects for the subscription (consumer's FilterSubjectsLen).
   -- * @param opts the pointer to the #jsOptions object, possibly `NULL`.
   -- * @param subOpts the subscribe options, possibly `NULL`.
   -- * @param errCode the location where to store the JetStream specific error code, or `NULL`
   -- * if not needed.
   --

   function js_SubscribeSyncMulti
     (sub         : System.Address;
      js          : access jsCtx;
      subjects    : System.Address;
      numSubjects : int;
      opts        : access jsOptions;
      subOpts     : access jsSubOptions;
      errCode     : access NATS.Low_Level.nats_status_h.jsErrCode)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:8161
   with
     Import        => True,
     Convention    => C,
     External_Name => "js_SubscribeSyncMulti";

   --* \brief Create a pull subscriber.
   -- *
   -- * A pull based consumer is a type of consumer that does not have a delivery subject,
   -- * that is the library has to request for the messages to be delivered as needed from the server.
   -- *
   -- * \note If no durable name is provided, the pull subscription will create an ephemeral
   -- * JetStream consumer. The requirement for a durable name is lifted in NATS C client v3.4.0+
   -- * and NATS Server v2.7.0+.
   -- * \note If a durable name is specified, it cannot contain the character ".".
   -- *
   -- * See important notes in #js_Subscribe.
   -- *
   -- * @param sub the location where to store the pointer to the newly created #natsSubscription object.
   -- * @param js the pointer to the #jsCtx object.
   -- * @param subject the subject this subscription is created for.
   -- * @param durable the optional durable name.
   -- * @param opts the pointer to the #jsOptions object, possibly `NULL`.
   -- * @param subOpts the subscribe options, possibly `NULL`.
   -- * @param errCode the location where to store the JetStream specific error code, or `NULL`
   -- * if not needed.
   --

   function js_PullSubscribe
     (sub     : System.Address;
      js      : access jsCtx;
      subject : Interfaces.C.Strings.chars_ptr;
      durable : Interfaces.C.Strings.chars_ptr;
      opts    : access jsOptions;
      subOpts : access jsSubOptions;
      errCode : access NATS.Low_Level.nats_status_h.jsErrCode)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:8186
   with Import => True, Convention => C, External_Name => "js_PullSubscribe";

   --* \brief Fetches messages for a pull subscription.
   -- *
   -- * Fetches up to `batch` messages from the server, waiting up to `timeout` milliseconds.
   -- * No more than `batch` messages will be returned, however, it can be less.
   -- *
   -- * For `batch` greater than `1`, this call will not necessarily wait up `timeout` milliseconds
   -- * if some messages were collected and the library receives a notification that
   -- * no more messages are available at this time.<br>
   -- * It means that calling `natsSubscription_Fetch(&list, sub, 10, 5000)` may
   -- * return after less than 5 seconds with only 3 messages.
   -- *
   -- * @param list the location to a #natsMsgList that will be filled by the result of this call.
   -- * @param sub the pointer to the #natsSubscription object.
   -- * @param batch the batch size, that is, the maximum number of messages to return.
   -- * @param timeout the timeout (required) expressed in number of milliseconds.
   -- * @param errCode the location where to store the JetStream specific error code, or `NULL`
   -- * if not needed.
   --

   function natsSubscription_Fetch
     (list    : access natsMsgList;
      sub     : access natsSubscription;
      batch   : int;
      timeout : Interfaces.Integer_64;
      errCode : access NATS.Low_Level.nats_status_h.jsErrCode)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:8208
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsSubscription_Fetch";

   --* \brief Initializes a fetch request options structure.
   -- *
   -- * Use this before setting specific fetch options and passing it to #natsSubscription_FetchRequest.
   -- *
   -- * @param request the pointer to the #jsFetchRequest object.
   --

   function jsFetchRequest_Init
     (request : access jsFetchRequest)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:8218
   with
     Import        => True,
     Convention    => C,
     External_Name => "jsFetchRequest_Init";

   --* \brief Starts a Pull based JetStream subscription, and delivers messages to
   -- * a user callback asynchronously.
   -- *
   -- * The subscription can be set up to run indefinitely, and issue pull requests
   -- * as needed, or it can be set up to auto-terminate when certain conditions
   -- * (like max messages, or a time-based expiration) are met. `lifetime` is used
   -- * to control the basic limits, and whether to use server Heartbeats to detect
   -- * connection failures. jsOpts->PullSubscribeAsync is used to control the pulling
   -- * parameters, provide extra event callbacks and hooks, and to tune the handling
   -- * of missing heartbets.
   -- *
   -- * @param newsub the location where to store the pointer to the newly created
   -- * #natsSubscription object.
   -- * @param js the pointer to the #jsCtx object.
   -- * @param subject the subject this subscription is created for.
   -- * @param durable the optional durable name.
   -- * @param msgCB the #natsMsgHandler callback.
   -- * @param msgCBClosure a pointer to an user defined object (can be `NULL`).
   -- * @param jsOpts the pointer to the #jsOptions object, possibly `NULL`.
   -- * @param opts the subscribe options, possibly `NULL`.
   -- * @param errCode the location where to store the JetStream specific error code,
   -- * or `NULL` if not needed.
   --

   function js_PullSubscribeAsync
     (newsub       : System.Address;
      js           : access jsCtx;
      subject      : Interfaces.C.Strings.chars_ptr;
      durable      : Interfaces.C.Strings.chars_ptr;
      msgCB        : natsMsgHandler;
      msgCBClosure : System.Address;
      jsOpts       : access jsOptions;
      opts         : access jsSubOptions;
      errCode      : access NATS.Low_Level.nats_status_h.jsErrCode)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:8244
   with
     Import        => True,
     Convention    => C,
     External_Name => "js_PullSubscribeAsync";

   --* \brief Fetches messages for a pull subscription with a complete request configuration
   -- *
   -- * Similar to #natsSubscription_Fetch but a full #jsFetchRequest configuration is provided
   -- * for maximum control.
   -- *
   -- * Initialize the #jsFetchRequest structure using #jsFetchRequest_Init and then set
   -- * the parameters desired, then invoke this function.
   -- *
   -- * @param list the location to a #natsMsgList that will be filled by the result of this call.
   -- * @param sub the pointer to the #natsSubscription object.
   -- * @param request the pointer to a #jsFetchRequest configuration.
   --

   function natsSubscription_FetchRequest
     (list    : access natsMsgList;
      sub     : access natsSubscription;
      request : access jsFetchRequest)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:8261
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsSubscription_FetchRequest";

   --* \brief Un-pins a consumer priority group from a specific subscription.
   -- *
   -- * Un-pins a consumer priority group from a specific subscription. This applies
   -- * exclusively to #js_PullSubscribeAsync subscriptions, and causes the consumer
   -- * (on the server) to un-pin the currently pinned subscription in the priority
   -- * group, and choose a new one. See
   -- * https://github.com/nats-io/nats-architecture-and-design/blob/main/adr/ADR-42.md#pinning
   -- * for more details.
   -- *
   -- * @param js the pointer to the #jsCtx context.
   -- * @param stream the name of the stream.
   -- * @param consumer the name of the consumer.
   -- * @param group the name of the group.
   -- * @param opts the pointer to the #jsOptions object, possibly `NULL`.
   -- * @param errCode the location where to store the JetStream specific error code,
   -- * or `NULL` if not needed.
   --

   function js_UnpinConsumer
     (js       : access jsCtx;
      stream   : Interfaces.C.Strings.chars_ptr;
      consumer : Interfaces.C.Strings.chars_ptr;
      group    : Interfaces.C.Strings.chars_ptr;
      opts     : access jsOptions;
      errCode  : access NATS.Low_Level.nats_status_h.jsErrCode)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:8282
   with Import => True, Convention => C, External_Name => "js_UnpinConsumer";

   --* \brief Returns the jsConsumerInfo associated with this subscription.
   -- *
   -- * Returns the #jsConsumerInfo associated with this subscription.
   -- *
   -- * @param ci the location where to store the pointer to the new #jsConsumerInfo object.
   -- * @param sub the pointer to the #natsSubscription object.
   -- * @param opts the pointer to the #jsOptions object, possibly `NULL`.
   -- * @param errCode the location where to store the JetStream specific error code, or `NULL`
   -- * if not needed.
   --

   function natsSubscription_GetConsumerInfo
     (ci      : System.Address;
      sub     : access natsSubscription;
      opts    : access jsOptions;
      errCode : access NATS.Low_Level.nats_status_h.jsErrCode)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:8296
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsSubscription_GetConsumerInfo";

   --* \brief Returns the consumer sequence mismatch information.
   -- *
   -- * If `Heartbeat` is configured in #jsConsumerConfig object (or configured in an existing
   -- * JetStream consumer), the server sends heartbeats to the client at the given interval.
   -- *
   -- * Those heartbeats contains information that allow the application to detect a mismatch
   -- * between the server and client's view of the state of the consumer.
   -- *
   -- * If the library detects a sequence mismatch, the behavior is different depending on
   -- * the type of subscription:
   -- *
   -- * * For asynchronous subscriptions: the error #NATS_MISMATCH is published to the error handler
   -- * (see #natsOptions_SetErrorHandler).
   -- * * For synchronous subscriptions: the next call to #natsSubscription_NextMsg() will
   -- * return the error #NATS_MISMATCH (but will succeed afterwards).
   -- *
   -- * In both cases, the user should check what the mismatch is using this function and
   -- * possibly recreate the consumer based on the provided information.
   -- *
   -- * \note For a valid JetStream subscription, this function will return #NATS_NOT_FOUND
   -- * if no consumer sequence mismatch has been detected.
   -- *
   -- * @see jsConsumerSequenceMismatch
   -- *
   -- * @param csm the pointer location where to copy the consumer sequence mismatch information.
   -- * @param sub the pointer to the #natsSubscription object.
   --

   function natsSubscription_GetSequenceMismatch
     (csm : access jsConsumerSequenceMismatch; sub : access natsSubscription)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:8327
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsSubscription_GetSequenceMismatch";

   --* @}
   -- end of jsSubGroup
   --* \defgroup jsMsg Messages
   -- *
   -- *  Function specific to JetStream messages
   -- *  @{
   --

   --* \brief Returns metadata from this JetStream message.
   -- *
   -- * This works only for JetStream messages that have been received through
   -- * a subscription callback or calling #natsSubscription_NextMsg.
   -- *
   -- * \note The user must destroy the returned object with #jsMsgMetaData_Destroy.
   -- *
   -- * \note This function will return an error for non JetStream messages.
   -- *
   -- * @param new_meta the location where to store the pointer to the newly created
   -- * #jsMsgMetaData object.
   -- * @param msg the pointer to the #natsMsg object, which should be a JetStream
   -- * message received through a subscription callback or #natsSubscription_NextMsg.
   --

   function natsMsg_GetMetaData
     (new_meta : System.Address; msg : access natsMsg)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:8352
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsMsg_GetMetaData";

   --* \brief Destroys the message metadata object.
   -- *
   -- * Releases memory allocated for this #jsMsgMetaData object.
   -- *
   -- * @param meta the pointer to the #jsMsgMetaData object.
   --

   procedure jsMsgMetaData_Destroy
     (meta : access jsMsgMetaData)  -- nats/nats.h:8361
   with
     Import        => True,
     Convention    => C,
     External_Name => "jsMsgMetaData_Destroy";

   --* \brief Acknowledges a message.
   -- *
   -- * This tells the server that the message was successfully processed and
   -- * it can move on to the next message.
   -- *
   -- * @param msg the pointer to the #natsMsg object.
   -- * @param opts the pointer to the #jsOptions object, possibly `NULL`.
   --

   function natsMsg_Ack
     (msg : access natsMsg; opts : access jsOptions)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:8372
   with Import => True, Convention => C, External_Name => "natsMsg_Ack";

   --* \brief Acknowledges a message and wait for a confirmation.
   -- *
   -- * This is the synchronous version of #natsMsg_Ack. This indicates successful
   -- * message processing, and waits for confirmation from the server that
   -- * the acknowledgment has been processed.
   -- *
   -- * @param msg the pointer to the #natsMsg object.
   -- * @param opts the pointer to the #jsOptions object, possibly `NULL`.
   -- * @param errCode the location where to store the JetStream specific error code, or `NULL`
   -- * if not needed.
   --

   function natsMsg_AckSync
     (msg     : access natsMsg;
      opts    : access jsOptions;
      errCode : access NATS.Low_Level.nats_status_h.jsErrCode)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:8386
   with Import => True, Convention => C, External_Name => "natsMsg_AckSync";

   --* \brief Negatively acknowledges a message.
   -- *
   -- * This tells the server to redeliver the message. You can configure the
   -- * number of redeliveries by passing `MaxDeliver` when you subscribe.
   -- *
   -- * The default is infinite redeliveries.
   -- *
   -- * @param msg the pointer to the #natsMsg object.
   -- * @param opts the pointer to the #jsOptions object, possibly `NULL`.
   --

   function natsMsg_Nak
     (msg : access natsMsg; opts : access jsOptions)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:8399
   with Import => True, Convention => C, External_Name => "natsMsg_Nak";

   --* \brief Negatively acknowledges a message.
   -- *
   -- * This tells the server to redeliver the message after the given `delay`
   -- * duration expressed in milliseconds. You can configure the number of
   -- * redeliveries by passing `MaxDeliver` when you subscribe.
   -- *
   -- * The default is infinite redeliveries.
   -- *
   -- * @param msg the pointer to the #natsMsg object.
   -- * @param delay the amount of time before the redelivery expressed in milliseconds.
   -- * @param opts the pointer to the #jsOptions object, possibly `NULL`.
   --

   function natsMsg_NakWithDelay
     (msg     : access natsMsg;
      c_delay : Interfaces.Integer_64;
      opts    : access jsOptions)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:8414
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsMsg_NakWithDelay";

   --* \brief Resets redelivery timer on the server.
   -- *
   -- * This tells the server that this message is being worked on. It resets
   -- * the redelivery timer on the server.
   -- *
   -- * @param msg the pointer to the #natsMsg object.
   -- * @param opts the pointer to the #jsOptions object, possibly `NULL`.
   --

   function natsMsg_InProgress
     (msg : access natsMsg; opts : access jsOptions)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:8425
   with Import => True, Convention => C, External_Name => "natsMsg_InProgress";

   --* \brief Abandon this message.
   -- *
   -- * This tells the server to not redeliver this message, regardless of
   -- * the value `MaxDeliver`.
   -- *
   -- * @param msg the pointer to the #natsMsg object.
   -- * @param opts the pointer to the #jsOptions object, possibly `NULL`.
   --

   function natsMsg_Term
     (msg : access natsMsg; opts : access jsOptions)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:8436
   with Import => True, Convention => C, External_Name => "natsMsg_Term";

   --* \brief Returns the sequence number of this JetStream message.
   -- *
   -- * Returns the sequence number of this JetStream message, or `0` if `msg` is `NULL`
   -- * or not a JetStream message.
   -- *
   -- * \note This applies to JetStream messages retrieved with #js_GetMsg or #js_GetLastMsg.
   -- *
   -- * @param msg the pointer to the #natsMsg object.
   --

   function natsMsg_GetSequence
     (msg : access natsMsg) return Interfaces.Unsigned_64  -- nats/nats.h:8448
   with
     Import        => True,
     Convention    => C,
     External_Name => "natsMsg_GetSequence";

   --* \brief Returns the timestamp (in UTC) of this JetStream message.
   -- *
   -- * Returns the timestamp (in UTC) of this JetStream message, or `0` if `msg` is `NULL`
   -- * or not a JetStream message.
   -- *
   -- * \note This applies to JetStream messages retrieved with #js_GetMsg or #js_GetLastMsg.
   -- *
   -- * @param msg the pointer to the #natsMsg object.
   --

   function natsMsg_GetTime
     (msg : access natsMsg) return Interfaces.Integer_64  -- nats/nats.h:8460
   with Import => True, Convention => C, External_Name => "natsMsg_GetTime";

   --* @}
   -- end of jsMsg
   --* @}
   -- end of jsGroup
   --* \defgroup kvGroup KeyValue store
   -- *
   -- * A KeyValue store is a materialized view of JetStream.
   -- *
   -- *  @{
   --

   --* \defgroup kvGroupMgt KeyValue store management
   -- *
   -- * These functions allow to create, get or delete a KeyValue store.
   -- *
   -- *  @{
   --

   --* \brief Initializes a KeyValue configuration structure.
   -- *
   -- * Use this before setting specific #kvConfig options and passing it to #js_CreateKeyValue.
   -- *
   -- * @see js_CreateKeyValue
   -- *
   -- * @param cfg the pointer to the stack variable #kvConfig to initialize.
   --

   function kvConfig_Init
     (cfg : access kvConfig)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:8489
   with Import => True, Convention => C, External_Name => "kvConfig_Init";

   --* \brief Creates a KeyValue store with a given configuration.
   -- *
   -- * Creates a KeyValue store with a given configuration.
   -- *
   -- * Bucket names are restricted to this set of characters: `A-Z`, `a-z`, `0-9`, `_` and `-`.
   -- *
   -- * \note The return #kvStore object needs to be destroyed using #kvStore_Destroy when
   -- * no longer needed to free allocated memory. This is different from deleting a KeyValue store
   -- * from the server using the #js_DeleteKeyValue API.
   -- *
   -- * @param new_kv the location where to store the newly created #kvStore object.
   -- * @param js the pointer to the #jsCtx object.
   -- * @param cfg the pointer to the #kvConfig configuration information used to create the #kvStore object.
   --

   function js_CreateKeyValue
     (new_kv : System.Address; js : access jsCtx; cfg : access kvConfig)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:8506
   with Import => True, Convention => C, External_Name => "js_CreateKeyValue";

   --* \brief Looks-up and binds to an existing KeyValue store.
   -- *
   -- * This call is when the user wants to use an existing KeyValue store.
   -- * If the store does not already exists, an error is returned.
   -- *
   -- * Bucket names are restricted to this set of characters: `A-Z`, `a-z`, `0-9`, `_` and `-`.
   -- *
   -- * \note The return #kvStore object needs to be destroyed using #kvStore_Destroy when
   -- * no longer needed to free allocated memory. This is different from deleting a KeyValue store
   -- * from the server using the #js_DeleteKeyValue API.
   -- *
   -- * @param new_kv the location where to store the newly created #kvStore object.
   -- * @param js the pointer to the #jsCtx object.
   -- * @param bucket the name of the bucket of the existing KeyValue store.
   --

   function js_KeyValue
     (new_kv : System.Address;
      js     : access jsCtx;
      bucket : Interfaces.C.Strings.chars_ptr)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:8524
   with Import => True, Convention => C, External_Name => "js_KeyValue";

   --* \brief Deletes a KeyValue store.
   -- *
   -- * This will delete the KeyValue store with the `bucket` name.
   -- *
   -- * Bucket names are restricted to this set of characters: `A-Z`, `a-z`, `0-9`, `_` and `-`.
   -- *
   -- * @param js the pointer to the #jsCtx object.
   -- * @param bucket the name of the bucket of the existing KeyValue store.
   --

   function js_DeleteKeyValue
     (js : access jsCtx; bucket : Interfaces.C.Strings.chars_ptr)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:8536
   with Import => True, Convention => C, External_Name => "js_DeleteKeyValue";

   --* \brief Destroys a KeyValue store object.
   -- *
   -- * This will simply free memory resources in the library for this #kvStore,
   -- * but does not delete the KeyValue store in the server.
   -- *
   -- * @param kv the pointer to the #kvStore object.
   --

   procedure kvStore_Destroy (kv : access kvStore)  -- nats/nats.h:8546
   with Import => True, Convention => C, External_Name => "kvStore_Destroy";

   --* @}
   -- end of  kvGroupMgt
   --* \defgroup kvEntry KeyValue store entries
   -- *
   -- * These functions allow to inspect a the value, or entry, of a given key.
   -- *
   -- *  @{
   --

   --* \brief Returns the name of the bucket the data was loaded from.
   -- *
   -- * Returns the name of the bucket the data was loaded from, or `NULL` if `e` itself is `NULL`.
   -- *
   -- * @param e the pointer to the #kvEntry object.
   --

   function kvEntry_Bucket
     (e : access constant kvEntry)
      return Interfaces.C.Strings.chars_ptr  -- nats/nats.h:8564
   with Import => True, Convention => C, External_Name => "kvEntry_Bucket";

   --* \brief Returns the name of the key that was retrieved.
   -- *
   -- * Returns the name of the key that was retrieved, or `NULL` if `e` itself is `NULL`.
   -- *
   -- * @param e the pointer to the #kvEntry object.
   --

   function kvEntry_Key
     (e : access constant kvEntry)
      return Interfaces.C.Strings.chars_ptr  -- nats/nats.h:8573
   with Import => True, Convention => C, External_Name => "kvEntry_Key";

   --* \brief Returns the value for this key.
   -- *
   -- * Returns the value for this key, or `NULL` if `e` itself is `NULL`.
   -- *
   -- * @param e the pointer to the #kvEntry object.
   --

   function kvEntry_Value
     (e : access constant kvEntry) return System.Address  -- nats/nats.h:8582
   with Import => True, Convention => C, External_Name => "kvEntry_Value";

   --* \brief Returns the value length for this key.
   -- *
   -- * Returns the value length for this key, or `-1` if `e` itself is `NULL`.
   -- *
   -- * @param e the pointer to the #kvEntry object.
   --

   function kvEntry_ValueLen
     (e : access constant kvEntry) return int  -- nats/nats.h:8591
   with Import => True, Convention => C, External_Name => "kvEntry_ValueLen";

   --* \brief Returns the value, as a string, for this key.
   -- *
   -- * If the value is an actual string, this call will return a NULL terminating string (`const char*`),
   -- * or `NULL` if `e` itself is `NULL`.
   -- *
   -- * @param e the pointer to the #kvEntry object.
   --

   function kvEntry_ValueString
     (e : access constant kvEntry)
      return Interfaces.C.Strings.chars_ptr  -- nats/nats.h:8601
   with
     Import        => True,
     Convention    => C,
     External_Name => "kvEntry_ValueString";

   --* \brief Returns the unique sequence for this value.
   -- *
   -- * Returns the unique sequence for this value, or `0` if `e` itself is `NULL`.
   -- *
   -- * @param e the pointer to the #kvEntry object.
   --

   function kvEntry_Revision
     (e : access constant kvEntry)
      return Interfaces.Unsigned_64  -- nats/nats.h:8610
   with Import => True, Convention => C, External_Name => "kvEntry_Revision";

   --* \brief Returns the time (in UTC) the data was put in the bucket.
   -- *
   -- * Returns the time (in UTC) the data was put in the bucket, or `0` if `e` itself is `NULL`.
   -- *
   -- * @param e the pointer to the #kvEntry object.
   --

   function kvEntry_Created
     (e : access constant kvEntry)
      return Interfaces.Integer_64  -- nats/nats.h:8619
   with Import => True, Convention => C, External_Name => "kvEntry_Created";

   --* \brief Returns the distance from the latest value.
   -- *
   -- * Returns the distance from the latest value, or `0` if `e` itself is `NULL`.
   -- *
   -- * If history is enabled this is effectively the index of the historical value,
   -- * 0 for latest, 1 for most recent etc...
   -- *
   -- * @param e the pointer to the #kvEntry object.
   --

   function kvEntry_Delta
     (e : access constant kvEntry)
      return Interfaces.Unsigned_64  -- nats/nats.h:8631
   with Import => True, Convention => C, External_Name => "kvEntry_Delta";

   --* \brief Returns the type of operation of this value.
   -- *
   -- * Returns the type of operation of this value.
   -- *
   -- * @see kvOperation
   -- *
   -- * @param e the pointer to the #kvEntry object.
   --

   function kvEntry_Operation
     (e : access constant kvEntry) return kvOperation  -- nats/nats.h:8642
   with Import => True, Convention => C, External_Name => "kvEntry_Operation";

   --* \brief Destroys the KeyValue entry object.
   -- *
   -- * Releases memory allocated for this #kvEntry object.
   -- *
   -- * @param e the pointer to the #kvEntry object.
   --

   procedure kvEntry_Destroy (e : access kvEntry)  -- nats/nats.h:8651
   with Import => True, Convention => C, External_Name => "kvEntry_Destroy";

   --* @}
   -- end of kvEntry
   --* \brief Returns the latest entry for the key.
   -- *
   -- * Returns the latest entry for the key.
   -- *
   -- * \note The entry should be destroyed to release memory using #kvEntry_Destroy.
   -- *
   -- * @param new_entry the location where to store the pointer to the entry associated with the `key`.
   -- * @param kv the pointer to the #kvStore object.
   -- * @param key the name of the key.
   --

   function kvStore_Get
     (new_entry : System.Address;
      kv        : access kvStore;
      key       : Interfaces.C.Strings.chars_ptr)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:8666
   with Import => True, Convention => C, External_Name => "kvStore_Get";

   --* \brief Asynchronously returns the latest entry for the key.
   -- *
   -- * Starts the retrieval of the latest entry for the given key and returns
   -- * immediately, without waiting for the server's response. The provided
   -- * callback is invoked when the entry (or the reason why it could not be
   -- * retrieved) is available.
   -- *
   -- * \note The callback is invoked exactly once, and only if this call returns
   -- * #NATS_OK. See #kvGetCb for the statuses it can receive, and for the threads
   -- * it runs on (a library thread, possibly before this call returns).
   -- *
   -- * To process the entry from an application thread instead, the callback can
   -- * simply hand it over, for instance:
   -- *
   -- * \code{.unparsed}
   -- * // One object per get, so that a failed get (NULL entry) can still be
   -- * // tied to its key.
   -- * typedef struct
   -- * {
   -- *     const char  *key;
   -- *     kvEntry     *entry;
   -- *     natsStatus  status;
   -- *
   -- * } getResult;
   -- *
   -- * static myWorkQueue q; // thread-safe FIFO of getResult
   -- *
   -- * static void
   -- * getCompleted(kvStore *kv, kvEntry *e, natsStatus s, void *closure)
   -- * {
   -- *     getResult *r = (getResult*) closure;
   -- *
   -- *     // The entry (NULL if s != NATS_OK) is now owned by the application,
   -- *     // which must eventually call kvEntry_Destroy.
   -- *     r->entry  = e;
   -- *     r->status = s;
   -- *     myWorkQueue_Push(&q, r);
   -- * }
   -- *
   -- * // ...
   -- * r->key = "key";
   -- * s = kvStore_GetAsync(kv, r->key, getCompleted, (void*) r);
   -- * \endcode
   -- *
   -- * A complete program along these lines is in `examples/kv-get-async.c`.
   -- *
   -- * @see kvGetCb
   -- *
   -- * @param kv the pointer to the #kvStore object.
   -- * @param key the name of the key.
   -- * @param cb the callback function to invoke when the entry is retrieved.
   -- * @param cbClosure a pointer to an user defined object (can be `NULL`).
   --

   function kvStore_GetAsync
     (kv        : access kvStore;
      key       : Interfaces.C.Strings.chars_ptr;
      cb        : kvGetCb;
      cbClosure : System.Address)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:8722
   with Import => True, Convention => C, External_Name => "kvStore_GetAsync";

   --* \brief Returns the entry at the specific revision for the key.
   -- *
   -- * Returns the entry at the specific revision for the key, or #NATS_NOT_FOUND if there is no
   -- * entry for that key and revision.
   -- *
   -- * \note The entry should be destroyed to release memory using #kvEntry_Destroy.
   -- *
   -- * @param new_entry the location where to store the pointer to the entry associated with the `key`.
   -- * @param kv the pointer to the #kvStore object.
   -- * @param key the name of the key.
   -- * @param revision the revision of the entry (must be > 0).
   --

   function kvStore_GetRevision
     (new_entry : System.Address;
      kv        : access kvStore;
      key       : Interfaces.C.Strings.chars_ptr;
      revision  : Interfaces.Unsigned_64)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:8737
   with
     Import        => True,
     Convention    => C,
     External_Name => "kvStore_GetRevision";

   --* \brief Places the new value for the key into the store.
   -- *
   -- * Places the new value for the key into the store.
   -- *
   -- * @param rev the location where to store the revision of this value, or `NULL` if the stream information is not needed.
   -- * @param kv the pointer to the #kvStore object.
   -- * @param key the name of the key.
   -- * @param data the pointer to the data in memory.
   -- * @param len the number of bytes to copy from the data's memory location.
   --

   function kvStore_Put
     (rev  : access Interfaces.Unsigned_64;
      kv   : access kvStore;
      key  : Interfaces.C.Strings.chars_ptr;
      data : System.Address;
      len  : int)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:8750
   with Import => True, Convention => C, External_Name => "kvStore_Put";

   --* \brief Places the new value (as a string) for the key into the store.
   -- *
   -- * Places the new value, as a string, for the key into the store.
   -- *
   -- * \note This is equivalent of calling #kvStore_Put with `(int) strlen(data)`.
   -- *
   -- * \warning The NULL terminating character is not included in the number of bytes stored in the KeyValue store.
   -- *
   -- * @param rev the location where to store the revision of this value, or `NULL` if the stream information is not needed.
   -- * @param kv the pointer to the #kvStore object.
   -- * @param key the name of the key.
   -- * @param data the pointer to the string to store.
   --

   function kvStore_PutString
     (rev  : access Interfaces.Unsigned_64;
      kv   : access kvStore;
      key  : Interfaces.C.Strings.chars_ptr;
      data : Interfaces.C.Strings.chars_ptr)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:8766
   with Import => True, Convention => C, External_Name => "kvStore_PutString";

   --* \brief Places the value for the key into the store if and only if the key does not exist.
   -- *
   -- * Places the value for the key into the store if and only if the key does not exist.
   -- *
   -- * @param rev the location where to store the revision of this value, or `NULL` if the stream information is not needed.
   -- * @param kv the pointer to the #kvStore object.
   -- * @param key the name of the key.
   -- * @param data the pointer to the data in memory.
   -- * @param len the number of bytes to copy from the data's memory location.
   --

   function kvStore_Create
     (rev  : access Interfaces.Unsigned_64;
      kv   : access kvStore;
      key  : Interfaces.C.Strings.chars_ptr;
      data : System.Address;
      len  : int)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:8779
   with Import => True, Convention => C, External_Name => "kvStore_Create";

   --* \brief Places the value (as a string) for the key into the store if and only if the key does not exist.
   -- *
   -- * Places the value (as a string) for the key into the store if and only if the key does not exist.
   -- *
   -- * \note This is equivalent of calling #kvStore_Create with `(int) strlen(data)`.
   -- *
   -- * \warning The NULL terminating character is not included in the number of bytes stored in the KeyValue store.
   -- *
   -- * @param rev the location where to store the revision of this value, or `NULL` if the stream information is not needed.
   -- * @param kv the pointer to the #kvStore object.
   -- * @param key the name of the key.
   -- * @param data the pointer to the string.
   --

   function kvStore_CreateString
     (rev  : access Interfaces.Unsigned_64;
      kv   : access kvStore;
      key  : Interfaces.C.Strings.chars_ptr;
      data : Interfaces.C.Strings.chars_ptr)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:8795
   with
     Import        => True,
     Convention    => C,
     External_Name => "kvStore_CreateString";

   --* \brief Create-if-absent with a per-key TTL.
   -- *
   -- * Like #kvStore_Create, but the new value is published with a per-message TTL so the
   -- * server expires this key after `ttl` milliseconds. Re-creating over an existing
   -- * delete/purge/MaxAge marker succeeds and keeps the TTL (the marker-aware create path
   -- * is reused). Requires the bucket to have been created with `kvConfig.LimitMarkerTTL > 0`
   -- * and nats-server v2.11+; otherwise the server rejects the TTL (JSMessageTTLDisabledErr).
   -- * The server requires the TTL to be at least 1 second (1000 ms); a smaller value is
   -- * rejected with JSMessageTTLInvalidErr.
   -- *
   -- * @param rev the location where to store the revision of this value, or `NULL`.
   -- * @param kv the pointer to the #kvStore object.
   -- * @param key the name of the key.
   -- * @param data the pointer to the data in memory.
   -- * @param len the number of bytes to copy from the data's memory location.
   -- * @param ttl per-key time-to-live in milliseconds (`<= 0` means no TTL — same as #kvStore_Create).
   --

   function kvStore_CreateWithTTL
     (rev  : access Interfaces.Unsigned_64;
      kv   : access kvStore;
      key  : Interfaces.C.Strings.chars_ptr;
      data : System.Address;
      len  : int;
      ttl  : Interfaces.Integer_64)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:8815
   with
     Import        => True,
     Convention    => C,
     External_Name => "kvStore_CreateWithTTL";

   --* \brief String variant of #kvStore_CreateWithTTL.
   -- *
   -- * \note Equivalent of calling #kvStore_CreateWithTTL with `(int) strlen(data)`.
   --

   function kvStore_CreateStringWithTTL
     (rev  : access Interfaces.Unsigned_64;
      kv   : access kvStore;
      key  : Interfaces.C.Strings.chars_ptr;
      data : Interfaces.C.Strings.chars_ptr;
      ttl  : Interfaces.Integer_64)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:8822
   with
     Import        => True,
     Convention    => C,
     External_Name => "kvStore_CreateStringWithTTL";

   --* \brief Updates the value for the key into the store if and only if the latest revision matches.
   -- *
   -- * Updates the value for the key into the store if and only if the latest revision matches.
   -- *
   -- * @param rev the location where to store the revision of this value, or `NULL` if the stream information is not needed.
   -- * @param kv the pointer to the #kvStore object.
   -- * @param key the name of the key.
   -- * @param data the pointer to the data in memory.
   -- * @param len the number of bytes to copy from the data's memory location.
   -- * @param last the expected latest revision prior to the update.
   --

   function kvStore_Update
     (rev  : access Interfaces.Unsigned_64;
      kv   : access kvStore;
      key  : Interfaces.C.Strings.chars_ptr;
      data : System.Address;
      len  : int;
      last : Interfaces.Unsigned_64)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:8836
   with Import => True, Convention => C, External_Name => "kvStore_Update";

   --* \brief Updates the value (as a string) for the key into the store if and only if the latest revision matches.
   -- *
   -- * Updates the value (as a string) for the key into the store if and only if the latest revision matches.
   -- *
   -- * \note This is equivalent of calling #kvStore_Update with `(int) strlen(data)`.
   -- *
   -- * \warning The NULL terminating character is not included in the number of bytes stored in the KeyValue store.
   -- *
   -- * @param rev the location where to store the revision of this value, or `NULL` if the stream information is not needed.
   -- * @param kv the pointer to the #kvStore object.
   -- * @param key the name of the key.
   -- * @param data the pointer to the string.
   -- * @param last the expected latest revision prior to the update.
   --

   function kvStore_UpdateString
     (rev  : access Interfaces.Unsigned_64;
      kv   : access kvStore;
      key  : Interfaces.C.Strings.chars_ptr;
      data : Interfaces.C.Strings.chars_ptr;
      last : Interfaces.Unsigned_64)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:8853
   with
     Import        => True,
     Convention    => C,
     External_Name => "kvStore_UpdateString";

   --* \brief Updates a key with a per-key TTL if and only if the latest revision matches.
   -- *
   -- * Like #kvStore_Update, but the new value is published with a per-message TTL so the
   -- * server expires this key after `ttl` milliseconds. The TTL is set on the same CAS
   -- * publish, so a plain update can adopt a TTL atomically. Requires the bucket to have
   -- * been created with `kvConfig.LimitMarkerTTL > 0` and nats-server v2.11+; otherwise the
   -- * server rejects the TTL (JSMessageTTLDisabledErr). The server requires the TTL to be at
   -- * least 1 second (1000 ms); a smaller value is rejected with JSMessageTTLInvalidErr.
   -- *
   -- * @param rev the location where to store the revision of this value, or `NULL`.
   -- * @param kv the pointer to the #kvStore object.
   -- * @param key the name of the key.
   -- * @param data the pointer to the data in memory.
   -- * @param len the number of bytes to copy from the data's memory location.
   -- * @param last the expected latest revision prior to the update.
   -- * @param ttl per-key time-to-live in milliseconds (`<= 0` means no TTL — same as #kvStore_Update).
   --

   function kvStore_UpdateWithTTL
     (rev  : access Interfaces.Unsigned_64;
      kv   : access kvStore;
      key  : Interfaces.C.Strings.chars_ptr;
      data : System.Address;
      len  : int;
      last : Interfaces.Unsigned_64;
      ttl  : Interfaces.Integer_64)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:8873
   with
     Import        => True,
     Convention    => C,
     External_Name => "kvStore_UpdateWithTTL";

   --* \brief String variant of #kvStore_UpdateWithTTL.
   -- *
   -- * \note Equivalent of calling #kvStore_UpdateWithTTL with `(int) strlen(data)`.
   --

   function kvStore_UpdateStringWithTTL
     (rev  : access Interfaces.Unsigned_64;
      kv   : access kvStore;
      key  : Interfaces.C.Strings.chars_ptr;
      data : Interfaces.C.Strings.chars_ptr;
      last : Interfaces.Unsigned_64;
      ttl  : Interfaces.Integer_64)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:8880
   with
     Import        => True,
     Convention    => C,
     External_Name => "kvStore_UpdateStringWithTTL";

   --* \brief Deletes a key by placing a delete marker and leaving all revisions.
   -- *
   -- * Deletes a key by placing a delete marker and leaving all revisions.
   -- *
   -- * @param kv the pointer to the #kvStore object.
   -- * @param key the name of the key.
   --

   function kvStore_Delete
     (kv : access kvStore; key : Interfaces.C.Strings.chars_ptr)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:8890
   with Import => True, Convention => C, External_Name => "kvStore_Delete";

   --* \brief Deletes a key by placing a purge marker and removing all revisions.
   -- *
   -- * Deletes a key by placing a purge marker and removing all revisions.
   -- *
   -- * @param kv the pointer to the #kvStore object.
   -- * @param key the name of the key.
   -- * @param opts the pointer to the #kvPurgeOptions, possibly `NULL`.
   --

   function kvStore_Purge
     (kv   : access kvStore;
      key  : Interfaces.C.Strings.chars_ptr;
      opts : access constant kvPurgeOptions)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:8901
   with Import => True, Convention => C, External_Name => "kvStore_Purge";

   --* \brief Initializes a KeyValue watcher options structure.
   -- *
   -- * Use this before setting specific watcher options and passing it
   -- * to #kvStore_Watch.
   -- *
   -- * @param opts the pointer to the #kvWatchOptions to initialize.
   --

   function kvWatchOptions_Init
     (opts : access kvWatchOptions)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:8911
   with
     Import        => True,
     Convention    => C,
     External_Name => "kvWatchOptions_Init";

   --* \brief Initializes a KeyValue purge options structure.
   -- *
   -- * Use this before setting specific purge options and passing it
   -- * to #kvStore_Purge or #kvStore_PurgeDeletes.
   -- *
   -- * @param opts the pointer to the #kvPurgeOptions to initialize.
   --

   function kvPurgeOptions_Init
     (opts : access kvPurgeOptions)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:8921
   with
     Import        => True,
     Convention    => C,
     External_Name => "kvPurgeOptions_Init";

   --* \brief Purge and removes delete markers.
   -- *
   -- * Removes data and delete markers, but may keep the markers that are considered
   -- * more recent than a certain threshold (default is 30 minutes).
   -- *
   -- * This is a maintenance option if there is a larger buildup of delete markers.
   -- *
   -- * \note Use #kvPurgeOptions.Timeout to specify how long to wait (in milliseconds)
   -- * in gathering all keys that have purge markers. This function will still
   -- * purge some of the keys and return #NATS_TIMEOUT to indicate that it may not
   -- * have deleted them all.
   -- *
   -- * @see kvPurgeOptions_Init
   -- *
   -- * @param kv the pointer to the #kvStore object.
   -- * @param opts the pointer to the #kvPurgeOptions, possibly `NULL`.
   --

   function kvStore_PurgeDeletes
     (kv : access kvStore; opts : access constant kvPurgeOptions)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:8941
   with
     Import        => True,
     Convention    => C,
     External_Name => "kvStore_PurgeDeletes";

   --* \brief Returns a watcher for any updates to keys that match the `keys` argument.
   -- *
   -- * Returns a watcher for any updates to keys that match the `keys` argument, which
   -- * could include wildcard.
   -- *
   -- * A `NULL` entry will be posted when the watcher has received all initial values.
   -- *
   -- * Call #kvWatcher_Next to get the next #kvEntry.
   -- *
   -- * \note The watcher should be destroyed to release memory using #kvWatcher_Destroy.
   -- *
   -- * @param new_watcher the location where to store the pointer to the new #kvWatcher object.
   -- * @param kv the pointer to the #kvStore object.
   -- * @param keys the keys (wildcard possible) to create the watcher for.
   -- * @param opts the watcher options, possibly `NULL`.
   --

   function kvStore_Watch
     (new_watcher : System.Address;
      kv          : access kvStore;
      keys        : Interfaces.C.Strings.chars_ptr;
      opts        : access constant kvWatchOptions)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:8960
   with Import => True, Convention => C, External_Name => "kvStore_Watch";

   --* \brief Returns a watcher for any updates to keys that match one of the
   -- * `keys` argument.
   -- *
   -- * Returns a watcher for any updates to keys that match the one of `keys`
   -- * argument, which could include wildcards.
   -- *
   -- * A `NULL` entry will be posted when the watcher has received all initial
   -- * values.
   -- *
   -- * Call #kvWatcher_Next to get the next #kvEntry.
   -- *
   -- * \note The watcher should be destroyed to release memory using
   -- * #kvWatcher_Destroy.
   -- *
   -- * @param new_watcher the location where to store the pointer to the new
   -- * #kvWatcher object.
   -- * @param kv the pointer to the #kvStore object.
   -- * @param keys the keys (wildcard possible) to create the watcher for.
   -- * @param numKeys the number of keys in the `keys` array.
   -- * @param opts the watcher options, possibly `NULL`.
   --

   function kvStore_WatchMulti
     (new_watcher : System.Address;
      kv          : access kvStore;
      keys        : System.Address;
      numKeys     : int;
      opts        : access constant kvWatchOptions)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:8984
   with Import => True, Convention => C, External_Name => "kvStore_WatchMulti";

   --* \brief Returns a watcher for any updates to any keys of the KeyValue store bucket.
   -- *
   -- * Returns a watcher for any updates to any keys of the KeyValue store bucket.
   -- *
   -- * A `NULL` entry will be posted when the watcher has received all initial values.
   -- *
   -- * Call #kvWatcher_Next to get the next #kvEntry.
   -- *
   -- * \note The watcher should be destroyed to release memory using #kvWatcher_Destroy.
   -- *
   -- * @param new_watcher the location where to store the pointer to the new #kvWatcher object.
   -- * @param kv the pointer to the #kvStore object.
   -- * @param opts the watcher options, possibly `NULL`.
   --

   function kvStore_WatchAll
     (new_watcher : System.Address;
      kv          : access kvStore;
      opts        : access constant kvWatchOptions)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:9001
   with Import => True, Convention => C, External_Name => "kvStore_WatchAll";

   --* \brief Returns all keys in the bucket.
   -- *
   -- * Returns all keys in the bucket.
   -- *
   -- * \note Use #kvWatchOptions.Timeout to specify how long to wait (in milliseconds)
   -- * to gather all keys for this bucket. If the deadline is reached, this function
   -- * will return #NATS_TIMEOUT and no keys.
   -- *
   -- * \warning The user should call #kvKeysList_Destroy to release memory allocated
   -- * for the entries list.
   -- *
   -- * @see kvWatchOptions_Init
   -- * @see kvKeysList_Destroy
   -- *
   -- * @param list list the pointer to a #kvKeysList that will be initialized and filled with resulting key strings.
   -- * @param kv the pointer to the #kvStore object.
   -- * @param opts the history options, possibly `NULL`.
   --

   function kvStore_Keys
     (list : access kvKeysList;
      kv   : access kvStore;
      opts : access constant kvWatchOptions)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:9022
   with Import => True, Convention => C, External_Name => "kvStore_Keys";

   --* \brief Returns all keys in the bucket which matches the list of subject like filters.
   -- *
   -- * Get a list of the keys in a bucket filtered by a
   -- * subject-like string, for instance "key" or "key.foo.*" or "key.>"
   -- * Any deleted or purged keys will not be returned.
   -- *
   -- * \note Use #kvWatchOptions.Timeout to specify how long to wait (in milliseconds)
   -- * to gather all keys for this bucket. If the deadline is reached, this function
   -- * will return #NATS_TIMEOUT and no keys.
   -- *
   -- * \warning The user should call #kvKeysList_Destroy to release memory allocated
   -- * for the entries list.
   -- *
   -- * @see kvWatchOptions_Init
   -- * @see kvKeysList_Destroy
   -- * @see kvStore_WatchMulti
   -- *
   -- * @param list the pointer to a #kvKeysList that will be initialized and filled with resulting key strings.
   -- * @param kv the pointer to the #kvStore object.
   -- * @param filters the list of subject filters. Cannot be `NULL`.
   -- * @param numFilters number of filters. Cannot be 0.
   -- * @param opts the history options, possibly `NULL`.
   --

   function kvStore_KeysWithFilters
     (list       : access kvKeysList;
      kv         : access kvStore;
      filters    : System.Address;
      numFilters : int;
      opts       : access constant kvWatchOptions)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:9048
   with
     Import        => True,
     Convention    => C,
     External_Name => "kvStore_KeysWithFilters";

   --* \brief Destroys this list of KeyValue store key strings.
   -- *
   -- * This function iterates through the list of all key strings and free them.
   -- * It then frees the array that was allocated to hold pointers to those keys.
   -- *
   -- * \note The #kvKeysList object itself is not freed since it is expected that
   -- * users will pass a pointer to a stack object. Should the user create its own
   -- * object, it will be the user responsibility to free this object.
   -- *
   -- * @param list the #kvKeysList list of key strings to destroy.
   --

   procedure kvKeysList_Destroy (list : access kvKeysList)  -- nats/nats.h:9062
   with Import => True, Convention => C, External_Name => "kvKeysList_Destroy";

   --* \brief Returns all historical entries for the key.
   -- *
   -- * Returns all historical entries for the key
   -- *
   -- * Use the options to alter the behavior. For instance, if delete markers
   -- * are not desired, option #kvWatchOptions.IgnoreDeletes should be specified.
   -- *
   -- * \note Use #kvWatchOptions.Timeout to specify how long to wait (in milliseconds)
   -- * to gather all entries for this key. If the deadline is reached, this function
   -- * will return #NATS_TIMEOUT and no entries.
   -- *
   -- * \warning The user should call #kvEntryList_Destroy to release memory allocated
   -- * for the entries list.
   -- *
   -- * @see kvWatchOptions_Init
   -- * @see kvEntryList_Destroy
   -- *
   -- * @param list the pointer to a #kvEntryList that will be initialized and filled with resulting entries.
   -- * @param kv the pointer to the #kvStore object.
   -- * @param key the key for which the history is requested.
   -- * @param opts the history options, possibly `NULL`.
   --

   function kvStore_History
     (list : access kvEntryList;
      kv   : access kvStore;
      key  : Interfaces.C.Strings.chars_ptr;
      opts : access constant kvWatchOptions)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:9087
   with Import => True, Convention => C, External_Name => "kvStore_History";

   --* \brief Destroys this list of KeyValue store entries.
   -- *
   -- * This function iterates through the list of all entries and call #kvEntry_Destroy.
   -- * It then frees the array that was allocated to hold pointers to those entries.
   -- *
   -- * \note The #kvEntryList object itself is not freed since it is expected that
   -- * users will pass a pointer to a stack object. Should the user create its own
   -- * object, it will be the user responsibility to free this object.
   -- *
   -- * @param list the #kvEntryList list of #kvEntry objects to destroy.
   --

   procedure kvEntryList_Destroy
     (list : access kvEntryList)  -- nats/nats.h:9101
   with
     Import        => True,
     Convention    => C,
     External_Name => "kvEntryList_Destroy";

   --* \brief Returns the bucket name of this KeyValue store object.
   -- *
   -- * Returns the bucket name of this KeyValue store object, or `NULL` if
   -- * `kv` itself is NULL.
   -- *
   -- * \warning Do not free the string returned by this function.
   -- *
   -- * @param kv the pointer to the #kvStore object.
   --

   function kvStore_Bucket
     (kv : access constant kvStore)
      return Interfaces.C.Strings.chars_ptr  -- nats/nats.h:9113
   with Import => True, Convention => C, External_Name => "kvStore_Bucket";

   -- PurgeDeletes
   --* \brief Returns the status and configuration of a bucket.
   -- *
   -- * Returns the status and configuration of a bucket.
   -- *
   -- * \note The status should be destroyed to release memory using #kvStatus_Destroy.
   -- *
   -- * @param new_status the location where to store the status of this KeyValue store.
   -- * @param kv the pointer to the #kvStore object.
   --

   function kvStore_Status
     (new_status : System.Address; kv : access kvStore)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:9127
   with Import => True, Convention => C, External_Name => "kvStore_Status";

   --* \defgroup kvWatcher KeyValue store watcher
   -- *
   -- * These functions allow to receive updates for key(s) on a given bucket.
   -- *
   -- *  @{
   --

   --* \brief Returns the next entry for this watcher.
   -- *
   -- * Returns the next entry for this watcher. The entry may be `NULL`
   -- * (with #NATS_OK status) to indicate that the initial state has
   -- * been retrieved.
   -- *
   -- * If a thread is waiting on this call, it can be canceled with a call to
   -- * #kvWatcher_Stop.
   -- *
   -- * \note The entry should be destroyed to release memory using #kvEntry_Destroy.
   -- *
   -- * @param new_entry the location where to store the pointer to the #kvEntry object.
   -- * @param w the pointer to the #kvWatcher object.
   -- * @param timeout how long to wait (in milliseconds) for the next entry.
   --

   function kvWatcher_Next
     (new_entry : System.Address;
      w         : access kvWatcher;
      timeout   : Interfaces.Integer_64)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:9152
   with Import => True, Convention => C, External_Name => "kvWatcher_Next";

   --* \brief Stops the watcher.
   -- *
   -- * Stops the watcher. Stopping a stopped watcher returns #NATS_OK.
   -- *
   -- * After this call, new and existing calls to #kvWatcher_Next (that are waiting
   -- * for an update) will return with #NATS_ILLEGAL_STATE.
   -- *
   -- * @param w the pointer to the #kvWatcher object.
   --

   function kvWatcher_Stop
     (w : access kvWatcher)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:9164
   with Import => True, Convention => C, External_Name => "kvWatcher_Stop";

   --* \brief Destroys the KeyValue watcher object.
   -- *
   -- * Releases memory allocated for this #kvWatcher object.
   -- *
   -- * @param w the pointer to the #kvWatcher object.
   --

   procedure kvWatcher_Destroy (w : access kvWatcher)  -- nats/nats.h:9173
   with Import => True, Convention => C, External_Name => "kvWatcher_Destroy";

   --* @}
   -- end of kvWatcher
   --* \defgroup kvStatus KeyValue store status
   -- *
   -- * These functions allow to inspect the status of a bucket.
   -- *
   -- *  @{
   --

   --* \brief Returns the bucket name.
   -- *
   -- * Returns the bucket name, or `NULL` if `sts` itself is `NULL`.
   -- *
   -- * @param sts the pointer to the #kvStatus object.
   --

   function kvStatus_Bucket
     (sts : access constant kvStatus)
      return Interfaces.C.Strings.chars_ptr  -- nats/nats.h:9191
   with Import => True, Convention => C, External_Name => "kvStatus_Bucket";

   --* \brief Returns how many messages are in the bucket, including historical values.
   -- *
   -- * Returns how many messages are in the bucket, including historical values, or `0` if `sts` itself is `NULL`.
   -- *
   -- * @param sts the pointer to the #kvStatus object.
   --

   function kvStatus_Values
     (sts : access constant kvStatus)
      return Interfaces.Unsigned_64  -- nats/nats.h:9200
   with Import => True, Convention => C, External_Name => "kvStatus_Values";

   --* \brief Returns the configured history kept per key.
   -- *
   -- * Returns the configured history kept per key, or `0` if `sts` itself is `NULL`.
   -- *
   -- * @param sts the pointer to the #kvStatus object.
   --

   function kvStatus_History
     (sts : access constant kvStatus)
      return Interfaces.Integer_64  -- nats/nats.h:9209
   with Import => True, Convention => C, External_Name => "kvStatus_History";

   --* \brief Returns how long the bucket keeps values for.
   -- *
   -- * Returns how long the bucket keeps values for, or `0` if `sts` itself is `NULL`.
   -- *
   -- * @param sts the pointer to the #kvStatus object.
   --

   function kvStatus_TTL
     (sts : access constant kvStatus)
      return Interfaces.Integer_64  -- nats/nats.h:9218
   with Import => True, Convention => C, External_Name => "kvStatus_TTL";

   --* \brief Returns the number of replicas to keep for a bucket.
   -- *
   -- * Returns the number of replicas to keep for a bucket, or `0` if `sts` itself is `NULL`.
   -- *
   -- * @param sts the pointer to the #kvStatus object.
   --

   function kvStatus_Replicas
     (sts : access constant kvStatus)
      return Interfaces.Integer_64  -- nats/nats.h:9227
   with Import => True, Convention => C, External_Name => "kvStatus_Replicas";

   --* \brief Returns the size (in bytes) of this bucket.
   -- *
   -- * Returns the size (in bytes) of this bucket, or `0` if `sts` itself is `NULL`.
   -- *
   -- * @param sts the pointer to the #kvStatus object.
   --

   function kvStatus_Bytes
     (sts : access constant kvStatus)
      return Interfaces.Unsigned_64  -- nats/nats.h:9236
   with Import => True, Convention => C, External_Name => "kvStatus_Bytes";

   --* \brief Destroys the KeyValue status object.
   -- *
   -- * Releases memory allocated for this #kvStatus object.
   -- *
   -- * @param sts the pointer to the #kvStatus object.
   --

   procedure kvStatus_Destroy (sts : access kvStatus)  -- nats/nats.h:9245
   with Import => True, Convention => C, External_Name => "kvStatus_Destroy";

   --* @}
   -- end of kvStatus
   --* @}
   -- end of kvGroup
   --* \defgroup obsGroup Object Stores
   -- *
   -- * Object Stores offer a straightforward method for storing large objects
   -- * within JetStream. These stores are backed by a specially configured streams,
   -- * designed to efficiently and compactly store these objects.
   -- *
   -- * The Object Store, also known as a bucket, enables the execution of various
   -- * operations:
   -- *
   -- * - create an object store
   -- * - update an object store
   -- * - get an object store
   -- * - delete an object store
   -- * - list all objects in a bucket
   -- * - watch for changes on objects in a bucket
   -- * - create links to other objects or other buckets
   -- *
   -- * \warning Object Stores needs TLS to be able to generate and check SHA256 object
   -- * digests. If the library is compiled without TLS support, some of the features
   -- * will still work, but "put" and "get" operations will fail.
   -- *
   -- *  @{
   --

   --* \defgroup obsGroupMgt Object Stores management
   -- *
   -- * These functions allow to create, get or delete an Object Store.
   -- *
   -- *  @{
   --

   --* \brief Initializes an Object Store configuration structure.
   -- *
   -- * Use this before setting specific #objStoreConfig options and passing it to #js_CreateObjectStore.
   -- *
   -- * @see js_CreateObjectStore
   -- *
   -- * @param cfg the pointer to the stack variable #objStoreConfig to initialize.
   --

   function objStoreConfig_Init
     (cfg : access objStoreConfig)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:9291
   with
     Import        => True,
     Convention    => C,
     External_Name => "objStoreConfig_Init";

   --* \brief Creates an object store with a given configuration.
   -- *
   -- * Creates an object store with a given configuration.
   -- *
   -- * Bucket names are restricted to this set of characters: `A-Z`, `a-z`, `0-9`, `_` and `-`.
   -- *
   -- * \note The returned #objStore object needs to be destroyed using #objStore_Destroy when
   -- * no longer needed to free allocated memory. This is different from deleting an object store
   -- * from the server using the #js_DeleteObjectStore API.
   -- *
   -- * @param new_obs the location where to store the pointer to the #objStore object.
   -- * @param js the pointer to the #jsCtx object.
   -- * @param cfg the pointer to the #objStoreConfig configuration information used to create the #objStore object.
   --

   function js_CreateObjectStore
     (new_obs : System.Address; js : access jsCtx; cfg : access objStoreConfig)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:9308
   with
     Import        => True,
     Convention    => C,
     External_Name => "js_CreateObjectStore";

   --* \brief Updates an object store with a given configuration.
   -- *
   -- * Updates an object store with a given configuration.
   -- *
   -- * Bucket names are restricted to this set of characters: `A-Z`, `a-z`, `0-9`, `_` and `-`.
   -- *
   -- * \note If the object store with given name does not exist, this will return #NATS_NOT_FOUND.
   -- *
   -- * \note The returned #objStore object needs to be destroyed using #objStore_Destroy when
   -- * no longer needed to free allocated memory. This is different from deleting an object store
   -- * from the server using the #js_DeleteObjectStore API.
   -- *
   -- * @param new_obs the location where to store the pointer to the #objStore object.
   -- * @param js the pointer to the #jsCtx object.
   -- * @param cfg the pointer to the #objStoreConfig configuration information used to create the #objStore object.
   --

   function js_UpdateObjectStore
     (new_obs : System.Address; js : access jsCtx; cfg : access objStoreConfig)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:9327
   with
     Import        => True,
     Convention    => C,
     External_Name => "js_UpdateObjectStore";

   --* \brief Looks-up and binds to an existing object store.
   -- *
   -- * This call is when the user wants to use an existing object store.
   -- * If the store does not already exists, an error is returned.
   -- *
   -- * Bucket names are restricted to this set of characters: `A-Z`, `a-z`, `0-9`, `_` and `-`.
   -- *
   -- * \note The returned #objStore object needs to be destroyed using #objStore_Destroy when
   -- * no longer needed to free allocated memory. This is different from deleting an object store
   -- * from the server using the #js_DeleteObjectStore API.
   -- *
   -- * @param new_obs the location where to store the pointer to the #objStore object.
   -- * @param js the pointer to the #jsCtx object.
   -- * @param bucket the name of the bucket of the existing object store.
   --

   function js_ObjectStore
     (new_obs : System.Address;
      js      : access jsCtx;
      bucket  : Interfaces.C.Strings.chars_ptr)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:9345
   with Import => True, Convention => C, External_Name => "js_ObjectStore";

   --* \brief Retrieves a list of bucket names.
   -- *
   -- * Retrieves the list of all object store names.
   -- *
   -- * \note The returned #objStoreNamesList object needs to be destroyed using #objStoreNamesList_Destroy
   -- * when no longer needed to free allocated memory.
   -- *
   -- * @see objStoreNamesList_Destroy
   -- *
   -- * @param new_list the location where to store the pointer to the #objStoreNamesList object.
   -- * @param js the pointer to the #jsCtx object.
   --

   function js_ObjectStoreNames
     (new_list : System.Address; js : access jsCtx)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:9360
   with
     Import        => True,
     Convention    => C,
     External_Name => "js_ObjectStoreNames";

   --* \brief Destroys the object store names list object.
   -- *
   -- * Releases memory allocated for this list of object store names.
   -- *
   -- * \warning All strings contained in the list will become invalid after this call.
   -- *
   -- * @param list the pointer to the #objStoreNamesList object.
   --

   procedure objStoreNamesList_Destroy
     (list : access objStoreNamesList)  -- nats/nats.h:9371
   with
     Import        => True,
     Convention    => C,
     External_Name => "objStoreNamesList_Destroy";

   --* \brief Retrieves a list of bucket statuses.
   -- *
   -- * Retrieves the list of all object store statuses.
   -- *
   -- * \note The returned #objStoreStatusesList object needs to be destroyed using #objStoreStatusesList_Destroy
   -- * when no longer needed to free allocated memory.
   -- *
   -- * @see objStoreStatusesList_Destroy
   -- *
   -- * @param new_list the location where to store the pointer to the #objStoreStatusesList object.
   -- * @param js the pointer to the #jsCtx object.
   --

   function js_ObjectStoreStatuses
     (new_list : System.Address; js : access jsCtx)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:9386
   with
     Import        => True,
     Convention    => C,
     External_Name => "js_ObjectStoreStatuses";

   --* \brief Destroys the object store statuses list object.
   -- *
   -- * Releases memory allocated for this list of object store statuses.
   -- *
   -- * \warning All #objStoreStatus objects contained in the list will become invalid after this call.
   -- *
   -- * @param list the pointer to the #objStoreStatusesList object.
   --

   procedure objStoreStatusesList_Destroy
     (list : access objStoreStatusesList)  -- nats/nats.h:9397
   with
     Import        => True,
     Convention    => C,
     External_Name => "objStoreStatusesList_Destroy";

   --* \brief Deletes an object store.
   -- *
   -- * This will delete the object store with the `bucket` name.
   -- *
   -- * Bucket names are restricted to this set of characters: `A-Z`, `a-z`, `0-9`, `_` and `-`.
   -- *
   -- * @param js the pointer to the #jsCtx object.
   -- * @param bucket the name of the bucket of the existing object store.
   --

   function js_DeleteObjectStore
     (js : access jsCtx; bucket : Interfaces.C.Strings.chars_ptr)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:9409
   with
     Import        => True,
     Convention    => C,
     External_Name => "js_DeleteObjectStore";

   --* @}
   -- end of obsGroupMgt
   --* \defgroup obsMgt Object Store management
   -- *
   -- * These functions allow to get information, status, etc... on a given object store.
   -- *
   -- *  @{
   --

   --* \brief Initializes an Object Store options structure.
   -- *
   -- * Use this before setting specific #objStoreOptions options and passing it to the APIs
   -- * that accept such object.
   -- *
   -- * @param opts the pointer to the stack variable #objStoreOptions to initialize.
   --

   function objStoreOptions_Init
     (opts : access objStoreOptions)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:9428
   with
     Import        => True,
     Convention    => C,
     External_Name => "objStoreOptions_Init";

   --* \brief Retrieves the current information for the object.
   -- *
   -- * Retrieves the current information for the object, containing
   -- * the object's metadata and instance information.
   -- *
   -- * If the object does not exist, #NATS_NOT_FOUND will be returned.
   -- *
   -- * The #objStoreOptions.ShowDeleted option can be supplied to return
   -- * an object even if it was marked as deleted.
   -- *
   -- * \note The returned #objStoreInfo object needs be destroyed using #objStoreInfo_Destroy
   -- * when no longer needed to free allocated memory.
   -- *
   -- * If `opts` is not `NULL`, the #objStoreOptions.ShowDeleted can be used to get information about
   -- * an object within the store, even if it has been deleted.
   -- *
   -- * @see objStoreInfo_Destroy
   -- *
   -- * @param new_info the location where to store the pointer to the #objStoreInfo object.
   -- * @param obs the pointer to the #objStore object.
   -- * @param name the name of the object to retrieve the info for.
   -- * @param opts the pointer to the #objStoreOptions object, possibly `NULL`.
   --

   function objStore_GetInfo
     (new_info : System.Address;
      obs      : access objStore;
      name     : Interfaces.C.Strings.chars_ptr;
      opts     : access objStoreOptions)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:9454
   with Import => True, Convention => C, External_Name => "objStore_GetInfo";

   --* \brief Destroys the ObjectStore information object.
   -- *
   -- * Releases memory allocated for this #objStoreInfo object.
   -- *
   -- * @param info the pointer to the #objStoreInfo object to destroy.
   --

   procedure objStoreInfo_Destroy
     (info : access objStoreInfo)  -- nats/nats.h:9463
   with
     Import        => True,
     Convention    => C,
     External_Name => "objStoreInfo_Destroy";

   --* \brief Updates the metadata for the object.
   -- *
   -- * This will update the metadata for the object.
   -- *
   -- * The status #NATS_ILLEGAL_STATE may be returned if:
   -- * - the object does not exist.
   -- * - the new name is different from the old one, and an object with the new
   -- *   name already exists.
   -- *
   -- * The error string will add more context.
   -- *
   -- * @param obs the pointer to the #objStore object.
   -- * @param name the name of the object.
   -- * @param meta the pointer to the #objStoreMeta information used for the update.
   --

   function objStore_UpdateMeta
     (obs  : access objStore;
      name : Interfaces.C.Strings.chars_ptr;
      meta : access objStoreMeta)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:9481
   with
     Import        => True,
     Convention    => C,
     External_Name => "objStore_UpdateMeta";

   --* \brief Deletes the named object from the object store.
   -- *
   -- * This will delete the named object from the object store. If the object
   -- * does not exist, the error #NATS_NOT_FOUND will be returned. If the object is
   -- * already deleted, no error will be returned.
   -- *
   -- * All chunks for the object will be purged, and the object will be marked as
   -- * deleted.
   -- *
   -- * @param obs the pointer to the #objStore object.
   -- * @param name the name of the object to delete.
   --

   function objStore_Delete
     (obs : access objStore; name : Interfaces.C.Strings.chars_ptr)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:9496
   with Import => True, Convention => C, External_Name => "objStore_Delete";

   --* \brief Adds a link to another object.
   -- *
   -- * A link is a reference to another object. The provided name is the name of the link object.
   -- * The provided #objStoreInfo is the info of the object being linked to.
   -- *
   -- * The error #NATS_ILLEGAL_STATE is returned if an object with given name already exists,
   -- * or if the provided object is a link.
   -- *
   -- * \note The returned #objStoreInfo object needs be destroyed using #objStoreInfo_Destroy
   -- * when no longer needed to free allocated memory.
   -- *
   -- * @see objStoreInfo_Destroy
   -- *
   -- * @param new_info the location where to store the pointer to the #objStoreInfo object, or `NULL` if not needed.
   -- * @param obs the pointer to the #objStore object.
   -- * @param name the name of the link.
   -- * @param obj the pointer to the #objStoreInfo object representing the object being linked to.
   --

   function objStore_AddLink
     (new_info : System.Address;
      obs      : access objStore;
      name     : Interfaces.C.Strings.chars_ptr;
      obj      : access objStoreInfo)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:9517
   with Import => True, Convention => C, External_Name => "objStore_AddLink";

   --* \brief Adds a link to another object store.
   -- *
   -- * A link is a reference to another object store. The provided name is the name of
   -- * the link object.
   -- *
   -- * The provided #objStore is the object store being linked to.
   -- *
   -- * The error #NATS_ILLEGAL_STATE is returned if an object with given name already exists.
   -- *
   -- * \note The returned #objStoreInfo object needs be destroyed using #objStoreInfo_Destroy
   -- * when no longer needed to free allocated memory.
   -- *
   -- * @see objStoreInfo_Destroy
   -- *
   -- * @param new_info the location where to store the pointer to the #objStoreInfo object, or `NULL` if not needed.
   -- * @param obs the pointer to the #objStore object.
   -- * @param name the name of the link.
   -- * @param bucket the pointer to the #objStore object representing the object store being linked to.
   --

   function objStore_AddBucketLink
     (new_info : System.Address;
      obs      : access objStore;
      name     : Interfaces.C.Strings.chars_ptr;
      bucket   : access objStore)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:9539
   with
     Import        => True,
     Convention    => C,
     External_Name => "objStore_AddBucketLink";

   --* \brief Seals the object store.
   -- *
   -- * This function will seal the object store, no further modifications will be allowed.
   -- *
   -- * @param obs the pointer to the #objStore object.
   --

   function objStore_Seal
     (obs : access objStore)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:9548
   with Import => True, Convention => C, External_Name => "objStore_Seal";

   --* \brief Initializes the object store watcher options object
   -- *
   -- * Use this before setting specific object store watcher options and passing it
   -- * to #objStore_Watch.
   -- *
   -- * @see objStore_Watch
   -- *
   -- * @param opts the pointer to the #objStoreWatchOptions object.
   --

   function objStoreWatchOptions_Init
     (opts : access objStoreWatchOptions)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:9560
   with
     Import        => True,
     Convention    => C,
     External_Name => "objStoreWatchOptions_Init";

   --* \brief Watches for updates to objects in the store.
   -- *
   -- * This will create a watcher for any updates to objects in the store. By default, the watcher will
   -- * send the latest information for each object and all future updates. The call
   -- * to #objStoreWatcher_Next will return a `NULL` #objStoreInfo with status #NATS_OK
   -- * when it has received all initial values.
   -- *
   -- * The watcher can be configured by initializing a #objStoreWatchOptions structure
   -- * with #objStoreWatchOptions_Init and setting the following properties:
   -- * - IgnoreDeletes will have the watcher not pass any objects with delete markers.
   -- * - UpdatesOnly will have the watcher only pass updates on objects (without latest info when started).
   -- *
   -- * \note The returned #objStoreWatcher object needs be destroyed using #objStoreWatcher_Destroy
   -- * when no longer needed to free allocated memory.
   -- *
   -- * @see objStoreWatchOptions_Init
   -- * @see objStoreWatcher_Next
   -- * @see objStoreWatcher_Stop
   -- * @see objStoreWatcher_Destroy
   -- *
   -- * @param new_watcher the location where to store the pointer to the #objStoreWatcher object.
   -- * @param obs the pointer to the #objStore object.
   -- * @param opts the pointer to the #objStoreWatchOptions object, possibly `NULL`.
   --

   function objStore_Watch
     (new_watcher : System.Address;
      obs         : access objStore;
      opts        : access objStoreWatchOptions)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:9587
   with Import => True, Convention => C, External_Name => "objStore_Watch";

   --* \brief Returns the next object store information for this object store watcher.
   -- *
   -- * Returns the next object store information for this watcher. The `new_info` may be `NULL`
   -- * (with #NATS_OK status) to indicate that the initial state has been retrieved.
   -- *
   -- * If a thread is waiting on this call, it can be canceled with a call to
   -- * #objStoreWatcher_Stop.
   -- *
   -- * \note The returned #objStoreInfo object needs be destroyed using #objStoreInfo_Destroy
   -- * when no longer needed to free allocated memory.
   -- *
   -- * @see objStoreInfo_Destroy
   -- * @see objStoreWatcher_Stop
   -- * @see objStoreWatcher_Destroy
   -- *
   -- * @param new_info the location where to store the pointer to the #objStoreInfo object.
   -- * @param watcher the pointer to the #objStoreWatcher object.
   -- * @param timeout how long to wait (in milliseconds) for the next entry.
   --

   function objStoreWatcher_Next
     (new_info : System.Address;
      watcher  : access objStoreWatcher;
      timeout  : Interfaces.Integer_64)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:9609
   with
     Import        => True,
     Convention    => C,
     External_Name => "objStoreWatcher_Next";

   --* \brief Stops the object store watcher.
   -- *
   -- * Stops the watcher.
   -- *
   -- * \note Stopping a stopped watcher returns #NATS_OK.
   -- *
   -- * \warning After this call, new and existing calls to #objStoreWatcher_Next (that are waiting
   -- * for an update) will return with #NATS_ILLEGAL_STATE.
   -- *
   -- * @param watcher the pointer to the #objStoreWatcher object.
   --

   function objStoreWatcher_Stop
     (watcher : access objStoreWatcher)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:9623
   with
     Import        => True,
     Convention    => C,
     External_Name => "objStoreWatcher_Stop";

   --* \brief Destroys the object store's watcher object.
   -- *
   -- * Releases memory allocated for this #objStoreWatcher object.
   -- *
   -- * @param watcher the pointer to the #objStoreWatcher object.
   --

   procedure objStoreWatcher_Destroy
     (watcher : access objStoreWatcher)  -- nats/nats.h:9632
   with
     Import        => True,
     Convention    => C,
     External_Name => "objStoreWatcher_Destroy";

   --* \brief Lists information about objects in the object store.
   -- *
   -- * This function will return a #objStoreInfoList object that contains the
   -- * #objStoreInfo for objects in the store.
   -- *
   -- * If the object store is empty, this function will return #NATS_NOT_FOUND.
   -- *
   -- * To get information about deleted objects, initialize the options with #objStoreOptions_Init,
   -- * then set #objStoreOptions.ShowDeleted to true and pass the options to this call.
   -- *
   -- * \note The returned #objStoreInfoList object needs be destroyed using #objStoreInfoList_Destroy
   -- * when no longer needed to free allocated memory.
   -- *
   -- * @see objStoreInfoList_Destroy
   -- *
   -- * @param new_list the location where to store the pointer to the #objStoreInfoList object.
   -- * @param obs the pointer to the #objStore object.
   -- * @param opts the pointer to the #objStoreOptions object, possibly `NULL`.
   --

   function objStore_List
     (new_list : System.Address;
      obs      : access objStore;
      opts     : access objStoreOptions)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:9654
   with Import => True, Convention => C, External_Name => "objStore_List";

   --* \brief Destroys the list of object information.
   -- *
   -- * Releases memory allocated for this list of object store information.
   -- *
   -- * \warning All #objStoreInfo objects contained in the list will become invalid after this call.
   -- *
   -- * @param list the pointer to the #objStoreStatusesList object.
   --

   procedure objStoreInfoList_Destroy
     (list : access objStoreInfoList)  -- nats/nats.h:9665
   with
     Import        => True,
     Convention    => C,
     External_Name => "objStoreInfoList_Destroy";

   --* \brief Retrieve the status and configuration of the bucket.
   -- *
   -- * This function retrieves the status and configuration of the bucket.
   -- *
   -- * \note The returned #objStoreStatus object needs be destroyed using #objStoreStatus_Destroy
   -- * when no longer needed to free allocated memory.
   -- *
   -- * @see objStoreStatus_Destroy
   -- *
   -- * @param new_status the location where to store the pointer to the #objStoreStatus object.
   -- * @param obs the pointer to the #objStore object.
   --

   function objStore_Status
     (new_status : System.Address; obs : access objStore)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:9680
   with Import => True, Convention => C, External_Name => "objStore_Status";

   --* \brief Destroys the object store status object.
   -- *
   -- * Releases memory allocated for this object store status object.
   -- *
   -- * @param status the pointer to the #objStoreStatus object.
   --

   procedure objStoreStatus_Destroy
     (status : access objStoreStatus)  -- nats/nats.h:9689
   with
     Import        => True,
     Convention    => C,
     External_Name => "objStoreStatus_Destroy";

   --* \brief Destroys an object store object.
   -- *
   -- * This will simply free memory resources in the library for this object store object,
   -- * but does not delete the object store in the server.
   -- *
   -- * @param obs the pointer to the #objStore object.
   --

   procedure objStore_Destroy (obs : access objStore)  -- nats/nats.h:9699
   with Import => True, Convention => C, External_Name => "objStore_Destroy";

   --* @}
   -- end of obsMgt
   --* \brief Initializes an object store meta structure.
   -- *
   -- * Typically, the user will declare an #objStoreMeta variable on the stack and call
   -- * this function to initializes the structure, set some fields and pass it to an API.
   -- *
   -- * \code{.unparsed}
   -- * objStoreMeta meta;
   -- *
   -- * objStoreMeta_Init(&meta);
   -- * meta.Name = "test";
   -- * s = objStore_Put(&put, obs, &meta);
   -- * ...
   -- * \endcode
   -- *
   -- * @see #objStore_Put
   -- *
   -- * @param meta the pointer to the #objStoreMeta structure to initialize.
   --

   function objStoreMeta_Init
     (meta : access objStoreMeta)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:9722
   with Import => True, Convention => C, External_Name => "objStoreMeta_Init";

   --* \brief Initiates a session to put bytes into an object.
   -- *
   -- * If the object already exists, it will be overwritten. The object name is
   -- * required and taken from the #objStoreMeta.Name field.
   -- *
   -- * On success, an #objStorePut object will be returned. This should then be passed
   -- * to the functions to add and complete the put operation.
   -- *
   -- * \note The returned #objStorePut object needs be destroyed using #objStorePut_Destroy
   -- * when no longer needed to free allocated memory.
   -- *
   -- * \code{.unparsed}
   -- * objStoreMeta meta;
   -- * objStorePut  *put  = NULL;
   -- * objStoreInfo *info = NULL;
   -- *
   -- * objStoreMeta_Init(&meta);
   -- * meta.Name = "test";
   -- * s = objStore_Put(&put, obs, &meta);
   -- * if (s == NATS_OK)
   -- * {
   -- *      natsStatus addSts = NATS_OK;
   -- *
   -- *      while ((addSts == NATS_OK) && hasMoreDataToAdd)
   -- *      {
   -- *              // Get some data from somewhere...
   -- *              addSts = objStorePut_Add(put, data, dataLen);
   -- *              // If data needs to be freed, it is safe to do it after the "Add" call.
   -- *              ...
   -- *      }
   -- *      // We are done adding data, call "Complete". We should invoke this even
   -- *      // if there were issues adding data. The call will then purge partial chunks.
   -- *      // The last param is the timeout for operation to complete, here using 3 seconds.
   -- *      s = objStorePut_Complete(&info, put, 3000);
   -- * }
   -- * // At this point, the "put" operation is complete. On success, we would have an `info`
   -- * // variable that can be inspected. If not needed, `NULL` should have been passed to
   -- * // the `objStorePut_Complete` call.
   -- * if (s == NATS_OK)
   -- * {
   -- *      // Inspect the info if needed.
   -- * }
   -- * // Now we need to destroy both object. No need to check for `NULL` (as long as you
   -- * properly initialized them to `NULL`) since the calls internally check for that.
   -- * objStoreInfo_Destroy(info);
   -- * objStorePut_Destroy(put);
   -- * ...
   -- * \endcode
   -- *
   -- * @see objStoreMeta_Init
   -- * @see objStorePut_Add
   -- * @see objStorePut_Complete
   -- * @see objStorePut_Destroy
   -- *
   -- * @param new_put the location where to store the pointer to the #objStorePut object.
   -- * @param obs the pointer to the #objStore object.
   -- * @param meta the pointer to the #objStoreMeta object.
   --

   function objStore_Put
     (new_put : System.Address;
      obs     : access objStore;
      meta    : access objStoreMeta)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:9783
   with Import => True, Convention => C, External_Name => "objStore_Put";

   --* \brief Add data to the object.
   -- *
   -- * After successfully calling #objStore_Put, the returned #objStorePut object
   -- * is used by this function to add bytes to the object. When there is no more data
   -- * to add, call #objStorePut_Complete to complete the operation.
   -- *
   -- * If an error occurs, invoking this function again will immediately error out.
   -- * The only outcome is to call #objStorePut_Complete to undo the partial additions
   -- * and free the object.
   -- *
   -- * See #objStore_Put for an example on how to use the set of APIs.
   -- *
   -- * @see objStore_Put
   -- * @see objStorePut_Complete
   -- *
   -- * @param put the pointer to the #objStorePut object.
   -- * @param data the pointer to the byte array to add to the object.
   -- * @param dataLen the number of bytes of the byte array to add.
   --

   function objStorePut_Add
     (put : access objStorePut; data : System.Address; dataLen : int)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:9805
   with Import => True, Convention => C, External_Name => "objStorePut_Add";

   --* \brief Complete a put operation.
   -- *
   -- * After adding data, this call will complete the operation and on success return
   -- * the #objStoreInfo (if desired).
   -- *
   -- * If there were errors adding the data, this function will purge the partial
   -- * data added.
   -- *
   -- * \note The returned #objStoreInfo object needs be destroyed using #objStoreInfo_Destroy
   -- * when no longer needed to free allocated memory.
   -- *
   -- * @param new_info the location where to store the pointer to the #objStoreInfo object, or `NULL` if not needed.
   -- * @param put the pointer to the #objStorePut object.
   -- * @param timeout the amount of time (in milliseconds) to wait for the operation to complete.
   --

   function objStorePut_Complete
     (new_info : System.Address;
      put      : access objStorePut;
      timeout  : Interfaces.Integer_64)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:9823
   with
     Import        => True,
     Convention    => C,
     External_Name => "objStorePut_Complete";

   --* \brief Destroys the object store's put object
   -- *
   -- * Releases memory allocated for this #objStorePut object.
   -- *
   -- * \note If there were errors and the put operation did not complete, this function will
   -- * attempt to purge the data that was partially added.
   -- *
   -- * @param put the pointer to the #objStorePut object.
   --

   procedure objStorePut_Destroy
     (put : access objStorePut)  -- nats/nats.h:9835
   with
     Import        => True,
     Convention    => C,
     External_Name => "objStorePut_Destroy";

   --* \brief Put a string into this object.
   -- *
   -- * This is a convenience function to put a string into this object
   -- * store under the given name.
   -- *
   -- * An #objStoreInfo will be returned, containing the object's metadata, digest
   -- * and instance information.
   -- *
   -- * \note The returned #objStoreInfo object needs be destroyed using #objStoreInfo_Destroy
   -- * when no longer needed to free allocated memory.
   -- *
   -- * @see objStoreInfo_Destroy
   -- *
   -- * @param new_info the location where to store the pointer to the #objStoreInfo object, or `NULL` if not needed.
   -- * @param obs the pointer to the #objStore object.
   -- * @param name the name of the object to put the string into.
   -- * @param data the string to put into the object.
   --

   function objStore_PutString
     (new_info : System.Address;
      obs      : access objStore;
      name     : Interfaces.C.Strings.chars_ptr;
      data     : Interfaces.C.Strings.chars_ptr)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:9856
   with Import => True, Convention => C, External_Name => "objStore_PutString";

   --* \brief Put bytes into this object.
   -- *
   -- * This is a convenience function to put bytes into this object
   -- * store under the given name.
   -- *
   -- * An #objStoreInfo will be returned, containing the object's metadata, digest
   -- * and instance information.
   -- *
   -- * \note The returned #objStoreInfo object needs be destroyed using #objStoreInfo_Destroy
   -- * when no longer needed to free allocated memory.
   -- *
   -- * @see objStoreInfo_Destroy
   -- *
   -- * @param new_info the location where to store the pointer to the #objStoreInfo object, or `NULL` if not needed.
   -- * @param obs the pointer to the #objStore object.
   -- * @param name the name of the object to put the string into.
   -- * @param data the bytes to put into the object.
   -- * @param dataLen the number of bytes to put into the object.
   --

   function objStore_PutBytes
     (new_info : System.Address;
      obs      : access objStore;
      name     : Interfaces.C.Strings.chars_ptr;
      data     : System.Address;
      dataLen  : int)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:9878
   with Import => True, Convention => C, External_Name => "objStore_PutBytes";

   --* \brief Put the content of a file into this object.
   -- *
   -- * This is a convenience function to put a file content into this object store.
   -- * The name of the object will be the path of the file.
   -- *
   -- * \note The returned #objStoreInfo object needs be destroyed using #objStoreInfo_Destroy
   -- * when no longer needed to free allocated memory.
   -- *
   -- * @see objStoreInfo_Destroy
   -- *
   -- * @param new_info the location where to store the pointer to the #objStoreInfo object, or `NULL` if not needed.
   -- * @param obs the pointer to the #objStore object.
   -- * @param fileName the name of the file whose content will be put into the object.
   --

   function objStore_PutFile
     (new_info : System.Address;
      obs      : access objStore;
      fileName : Interfaces.C.Strings.chars_ptr)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:9895
   with Import => True, Convention => C, External_Name => "objStore_PutFile";

   --* \brief Pull the named object from the object store.
   -- *
   -- * If the object does not exist, #NATS_NOT_FOUND will be returned.
   -- *
   -- * The returned #objStoreGet object will contain the object's metadata and the user
   -- * can call #objStoreGet_Read to get some bytes as they become available, or
   -- * #objStoreGet_ReadAll to get the whole object in one call.
   -- *
   -- * The option #objStoreOptions.ShowDeleted can be provided to return an object
   -- * even if it was marked as deleted.
   -- *
   -- * \note The returned #objStoreGet object needs be destroyed using #objStoreGet_Destroy
   -- * when no longer needed to free allocated memory.
   -- *
   -- * Here is an example to read data by chunks:
   -- *
   -- * \code{.unparsed}
   -- * objStoreGet *get = NULL;
   -- *
   -- * s = objStore_Get(&get, obs, "myobject", NULL);
   -- * if (s == NATS_OK)
   -- * {
   -- *      objStoreInfo    *info   = NULL;
   -- *      bool            done    = false;
   -- *
   -- *      // We can inspect the info if we chose to do so.
   -- *      s = objStoreGet_Info(&info);
   -- *      if (s == NATS_OK)
   -- *      {
   -- *              // Inspect the info...
   -- *      }
   -- *      // DO NOT destroy the info, it belongs to the `objStoreGet` object.
   -- *
   -- *      // Get data in chunks.
   -- *      while ((s == NATS_OK) && !done)
   -- *      {
   -- *              void *data = NULL;
   -- *              int  len   = 0;
   -- *
   -- *              // Read some data. The last param is a timeout (in milliseconds) to wait
   -- *              // for some data to become available.
   -- *              s = objStoreGet_Read(&done, &data, &len, get, 4000);
   -- *              if (s == NATS_OK)
   -- *              {
   -- *                      // Do something with the data
   -- *                      ...
   -- *                      // It is the user responsibility to free the memory.
   -- *                      free(data);
   -- *              }
   -- *      }
   -- *      // At this point, all data for the object has been retrieved.
   -- * }
   -- * // Now we need to destroy the object. No need to check for `NULL` (as long as you
   -- * properly initialized it to `NULL`) since the call internally check for that.
   -- * objStoreGet_Destroy(get);
   -- * ...
   -- * \endcode
   -- *
   -- * Here is an example to read data all at once. Unless the user needs to inspect
   -- * the object store information's object prior to read the data, the convenience
   -- * function #objStore_GetBytes will be equivalent much simpler to use.
   -- *
   -- * \code{.unparsed}
   -- * objStoreGet *get = NULL;
   -- *
   -- * s = objStore_Get(&get, obs, "myobject", NULL);
   -- * if (s == NATS_OK)
   -- * {
   -- *      objStoreInfo *info = NULL;
   -- *
   -- *      // We can inspect the info if we chose to do so.
   -- *      s = objStoreGet_Info(&info);
   -- *      if (s == NATS_OK)
   -- *      {
   -- *              // Inspect the info...
   -- *      }
   -- *      // DO NOT destroy the info, it belongs to the `objStoreGet` object.
   -- *
   -- *      if (s == NATS_OK)
   -- *      {
   -- *              void    *data   = NULL;
   -- *              int     len     = 0;
   -- *
   -- *              // The last param is a timeout (in milliseconds) to wait
   -- *              // for some data to become available. Here we are using 10 seconds.
   -- *              s = objStoreGet_ReadAll(&data, &len, get, 10000);
   -- *              if (s == NATS_OK)
   -- *              {
   -- *                      // Do something with the data
   -- *                      ...
   -- *                      // It is the user responsibility to free the memory.
   -- *                      free(data);
   -- *              }
   -- *      }
   -- * }
   -- * // Now we need to destroy the object. No need to check for `NULL` (as long as you
   -- * properly initialized it to `NULL`) since the call internally check for that.
   -- * objStoreGet_Destroy(get);
   -- * ...
   -- * \endcode
   -- *
   -- * @see objStoreGet_Read
   -- * @see objStoreGet_ReadAll
   -- * @see objStoreGet_Destroy
   -- *
   -- * @param new_get the location where to store the pointer to the #objStoreGet object.
   -- * @param obs the pointer to the #objStore object.
   -- * @param name the name of the object to pull data from.
   -- * @param opts the pointer to the #objStoreOptions object, possibly `NULL`.
   --

   function objStore_Get
     (new_get : System.Address;
      obs     : access objStore;
      name    : Interfaces.C.Strings.chars_ptr;
      opts    : access objStoreOptions)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:10008
   with Import => True, Convention => C, External_Name => "objStore_Get";

   --* \brief Returns a handle to the information object own by the #objStoreGet object.
   -- *
   -- * Allows the user to get information about the pulled object.
   -- *
   -- * \warning The #objStoreInfo is owned by the #objStoreGet object and MUST NOT be destroyed
   -- * or altered by the user. In other words, do not call #objStoreInfo_Destroy on the #objStoreInfo
   -- * pointer returned by this function. Instead, call #objStoreGet_Destroy to free allocated memory.
   -- *
   -- * @param new_info the location where to store the pointer to the #objStoreInfo object.
   -- * @param get the pointer to the #objStoreGet object owning this information object.
   --

   function objStoreGet_Info
     (new_info : System.Address; get : access objStoreGet)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:10022
   with Import => True, Convention => C, External_Name => "objStoreGet_Info";

   --* \brief Returns some bytes of the pulled object.
   -- *
   -- * This call returns up to a chunk of bytes of the object. The `dataLen` will be set with
   -- * the number of bytes that were returned.
   -- *
   -- * The `done` boolean will be set to `true` if the call detects that this was the last
   -- * bit of data that constituted this object. Calling this function again would result
   -- * in the #NATS_ILLEGAL_STATE error returned.
   -- *
   -- * \warning The returned `data` must be freed by the user.
   -- *
   -- * See #objStore_Get for example on how to use the set of APIs.
   -- *
   -- * @see objStore_Get
   -- *
   -- * @param done the location where to store the boolean indicating if this is the last read.
   -- * @param new_data the location where to store the pointer to a chunk of the object's data.
   -- * @param dataLen the location where to store the number of bytes returned.
   -- * @param get the pointer to the #objStoreGet object.
   -- * @param timeout the amount of time (in milliseconds) allowed to perform the operation.
   --

   function objStoreGet_Read
     (done     : access Extensions.bool;
      new_data : System.Address;
      dataLen  : access int;
      get      : access objStoreGet;
      timeout  : Interfaces.Integer_64)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:10046
   with Import => True, Convention => C, External_Name => "objStoreGet_Read";

   --* \brief Returns the remaining bytes of the pulled object.
   -- *
   -- * This call returns all data representing the object, or the remaining of the data if some
   -- * were already collected using #objStoreGet_Read.
   -- *
   -- * This function should be called only once (except in the case of a #NATS_TIMEOUT), if not
   -- * the error #NATS_ILLEGAL_STATE error will be returned.
   -- *
   -- * \warning The returned `data` must be freed by the user.
   -- *
   -- * See #objStore_Get for example on how to use the set of APIs.
   -- *
   -- * @see objStore_Get
   -- *
   -- * @param new_data the location where to store the pointer to a chunk of the object's data.
   -- * @param dataLen the location where to store the number of bytes returned.
   -- * @param get the pointer to the #objStoreGet object.
   -- * @param timeout the amount of time (in milliseconds) allowed to perform the operation.
   --

   function objStoreGet_ReadAll
     (new_data : System.Address;
      dataLen  : access int;
      get      : access objStoreGet;
      timeout  : Interfaces.Integer_64)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:10068
   with
     Import        => True,
     Convention    => C,
     External_Name => "objStoreGet_ReadAll";

   --* \brief Destroys the object store's get object.
   -- *
   -- * Releases memory allocated for this #objStoreGet object.
   -- *
   -- * @param get the pointer to the #objStoreGet object.
   --

   procedure objStoreGet_Destroy
     (get : access objStoreGet)  -- nats/nats.h:10077
   with
     Import        => True,
     Convention    => C,
     External_Name => "objStoreGet_Destroy";

   --* \brief Pull the named object from the object store and return it as a string.
   -- *
   -- * This is a convenience function to pull an object from this object store and return
   -- * it as a string.
   -- *
   -- * If the object does not exist, #NATS_NOT_FOUND will be returned.
   -- *
   -- * The option #objStoreOptions.ShowDeleted can be provided to return an object
   -- * even if it was marked as deleted.
   -- *
   -- * Here is an example:
   -- *
   -- * * \code{.unparsed}
   -- * objStoreOptions o;
   -- *
   -- * objStoreOptions_Init(&o);
   -- * s = objStore_GetString(&str, obs, "myobject", &o);
   -- * if (s == NATS_OK)
   -- * {
   -- *      // Do something with the string
   -- *      ...
   -- *      // It is the user responsibility to free the memory.
   -- *      free(str);
   -- * }
   -- * ...
   -- * \endcode
   -- *
   -- * \note The string is NULL terminated, therefore the allocated memory is one byte more
   -- * than the size reported in the object's #objStoreInfo.Size field.
   -- *
   -- * \warning The returned string must be freed when no longer needed to reclaim memory.
   -- *
   -- * @param new_str the location where to store the pointer to the retrieved string.
   -- * @param obs the pointer to the #objStore object.
   -- * @param name the name of the object to pull the string from.
   -- * @param opts the pointer to the #objStoreOptions object, possibly `NULL`.
   --

   function objStore_GetString
     (new_str : System.Address;
      obs     : access objStore;
      name    : Interfaces.C.Strings.chars_ptr;
      opts    : access objStoreOptions)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:10117
   with Import => True, Convention => C, External_Name => "objStore_GetString";

   --* \brief Pull the named object from the object store and return it as a byte array.
   -- *
   -- * This is a convenience function to pull an object from this object store and return
   -- * it as a byte array.
   -- *
   -- * If the object does not exist, #NATS_NOT_FOUND will be returned.
   -- *
   -- * The option #objStoreOptions.ShowDeleted can be provided to return an object
   -- * even if it was marked as deleted. See #objStore_GetString for an example on how to do so.
   -- *
   -- * \warning The returned byte array must be freed when no longer needed to reclaim memory.
   -- *
   -- * @param new_data the location where to store the pointer to the retrieved byte array.
   -- * @param dataLen the location where to store the number of bytes of the byte array.
   -- * @param obs the pointer to the #objStore object.
   -- * @param name the name of the object to pull the string from.
   -- * @param opts the pointer to the #objStoreOptions object, possibly `NULL`.
   --

   function objStore_GetBytes
     (new_data : System.Address;
      dataLen  : access int;
      obs      : access objStore;
      name     : Interfaces.C.Strings.chars_ptr;
      opts     : access objStoreOptions)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:10138
   with Import => True, Convention => C, External_Name => "objStore_GetBytes";

   --* \brief Pull the named object from the object store and place it into a file.
   -- *
   -- * This is a convenience function to pull an object from this object store and place
   -- * it in a file. If the file already exists, it will be overwritten, otherwise it will
   -- * be created.
   -- *
   -- * If the object does not exist, #NATS_NOT_FOUND will be returned.
   -- *
   -- * The option #objStoreOptions.ShowDeleted can be provided to return an object
   -- * even if it was marked as deleted. See #objStore_GetString for an example on how to do so.
   -- *
   -- * @param obs the pointer to the #objStore object.
   -- * @param name the name of the object to pull the string from.
   -- * @param fileName the name of the file to write the content into.
   -- * @param opts the pointer to the #objStoreOptions object, possibly `NULL`.
   --

   function objStore_GetFile
     (obs      : access objStore;
      name     : Interfaces.C.Strings.chars_ptr;
      fileName : Interfaces.C.Strings.chars_ptr;
      opts     : access objStoreOptions)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:10157
   with Import => True, Convention => C, External_Name => "objStore_GetFile";

   --* @}
   -- end of obsGroup
   --* @}
   -- end of funcGroup
   -- Microservices.
   --* \defgroup microGroup Microservices
   -- *
   -- * ### NATS Microservices.
   -- *
   -- * Microservices can expose one or more request-response endpoints that process
   -- * incoming NATS messages.
   -- *
   -- * Microservices are created by calling micro_AddService, and configured by
   -- * passing a microServiceConfig to it. Many microservices can share a single
   -- * connection to a NATS server.
   -- *
   -- * Once created, a microservice will subscribe to all endpoints' subjects and
   -- * associate them with the configured handlers. It will also subscribe to and
   -- * service monitoring subjects for service-specific pings, metadata, and
   -- * statistics requests. The endpoint subscriptions are created with a queue
   -- * group, so that incoming requests are automatically load-balanced across all
   -- * running instances of a microservice. The monitoring subscriptions are not
   -- * grouped, each service instance receives and responds to all monitoring
   -- * requests.
   -- *
   -- * Once created, the microservice is asynchronous, message handlers and other
   -- * callbacks will be invoked in separate threads. No further action is needed.
   -- * Your program can use microService_Stop, microService_IsStopped to control the
   -- * execution of the service.
   -- *
   -- *  @{
   --

   --* \defgroup microTypes Types
   -- *
   -- * Microservice types.
   -- *
   -- *  @{
   --

   --*
   -- * @brief The Microservice client.
   -- *
   -- * Initialize with #micro_NewClient and destroy with #microClient_Destroy.
   -- *
   -- * @see micro_NewClient, microClient_Destroy
   --

   type micro_client_s is null record;   -- incomplete struct

   subtype microClient is micro_client_s;  -- nats/nats.h:10209

   --*
   -- * @brief The Microservice configuration object. For forward compatibility only.
   --

   type uu_for_forward_compatibility_only is
   null record;   -- incomplete struct

   subtype microClientConfig is
     uu_for_forward_compatibility_only;  -- nats/nats.h:10214

   --*
   -- * @brief `microEndpoint` represents a microservice endpoint.
   -- *
   -- * The only place where this struct is used by the user is in callbacks, to
   -- * identify which endpoint was called, or caused an error.
   -- *
   -- * @see microRequestHandler, microErrorHandler, microServiceConfig,
   -- * microEndpointConfig
   --

   type micro_endpoint_s is null record;   -- incomplete struct

   subtype microEndpoint is micro_endpoint_s;  -- nats/nats.h:10225

   --*
   -- * @brief The Microservice endpoint configuration object.
   -- *
   -- * @see micro_endpoint_config_s for descriptions of the fields,
   -- * micro_service_config_s, microServiceConfig, microService_AddEndpoint,
   -- * microGroup_AddEndpoint
   --

   type micro_endpoint_config_s;
   subtype microEndpointConfig is
     micro_endpoint_config_s;  -- nats/nats.h:10234

   --*
   -- * @brief static information about an endpoint.
   -- *
   -- * microEndpointInfo is returned by microService_GetInfo function, as part of microServiceInfo. It
   -- * is also accessible by sending a `$SRV.INFO.<service-name>[.<id>]` request to
   -- * the service. See micro_endpoint_info_s for descriptions of the fields.
   -- *
   -- * @see micro_endpoint_info_s, micro_service_info_s, microService_GetInfo
   --

   type micro_endpoint_info_s;
   subtype microEndpointInfo is micro_endpoint_info_s;  -- nats/nats.h:10245

   --*
   -- * @brief The Microservice endpoint-level stats struct.
   -- *
   -- * Returned as part of microEndpointStats. See micro_endpoint_stats_s for
   -- * descriptions of the fields.
   -- *
   -- * @see micro_endpoint_stats_s, microServiceStats, microService_GetStats
   --

   type micro_endpoint_stats_s;
   subtype microEndpointStats is micro_endpoint_stats_s;  -- nats/nats.h:10255

   --*
   -- * @brief the Microservice error object.
   -- *
   -- * This error type is returned by most microservice functions. You can create
   -- * your own custom errors by using #micro_Errorf and wrap existing errors using
   -- * #microError_Wrapf. Errors are heap-allocated and must be freed with either
   -- * #microError_Destroy or by passing it into #microRequest_Respond.
   -- *
   -- * There are no public fields in this struct, use #microError_Code,
   -- * #microError_Status, and #microError_String to get more information about the
   -- * error.
   --

   type micro_error_s is null record;   -- incomplete struct

   subtype microError is micro_error_s;  -- nats/nats.h:10269

   --*
   -- * @brief a collection of endpoints and other groups, with a
   -- * common prefix to their subjects and names.
   -- *
   -- * It has no other purpose than
   -- * convenience, for organizing endpoint subject space.
   --

   type micro_group_s is null record;   -- incomplete struct

   subtype microGroup is micro_group_s;  -- nats/nats.h:10278

   --*
   -- * @brief The Microservice endpoint *group* configuration object.
   -- *
   -- * @see micro_group_config_s for descriptions of the fields,
   -- * micro_service_config_s, micro_service_config_s, microService_AddGroup
   --

   type micro_group_config_s;
   subtype microGroupConfig is micro_group_config_s;  -- nats/nats.h:10286

   --*
   -- * @brief a request received by a microservice endpoint.
   -- *
   -- * @see micro_request_s for descriptions of the fields.
   --

   type micro_request_s is null record;   -- incomplete struct

   subtype microRequest is micro_request_s;  -- nats/nats.h:10293

   --*
   -- * @brief the main object for a configured microservice.
   -- *
   -- * It can be created with #micro_AddService, and configured by passing a
   -- * microServiceConfig to it. Once no longer needed, a microservice should be
   -- * destroyed with microService_Destroy.
   -- *
   -- * @see micro_AddService, microServiceConfig, microEndpointConfig,
   -- * microService_Destroy, microService_Stop, microService_IsStopped,
   -- * microService_Run
   --

   type micro_service_s is null record;   -- incomplete struct

   subtype microService is micro_service_s;  -- nats/nats.h:10306

   --*
   -- * @brief The microservice configuration object.
   -- *
   -- * The service is created with a clone of the config and all of its values, so
   -- * the original can be freed or modified after calling #micro_AddService. See
   -- * micro_service_config_s for descriptions of the fields.
   -- *
   -- * @see micro_service_config_s
   --

   type micro_service_config_s;
   subtype microServiceConfig is micro_service_config_s;  -- nats/nats.h:10317

   --*
   -- * @brief Information about a running microservice.
   -- *
   -- * microServiceInfo is the struct returned by microService_GetInfo function. It
   -- * is also accessible by sending a `$SRV.INFO.<service-name>[.<id>]` request to
   -- * the service. See micro_service_info_s for descriptions of the fields.
   -- *
   -- * @see micro_service_info_s, microService_GetInfo
   --

   type micro_service_info_s;
   subtype microServiceInfo is micro_service_info_s;  -- nats/nats.h:10328

   --*
   -- * @brief The Microservice service-level stats struct.
   -- *
   -- * @see micro_service_stats_s for descriptions of the fields,
   -- * microService_GetStats
   --

   type micro_service_stats_s;
   subtype microServiceStats is micro_service_stats_s;  -- nats/nats.h:10336

   micro_ErrorOutOfMemory : access microError  -- nats/nats.h:10339
   with
     Import        => True,
     Convention    => C,
     External_Name => "micro_ErrorOutOfMemory";

   micro_ErrorInvalidArg : access microError  -- nats/nats.h:10340
   with
     Import        => True,
     Convention    => C,
     External_Name => "micro_ErrorInvalidArg";

   --* @}
   -- end of microTypes
   --* \defgroup microCallbacks Callbacks
   -- *
   -- *  Microservice callbacks.
   -- *  @{
   --

   --*
   -- * @brief Callback type for request processing.
   -- *
   -- * This is the callback that one provides when creating a microservice endpoint.
   -- * The library will invoke this callback for each message arriving to the
   -- * specified subject.
   -- *
   -- * @param req The request object, containing the message and other relevant
   -- * references.
   -- *
   -- * @see microEndpointConfig, micro_endpoint_config_s.
   --

   type microRequestHandler is
     access function (arg1 : access microRequest) return access microError
   with Convention => C;  -- nats/nats.h:10362

   --*
   -- * @brief Callback type for async error notifications.
   -- *
   -- * If specified in microServiceConfig, this callback is invoked for internal
   -- * errors (e.g. message delivery failures) related to a microservice. If the
   -- * error is associated with an endpoint, the ep parameter points at the
   -- * endpoint. However, this handler may be invoked for errors happening in
   -- * monitoring subjects, in which case ep is NULL.
   -- *
   -- * The error handler is invoked asynchronously, in a separate thread.
   -- *
   -- * The error handler is not invoked for microservice-level errors that are sent
   -- * back to the client as responses. Note that the error counts in
   -- * microEndpointStats include both internal and service-level errors.
   -- *
   -- * @param m The microservice object.
   -- * @param ep The endpoint object, or NULL if the error is not associated with an
   -- * endpoint.
   -- * @param s The NATS status for the error.
   -- *
   -- * @see microServiceConfig, micro_service_config_s.
   --

   type microErrorHandler is
     access procedure
       (arg1 : access microService;
        arg2 : access microEndpoint;
        arg3 : NATS.Low_Level.nats_status_h.natsStatus)
   with Convention => C;  -- nats/nats.h:10386

   --*
   -- * @brief Callback type for `Done` (service stopped) notifications.
   -- *
   -- * If specified in microServiceConfig, this callback is invoked right after the
   -- * service stops. In the C client, this callback is invoked directly from the
   -- * microService_Stop function, in whatever thread is executing it.
   -- *
   -- * @param m The microservice object.
   -- *
   -- * @see microServiceConfig, micro_service_config_s.
   --

   type microDoneHandler is access procedure (arg1 : access microService)
   with Convention => C;  -- nats/nats.h:10399

   --* @}
   -- end of microCallbacks
   --* \defgroup microStructs Public structs
   -- *
   -- *  Microservice public structs.
   -- *
   -- *  @{
   --

   --*
   -- * The Microservice endpoint configuration object.
   --

   --*
   --     * @brief The name of the endpoint.
   --     *
   --     * Used in the service stats to list endpoints by name. Must not be empty.
   --

   type micro_endpoint_config_s is record
      Name         : Interfaces.C.Strings.chars_ptr;  -- nats/nats.h:10420
      Subject      : Interfaces.C.Strings.chars_ptr;  -- nats/nats.h:10431
      QueueGroup   : Interfaces.C.Strings.chars_ptr;  -- nats/nats.h:10437
      NoQueueGroup : aliased Extensions.bool;  -- nats/nats.h:10443
      Metadata     : aliased natsMetadata;  -- nats/nats.h:10449
      Handler      : microRequestHandler;  -- nats/nats.h:10454
      State        : System.Address;  -- nats/nats.h:10460
   end record
   with Convention => C_Pass_By_Copy;  -- nats/nats.h:10413

   --*
   --     * @brief The NATS subject the endpoint will listen on.
   --     *
   --     * Wildcards are allowed. If `Subject` is empty, it attempts to default to
   --     * `Name`, provided it is a valid subject.
   --     *
   --     * For endpoints added to a group, the subject is automatically prefixed
   --     * with the group's prefix.
   --

   --*
   --     * @brief Overrides the default queue group for the service.
   --     *
   --

   --*
   --     * @brief Disables the use of a queue group for the service.
   --     *
   --

   --*
   --     * @brief Metadata for the endpoint, a JSON-encoded user-provided object,
   --     * e.g. `{"key":"value"}`
   --

   --*
   --     * @brief The request handler for the endpoint.
   --

   --*
   --     * @brief A user-provided pointer to store with the endpoint
   --     * (state/closure).
   --

   --*
   -- * microEndpointInfo is the struct for the endpoint's static metadata.
   --

   --*
   --     * @brief The name of the service.
   --

   type micro_endpoint_info_s is record
      Name       : Interfaces.C.Strings.chars_ptr;  -- nats/nats.h:10471
      Subject    : Interfaces.C.Strings.chars_ptr;  -- nats/nats.h:10476
      QueueGroup : Interfaces.C.Strings.chars_ptr;  -- nats/nats.h:10482
      Metadata   : aliased natsMetadata;  -- nats/nats.h:10488
   end record
   with Convention => C_Pass_By_Copy;  -- nats/nats.h:10466

   --*
   --     * @brief The semantic version of the service.
   --

   --*
   --     * @brief Endpoint's actual queue group (the default "q", or one explicitly
   --     * set by the user), or omitted if NoQueueGroup was applied.
   --

   --*
   --     * @brief Metadata for the endpoint, a JSON-encoded user-provided object,
   --     * e.g. `{"key":"value"}`
   --

   --*
   -- * The Microservice endpoint stats struct.
   --

   subtype anon_array2643 is Interfaces.C.char_array (0 .. 2047);
   type micro_endpoint_stats_s is record
      Name                             :
        Interfaces.C.Strings.chars_ptr;  -- nats/nats.h:10496
      Subject                          :
        Interfaces.C.Strings.chars_ptr;  -- nats/nats.h:10497
      QueueGroup                       :
        Interfaces.C.Strings.chars_ptr;  -- nats/nats.h:10503
      NumRequests                      :
        aliased Interfaces.Integer_64;  -- nats/nats.h:10508
      NumErrors                        :
        aliased Interfaces.Integer_64;  -- nats/nats.h:10514
      ProcessingTimeSeconds            :
        aliased Interfaces.Integer_64;  -- nats/nats.h:10519
      ProcessingTimeNanoseconds        :
        aliased Interfaces.Integer_64;  -- nats/nats.h:10524
      AverageProcessingTimeNanoseconds :
        aliased Interfaces.Integer_64;  -- nats/nats.h:10529
      LastErrorString                  :
        aliased anon_array2643;  -- nats/nats.h:10534
   end record
   with Convention => C_Pass_By_Copy;  -- nats/nats.h:10494

   --*
   --     * @brief Endpoint's actual queue group (the default "q", or one explicitly
   --     * set by the user), or omitted if NoQueueGroup was applied.
   --

   --*
   --     * @brief The number of requests received by the endpoint.
   --

   --*
   --     * @brief The number of errors, service-level and internal, associated with
   --     * the endpoint.
   --

   --*
   --     * @brief total request processing time (the seconds part).
   --

   --*
   --     * @brief total request processing time (the nanoseconds part).
   --

   --*
   --     * @brief average request processing time, in ns.
   --

   --*
   --     * @brief a copy of the last error message.
   --

   --*
   -- * @brief The Microservice endpoint *group* configuration object.
   --

   --/ @brief The subject prefix for the group.
   type micro_group_config_s is record
      Prefix       : Interfaces.C.Strings.chars_ptr;  -- nats/nats.h:10543
      QueueGroup   : Interfaces.C.Strings.chars_ptr;  -- nats/nats.h:10546
      NoQueueGroup : aliased Extensions.bool;  -- nats/nats.h:10549
   end record
   with Convention => C_Pass_By_Copy;  -- nats/nats.h:10540

   --/ @brief Overrides the default queue group for the service.
   --/ @brief Disables the use of a queue group for the service.
   --*
   -- * @brief The Microservice top-level configuration object.
   -- *
   -- * The service is created with a clone of the config and all of its values, so
   -- * the original can be freed or modified after calling micro_AddService.
   --

   --*
   --     * @brief The name of the service.
   --     *
   --     * It can be used to compose monitoring messages specific to this service.
   --

   type micro_service_config_s is record
      Name         : Interfaces.C.Strings.chars_ptr;  -- nats/nats.h:10565
      Version      : Interfaces.C.Strings.chars_ptr;  -- nats/nats.h:10570
      Description  : Interfaces.C.Strings.chars_ptr;  -- nats/nats.h:10575
      QueueGroup   : Interfaces.C.Strings.chars_ptr;  -- nats/nats.h:10581
      NoQueueGroup : aliased Extensions.bool;  -- nats/nats.h:10587
      Metadata     : aliased natsMetadata;  -- nats/nats.h:10593
      Endpoint     : access microEndpointConfig;  -- nats/nats.h:10602
      StatsHandler : microRequestHandler;  -- nats/nats.h:10611
      ErrHandler   : microErrorHandler;  -- nats/nats.h:10620
      DoneHandler  : microDoneHandler;  -- nats/nats.h:10630
      State        : System.Address;  -- nats/nats.h:10639
   end record
   with Convention => C_Pass_By_Copy;  -- nats/nats.h:10558

   --*
   --     * @brief The (semantic) version of the service.
   --

   --*
   --     * @brief The description of the service.
   --

   --*
   --     * @brief Overrides the default queue group for the service ("q").
   --     *
   --

   --*
   --     * @brief Disables the use of a queue group for the service.
   --     *
   --

   --*
   --     * @brief Immutable metadata for the service, a JSON-encoded user-provided
   --     * object, e.g. `{"key":"value"}`
   --

   --*
   --     * @brief The "main" (aka default) endpoint configuration.
   --     *
   --     * It is the default in that it does not require calling
   --     * microService_AddEndpoint, it is added automatically when creating the
   --     * service.
   --

   --*
   --     * @brief A custom stats handler.
   --     *
   --     * It will be called to output the service's stats. It replaces the default
   --     * stats handler but can pull the service stats using microService_GetStats
   --     * function, then marshal them itself, as appropriate.
   --

   --*
   --     * @brief An error notification handler.
   --     *
   --     * It will be called asynchronously upon internal errors. It does not get
   --     * called for application-level errors, successfully sent out by the
   --     * microservice.
   --

   --*
   --     * @brief A callback handler for handling the final cleanup `Done` event,
   --     * right before the service is destroyed.
   --     *
   --     * It will be called directly from #microService_Stop method, so it may be
   --     * executed in any of the user threads or in the async callback thread if
   --     * the service stops itself on connection closed or an error event.
   --

   --*
   --     * @brief A user-provided pointer to state data.
   --     *
   --     * A closure that is accessible from the request, stats, and internal event
   --     * handlers. Please note that handlers are invoked on separate threads,
   --     * consider thread-safe mechanisms of accessing the data.
   --

   --*
   -- * microServiceInfo is the struct returned by microService_GetInfo function. It
   -- * is also accessible by sending a `$SRV.INFO.<service-name>[.<id>]` request to
   -- * the service.
   --

   --*
   --     * @brief Response type. Always `"io.nats.micro.v1.info_response"`.
   --

   type micro_service_info_s is record
      c_Type       : Interfaces.C.Strings.chars_ptr;  -- nats/nats.h:10652
      Name         : Interfaces.C.Strings.chars_ptr;  -- nats/nats.h:10657
      Version      : Interfaces.C.Strings.chars_ptr;  -- nats/nats.h:10662
      Description  : Interfaces.C.Strings.chars_ptr;  -- nats/nats.h:10667
      Id           : Interfaces.C.Strings.chars_ptr;  -- nats/nats.h:10672
      Metadata     : aliased natsMetadata;  -- nats/nats.h:10677
      Endpoints    : access microEndpointInfo;  -- nats/nats.h:10682
      EndpointsLen : aliased int;  -- nats/nats.h:10687
   end record
   with Convention => C_Pass_By_Copy;  -- nats/nats.h:10647

   --*
   --     * @brief The name of the service.
   --

   --*
   --     * @brief The semantic version of the service.
   --

   --*
   --     * @brief The description of the service.
   --

   --*
   --     * @brief The ID of the service instance responding to the request.
   --

   --*
   --     * @brief Metadata for the service, a JSON-encoded user-provided object, e.g. `{"key":"value"}`
   --

   --*
   --     * @brief Endpoints.
   --

   --*
   --     * @brief The number of endpoints in the `Endpoints` array.
   --

   --*
   -- * The Microservice stats struct.
   --

   --*
   --     * @brief Response type. Always `"io.nats.micro.v1.stats_response"`.
   --

   type micro_service_stats_s is record
      c_Type       : Interfaces.C.Strings.chars_ptr;  -- nats/nats.h:10698
      Name         : Interfaces.C.Strings.chars_ptr;  -- nats/nats.h:10703
      Version      : Interfaces.C.Strings.chars_ptr;  -- nats/nats.h:10708
      Id           : Interfaces.C.Strings.chars_ptr;  -- nats/nats.h:10713
      Started      : aliased Interfaces.Integer_64;  -- nats/nats.h:10718
      Endpoints    : access microEndpointStats;  -- nats/nats.h:10723
      EndpointsLen : aliased int;  -- nats/nats.h:10728
   end record
   with Convention => C_Pass_By_Copy;  -- nats/nats.h:10693

   --*
   --     * @brief The name of the service.
   --

   --*
   --     * @brief The semantic version of the service.
   --

   --*
   --     * @brief The ID of the service instance responding to the request.
   --

   --*
   --     * @brief The timestamp of when the service was started.
   --

   --*
   --     * @brief The stats for each endpoint of the service.
   --

   --*
   --     * @brief The number of endpoints in the `endpoints` array.
   --

   --* @}
   -- end of microStructs
   --* \defgroup microConstants Public constants
   -- *
   -- *  Microservice public constants.
   -- *  @{
   --

   --*
   -- * @brief The prefix for all microservice monitoring subjects.
   -- *
   -- * For example, `"$SRV.PING"`.
   --

   --*
   -- * @brief The `type` set in the `$SRV.INFO` responses.
   --

   --*
   -- * @brief For `$SRV.INFO.*` subjects.
   --

   --*
   -- * @brief The `type` set in the `$SRV.PING` response.
   --

   --*
   -- * @brief For `$SRV.PING` subjects.
   --

   --*
   -- * @brief The `type` set in the `STATS` response.
   --

   --*
   -- * @brief The "verb" used in `$SRV.STATS` subjects.
   --

   --*
   -- * @brief The response message header used to communicate an erroneous NATS
   -- * status back to the requestor.
   --

   --*
   -- * @brief The response message header used to communicate an error message back
   -- * to the requestor.
   --

   --*
   -- * @brief The response message header used to communicate an integer error code
   -- * back to the requestor.
   --

   --* @}
   -- end of microConstants
   --* \defgroup microFunctions Functions
   -- *
   -- *  Microservice functions.
   -- *  @{
   --

   --* \defgroup microServiceFunctions microService
   -- *
   -- *  Functions that operate with #microService.
   -- *  @{
   --

   --* @brief Creates and starts a new microservice.
   -- *
   -- * @note The microservice should be destroyed to clean up using
   -- * #microService_Destroy.
   -- *
   -- * @param new_microservice the location where to store the pointer to the new
   -- * #microService object.
   -- * @param nc the #natsConnection the service will use to receive and respond to
   -- * requests.
   -- * @param config a #microServiceConfig object with the configuration of the
   -- * service. See #micro_service_config_s for descriptions of the fields.
   -- *
   -- * @return a #microError if an error occurred.
   -- *
   -- * @see #microService_Destroy, #microService_AddEndpoint, #microServiceConfig,
   -- * #microEndpointConfig
   --

   function micro_AddService
     (new_microservice : System.Address;
      nc               : access natsConnection;
      config           : access microServiceConfig)
      return access microError  -- nats/nats.h:10826
   with Import => True, Convention => C, External_Name => "micro_AddService";

   --* @brief Adds an endpoint to a microservice and starts listening for messages.
   -- *
   -- * Endpoints are currently destroyed when the service is stopped, there is no
   -- * present way to remove or stop individual endpoints.
   -- *
   -- * @param m the #microService that the endpoint will be added to.
   -- * @param config a #microEndpointConfig object with the configuration of the
   -- * endpoint. See #micro_endpoint_config_s for descriptions of the fields.
   -- *
   -- * @return a #microError if an error occurred.
   -- *
   -- * @see #microService_Destroy, #microEndpointConfig
   --

   function microService_AddEndpoint
     (m : access microService; config : access microEndpointConfig)
      return access microError  -- nats/nats.h:10842
   with
     Import        => True,
     Convention    => C,
     External_Name => "microService_AddEndpoint";

   --* @brief Adds an group (prefix) to a microservice.
   -- *
   -- * Groups are associated with a service, and are destroyed when the service is
   -- * destroyed.
   -- *
   -- * @param new_group the location where to store the pointer to the new
   -- * #microGroup object.
   -- * @param m the #microService that the group will be added to.
   -- * @param config group parameters.
   -- *
   -- * @return a #microError if an error occurred.
   -- *
   -- * @see #microGroup_AddGroup, #microGroup_AddEndpoint
   --

   function microService_AddGroup
     (new_group : System.Address;
      m         : access microService;
      config    : access microGroupConfig)
      return access microError  -- nats/nats.h:10859
   with
     Import        => True,
     Convention    => C,
     External_Name => "microService_AddGroup";

   --* @brief Destroys a microservice, stopping it first if needed.
   -- *
   -- * @note This function may fail while stopping the service, do not assume
   -- * unconditional success if clean up is important.
   -- *
   -- * @param m the #microService to stop and destroy.
   -- *
   -- * @return a #microError if an error occurred.
   -- *
   -- * @see #microService_Stop, #microService_Run
   --

   function microService_Destroy
     (m : access microService) return access microError  -- nats/nats.h:10873
   with
     Import        => True,
     Convention    => C,
     External_Name => "microService_Destroy";

   --* @brief Returns the connection associated with the service. If the service
   -- * was successfully started, it is safe to assume it's not NULL, however it may
   -- * already have been disconnected or closed.
   -- *
   -- * @param m the #microService.
   -- *
   -- * @return a #natsConnection associated with the service.
   --

   function microService_GetConnection
     (m : access microService)
      return access natsConnection  -- nats/nats.h:10884
   with
     Import        => True,
     Convention    => C,
     External_Name => "microService_GetConnection";

   --* @brief Returns a #microServiceInfo for a microservice.
   -- *
   -- * @note the #microServiceInfo struct returned by this call should be freed with
   -- * #microServiceInfo_Destroy.
   -- *
   -- * @param new_info receives the pointer to the #microServiceInfo.
   -- * @param m the #microService to query.
   -- *
   -- * @return a #microError if an error occurred.
   -- *
   -- * @see #microServiceInfo, #micro_service_info_s
   --

   function microService_GetInfo
     (new_info : System.Address; m : access microService)
      return access microError  -- nats/nats.h:10899
   with
     Import        => True,
     Convention    => C,
     External_Name => "microService_GetInfo";

   --* @brief Returns the pointer to state data (closure). It is originally
   -- * provided in #microServiceConfig.State.
   -- *
   -- * @param m the #microService.
   -- *
   -- * @return the state pointer.
   -- *
   -- * @see #microServiceConfig
   --

   function microService_GetState
     (m : access microService) return System.Address  -- nats/nats.h:10911
   with
     Import        => True,
     Convention    => C,
     External_Name => "microService_GetState";

   --* @brief Returns run-time statistics for a microservice.
   -- *
   -- * @note the #microServiceStats struct returned by this call should be freed
   -- * with #microServiceStats_Destroy.
   -- *
   -- * @param new_stats receives the pointer to the #microServiceStats.
   -- * @param m the #microService to query.
   -- *
   -- * @return a #microError if an error occurred.
   -- *
   -- * @see #microServiceStats, #micro_service_stats_s
   --

   function microService_GetStats
     (new_stats : System.Address; m : access microService)
      return access microError  -- nats/nats.h:10926
   with
     Import        => True,
     Convention    => C,
     External_Name => "microService_GetStats";

   --* @brief Checks if the service is stopped.
   -- *
   -- * @param m the #microService.
   -- *
   -- * @return `true` if stopped, otherwise `false`.
   -- *
   -- * @see #micro_AddService, #microService_Stop, #microService_Run
   --

   function microService_IsStopped
     (m : access microService) return Extensions.bool  -- nats/nats.h:10937
   with
     Import        => True,
     Convention    => C,
     External_Name => "microService_IsStopped";

   --* @brief Waits for a microservice to stop.
   -- *
   -- * #micro_AddService starts the service with async subscriptions.
   -- * #microService_Run waits for the service to stop.
   -- *
   -- * @param m the #microService.
   -- *
   -- * @return a #microError for invalid arguments, otherwise always succeeds.
   -- *
   -- * @see #micro_AddService, #microService_Stop
   --

   function microService_Run
     (m : access microService) return access microError  -- nats/nats.h:10951
   with Import => True, Convention => C, External_Name => "microService_Run";

   --* @brief Stops a running microservice.
   -- *
   -- * Drains and closes the all subscriptions (endpoints and monitoring), resets
   -- * the stats, and calls the `Done` callback for the service, so it can do its
   -- * own clean up if needed.
   -- *
   -- * It is possible that this call encounters an error while stopping the service,
   -- * in which case it aborts and returns the error. The service then may be in a
   -- * partially stopped state, and the `Done` callback will not have been called.
   -- *
   -- * @param m the #microService.
   -- *
   -- * @return a #microError if an error occurred.
   -- *
   -- * @see #micro_AddService, #microService_Run
   --

   function microService_Stop
     (m : access microService) return access microError  -- nats/nats.h:10970
   with Import => True, Convention => C, External_Name => "microService_Stop";

   --* @}
   -- end of microServiceFunctions
   --* \defgroup microGroupFunctions microGroup
   -- *
   -- *  Functions that operate with #microGroup.
   -- *  @{
   --

   --* @brief Adds a sub-group to #microGroup.
   -- *
   -- * The new subgroup will be prefixed as "parent_prefix.prefix.". Groups are
   -- * associated with a service, and are destroyed when the service is destroyed.
   -- *
   -- * @param new_group the location where to store the pointer to the new
   -- * #microGroup object.
   -- * @param parent the #microGroup that the new group will be added to.
   -- * @param config group parameters.
   -- *
   -- * @return a #microError if an error occurred.
   -- *
   -- * @see #microGroup_AddGroup, #microGroup_AddEndpoint
   --

   function microGroup_AddGroup
     (new_group : System.Address;
      parent    : access microGroup;
      config    : access microGroupConfig)
      return access microError  -- nats/nats.h:10995
   with
     Import        => True,
     Convention    => C,
     External_Name => "microGroup_AddGroup";

   --* @brief Adds an endpoint to a #microGroup and starts listening for messages.
   -- *
   -- * This is a convenience method to add an endpoint with its `Subject` and `Name`
   -- * prefixed with the group's prefix.
   -- *
   -- * @param g the #microGroup that the endpoint will be added to.
   -- * @param config a #microEndpointConfig object with the configuration of the
   -- * endpoint. See #micro_endpoint_config_s for descriptions of the fields.
   -- *
   -- * @return a #microError if an error occurred.
   -- *
   -- * @see #microService_Destroy, #microService_AddEndpoint, #microEndpointConfig
   --

   function microGroup_AddEndpoint
     (g : access microGroup; config : access microEndpointConfig)
      return access microError  -- nats/nats.h:11011
   with
     Import        => True,
     Convention    => C,
     External_Name => "microGroup_AddEndpoint";

   --* @}
   -- end of microGroupFunctions
   --* \defgroup microRequestFunctions microRequest
   -- *
   -- *  Functions that operate with #microRequest.
   -- *  @{
   --

   --* @brief Adds a header to the underlying NATS request message.
   -- *
   -- * @param req the request.
   -- * @param key the key under which the `value` will be stored. It can't ne `NULL`
   -- * or empty.
   -- * @param value the string to add to the values associated with the given `key`.
   -- * The value can be `NULL` or empty string.
   -- *
   -- * @return a #microError if an error occurred.
   -- *
   -- * @see #natsMsgHeader_Add, #microRequest_DeleteHeader, #microRequest_GetHeaderKeys,
   -- * #microRequest_GetHeaderValue, #microRequest_GetHeaderValues
   --

   function microRequest_AddHeader
     (req   : access microRequest;
      key   : Interfaces.C.Strings.chars_ptr;
      value : Interfaces.C.Strings.chars_ptr)
      return access microError  -- nats/nats.h:11035
   with
     Import        => True,
     Convention    => C,
     External_Name => "microRequest_AddHeader";

   --* @brief Deletes a header from the underlying NATS request message.
   -- *
   -- * @param req the request.
   -- * @param key the key to delete from the headers map.
   -- *
   -- * @return a #microError if an error occurred.
   -- *
   -- * @see #natsMsgHeader_Delete, #microRequest_AddHeader
   --

   function microRequest_DeleteHeader
     (req : access microRequest; key : Interfaces.C.Strings.chars_ptr)
      return access microError  -- nats/nats.h:11047
   with
     Import        => True,
     Convention    => C,
     External_Name => "microRequest_DeleteHeader";

   --* @brief Returns the connection associated with the request.
   -- *
   -- * @param req the request.
   -- *
   -- * @return a #natsConnection associated with the request. In fact, it's the
   -- * connection associated with the service, so by the time the request handler is
   -- * invoked the connection state may be different from when it was received.
   --

   function microRequest_GetConnection
     (req : access microRequest)
      return access natsConnection  -- nats/nats.h:11058
   with
     Import        => True,
     Convention    => C,
     External_Name => "microRequest_GetConnection";

   --* @brief Returns the data in the the request, as a byte array.
   -- *
   -- * @note The request owns the data, so it should not be freed other than with
   -- * `microRequest_Destroy`.
   -- * @note The data is not `NULL` terminated. Use `microRequest_GetDataLength` to
   -- * obtain the number of bytes.
   -- *
   -- * @param req the request.
   -- *
   -- * @return a pointer to the request's data.
   -- *
   -- * @see #natsMsg_GetData, #microRequest_GetDataLength
   --

   function microRequest_GetData
     (req : access microRequest)
      return Interfaces.C.Strings.chars_ptr  -- nats/nats.h:11074
   with
     Import        => True,
     Convention    => C,
     External_Name => "microRequest_GetData";

   --* @brief Returns the number of data bytes in the the request.
   -- *
   -- * @param req the request.
   -- *
   -- * @return the number of data bytes in the request.
   -- *
   -- * @see #natsMsg_GetDataLength, #microRequest_GetData
   --

   function microRequest_GetDataLength
     (req : access microRequest) return int  -- nats/nats.h:11085
   with
     Import        => True,
     Convention    => C,
     External_Name => "microRequest_GetDataLength";

   --* \brief Returns the pointer to the user-provided endpoint state, if
   -- * the request is associated with an endpoint.
   -- *
   -- * @param req the request.
   -- *
   -- * @return the `state` pointer provided in microEndpointConfig.
   -- *
   -- * @see #microEndpointConfig, #micro_endpoint_config_s
   --

   function microRequest_GetEndpointState
     (req : access microRequest) return System.Address  -- nats/nats.h:11097
   with
     Import        => True,
     Convention    => C,
     External_Name => "microRequest_GetEndpointState";

   --* @brief Gets the list of all header keys in the NATS message underlying the
   -- * request.
   -- *
   -- * The returned strings are own by the library and MUST not be freed or altered.
   -- * However, the returned array `keys` MUST be freed by the user.
   -- *
   -- * @param req the request.
   -- * @param keys the memory location where the library will store the pointer to
   -- * the array of keys.
   -- * @param count the memory location where the library will store the number of
   -- * keys returned.
   -- *
   -- * @return a #microError if an error occurred.
   -- *
   -- * @see #natsMsgHeader_Keys, #microRequest_GetHeaderValue, #microRequest_GetHeaderValues
   --

   function microRequest_GetHeaderKeys
     (req : access microRequest; keys : System.Address; count : access int)
      return access microError  -- nats/nats.h:11116
   with
     Import        => True,
     Convention    => C,
     External_Name => "microRequest_GetHeaderKeys";

   --* @brief Get the header entry associated with `key` from the NATS message underlying the request.
   -- *
   -- * @param req the request.
   -- * @param key the key for which the value is requested.
   -- * @param value the memory location where the library will store the pointer to the first
   -- * value (if more than one is found) associated with the `key`.
   -- *
   -- * @return a #microError if an error occurred.
   -- *
   -- * @see #natsMsgHeader_Get, #microRequest_GetHeaderValue, #microRequest_GetHeaderValues
   --

   function microRequest_GetHeaderValue
     (req   : access microRequest;
      key   : Interfaces.C.Strings.chars_ptr;
      value : System.Address) return access microError  -- nats/nats.h:11130
   with
     Import        => True,
     Convention    => C,
     External_Name => "microRequest_GetHeaderValue";

   --* @brief Get all header values associated with `key` from the NATS message
   -- * underlying the request.
   -- *
   -- * @param req the request.
   -- * @param key the key for which the values are requested.
   -- * @param values the memory location where the library will store the pointer to
   -- * the array value (if more than one is found) associated with the `key`.
   -- * @param count the memory location where the library will store the number of
   -- * values returned.
   -- *
   -- * @return a #microError if an error occurred.
   -- *
   -- * @see #natsMsgHeader_Values, #microRequest_GetHeaderValue,
   -- * #microRequest_GetHeaderKeys
   --

   function microRequest_GetHeaderValues
     (req    : access microRequest;
      key    : Interfaces.C.Strings.chars_ptr;
      values : System.Address;
      count  : access int) return access microError  -- nats/nats.h:11148
   with
     Import        => True,
     Convention    => C,
     External_Name => "microRequest_GetHeaderValues";

   --* @brief Get the NATS message underlying the request.
   -- *
   -- * @param req the request.
   -- *
   -- * @return the pointer to #natsMsg.
   --

   function microRequest_GetMsg
     (req : access microRequest) return access natsMsg  -- nats/nats.h:11157
   with
     Import        => True,
     Convention    => C,
     External_Name => "microRequest_GetMsg";

   --* @brief Returns the reply subject set in this message.
   -- *
   -- * Returns the reply, possibly `NULL`.
   -- *
   -- * @warning The string belongs to the message and must not be freed.
   -- * Copy it if needed.
   -- *
   -- * @param req the request.
   --

   function microRequest_GetReply
     (req : access microRequest)
      return Interfaces.C.Strings.chars_ptr  -- nats/nats.h:11169
   with
     Import        => True,
     Convention    => C,
     External_Name => "microRequest_GetReply";

   --* @brief Returns the pointer to the microservice associated with the request.
   -- *
   -- * @param req the request.
   -- *
   -- * @return the microservice pointer.
   --

   function microRequest_GetService
     (req : access microRequest)
      return access microService  -- nats/nats.h:11178
   with
     Import        => True,
     Convention    => C,
     External_Name => "microRequest_GetService";

   --* @brief Returns the pointer to the user-provided service state.
   -- *
   -- * @param req the request.
   -- *
   -- * @return the `state` pointer provided in microServiceConfig.
   -- *
   -- * @see #microServiceConfig, #micro_service_config_s
   --

   function microRequest_GetServiceState
     (req : access microRequest) return System.Address  -- nats/nats.h:11189
   with
     Import        => True,
     Convention    => C,
     External_Name => "microRequest_GetServiceState";

   --* @brief Returns the subject of the request message.
   -- *
   -- * @warning The string belongs to the message and must not be freed.
   -- * Copy it if needed.
   -- *
   -- * @param req the request.
   --

   function microRequest_GetSubject
     (req : access microRequest)
      return Interfaces.C.Strings.chars_ptr  -- nats/nats.h:11199
   with
     Import        => True,
     Convention    => C,
     External_Name => "microRequest_GetSubject";

   --*
   -- * @brief Respond to a request, on the same NATS connection.
   -- *
   -- * @param req the request.
   -- * @param data the response data.
   -- * @param len the length of the response data.
   -- *
   -- * @return an error, if any.
   --

   function microRequest_Respond
     (req  : access microRequest;
      data : Interfaces.C.Strings.chars_ptr;
      len  : size_t) return access microError  -- nats/nats.h:11211
   with
     Import        => True,
     Convention    => C,
     External_Name => "microRequest_Respond";

   --*
   -- * @brief Respond to a request with a simple error.
   -- *
   -- * If err is NULL, `RespondError` does nothing.
   -- *
   -- * @note microRequest_RespondError is called automatically if the handler returns
   -- * an error. Usually, there is no need for a handler to use this function
   -- * directly. If the request
   -- *
   -- * @param req the request.
   -- * @param err the error to include in the response header. If `NULL`, no error.
   -- *
   -- * @return an error, if any.
   --

   function microRequest_RespondError
     (req : access microRequest; err : access microError)
      return access microError  -- nats/nats.h:11228
   with
     Import        => True,
     Convention    => C,
     External_Name => "microRequest_RespondError";

   --*
   -- * @brief Respond to a message, with an OK or an error.
   -- *
   -- * If err is NULL, `RespondErrorWithData` is equivalent to `Respond`. If err is
   -- * not NULL, the response will include the error in the response header, and err
   -- * will be freed.
   -- *
   -- * The following example illustrates idiomatic usage in a request handler. Since
   -- * this handler handles its own error responses, the only error it might return
   -- * would be a failure to send the response.
   -- *
   -- * \code{.c}
   -- * err = somefunc();
   -- * if (err != NULL) {
   -- *     return microRequest_RespondCustom(req, err, error_data, data_len);
   -- * }
   -- * ...
   -- * \endcode
   -- *
   -- * Or, if the request handler has its own cleanup logic:
   -- *
   -- * \code{.c}
   -- * if (err = somefunc(), err != NULL)
   -- *     goto CLEANUP;
   -- * ...
   -- *
   -- * CLEANUP:
   -- * if (err != NULL) {
   -- *     return microRequest_RespondCustom(req, err, error_data, data_len);
   -- * }
   -- * return NULL;
   -- * \endcode
   -- *
   -- * @param req the request.
   -- * @param err the error to include in the response header. If `NULL`, no error.
   -- * @param data the response data.
   -- * @param len the length of the response data.
   -- *
   -- * @note
   -- *
   -- *
   -- * @return an error, if any.
   --

   function microRequest_RespondCustom
     (req  : access microRequest;
      err  : access microError;
      data : Interfaces.C.Strings.chars_ptr;
      len  : size_t) return access microError  -- nats/nats.h:11274
   with
     Import        => True,
     Convention    => C,
     External_Name => "microRequest_RespondCustom";

   --* @brief Add `value` to the header associated with `key` in the NATS message
   -- * underlying the request.
   -- *
   -- * @param req the request.
   -- * @param key the key under which the `value` will be stored. It can't ne `NULL`
   -- * or empty.
   -- * @param value the string to store under the given `key`. The value can be
   -- * `NULL` or empty string.
   -- *
   -- * @return a #microError if an error occurred.
   -- *
   -- * @see #natsMsgHeader_Set
   --

   function microRequest_SetHeader
     (req   : access microRequest;
      key   : Interfaces.C.Strings.chars_ptr;
      value : Interfaces.C.Strings.chars_ptr)
      return access microError  -- nats/nats.h:11290
   with
     Import        => True,
     Convention    => C,
     External_Name => "microRequest_SetHeader";

   --* @}
   -- end of microRequestFunctions
   --* \defgroup microErrorFunctions microError
   -- *
   -- *  Functions that create and manipulate #microError.
   -- *  @{
   --

   --* @brief creates a new #microError, with a printf-like formatted message.
   -- *
   -- * @note Errors must be freed with #microError_Destroy, but often they are
   -- * simply returned up the call stack.
   -- *
   -- * @param format printf-like format.
   -- *
   -- * @return a new #microError or micro_ErrorOutOfMemory.
   --

   function micro_Errorf
     (format : Interfaces.C.Strings.chars_ptr  -- , ...
      ) return access microError  -- nats/nats.h:11310
   with Import => True, Convention => C, External_Name => "micro_Errorf";

   --* @brief creates a new #microError, with a code and a printf-like formatted
   -- * message.
   -- *
   -- * @note Errors must be freed with #microError_Destroy, but often they are
   -- * simply returned up the call stack.
   -- *
   -- * @param code an `int` code, loosely modeled after the HTTP status code.
   -- * @param format printf-like format.
   -- *
   -- * @return a new #microError or micro_ErrorOutOfMemory.
   --

   function micro_ErrorfCode
     (code   : int;
      format : Interfaces.C.Strings.chars_ptr  -- , ...
      ) return access microError  -- nats/nats.h:11324
   with Import => True, Convention => C, External_Name => "micro_ErrorfCode";

   --* @brief Wraps a NATS status into a #microError, if not a NATS_OK.
   -- *
   -- * @param s NATS status of receiving the response.
   -- *
   -- * @return a new #microError or `NULL` if no error if found.
   --

   function micro_ErrorFromStatus
     (s : NATS.Low_Level.nats_status_h.natsStatus)
      return access microError  -- nats/nats.h:11333
   with
     Import        => True,
     Convention    => C,
     External_Name => "micro_ErrorFromStatus";

   --* @brief returns the int code of the error.
   -- *
   -- * @param err the error.
   -- *
   -- * @return the int code.
   --

   function microError_Code
     (err : access microError) return int  -- nats/nats.h:11342
   with Import => True, Convention => C, External_Name => "microError_Code";

   --* @brief destroys a #microError.
   -- *
   -- * @param err the error.
   --

   procedure microError_Destroy (err : access microError)  -- nats/nats.h:11349
   with Import => True, Convention => C, External_Name => "microError_Destroy";

   --*
   -- * @brief Returns the NATS status associated with the error.
   -- *
   -- * @param err
   -- *
   -- * @return the status
   --

   function microError_Status
     (err : access microError)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:11361
   with Import => True, Convention => C, External_Name => "microError_Status";

   --*
   -- * @brief Returns a printable string with the error message.
   -- *
   -- * This function outputs into a user-provided buffer, and returns a "`%s`-able"
   -- * pointer to it.
   -- *
   -- * @param err the error.
   -- * @param buf the output buffer.
   -- * @param len the capacity of the output buffer.
   -- * @return `buf`
   --

   function microError_String
     (err : access microError;
      buf : Interfaces.C.Strings.chars_ptr;
      len : size_t) return Interfaces.C.Strings.chars_ptr  -- nats/nats.h:11375
   with Import => True, Convention => C, External_Name => "microError_String";

   --*
   -- * @brief Wraps an existing #microError with a higher printf-like formatted
   -- * message.
   -- *
   -- * @warning The original error may be freed and should not be referred to after
   -- * having been wrapped.
   -- *
   -- * @param err the original error
   -- * @param format the new message to prepend to the original error message.
   -- * @param ...
   -- *
   -- * @return a new, wrapped, error.
   --

   function microError_Wrapf
     (err    : access microError;
      format : Interfaces.C.Strings.chars_ptr  -- , ...
      ) return access microError  -- nats/nats.h:11391
   with Import => True, Convention => C, External_Name => "microError_Wrapf";

   --* @}
   -- end of microErrorFunctions
   --* \defgroup microClientFunctions microClient
   -- *
   -- *  @{
   --

   --*
   -- * @brief Creates a new microservice client.
   -- *
   -- * @param new_client received the pointer to the new client.
   -- * @param nc a NATS connection.
   -- * @param cfg for future use, use NULL for now.
   -- *
   -- * @return a #microError if an error occurred.
   --

   function micro_NewClient
     (new_client : System.Address;
      nc         : access natsConnection;
      cfg        : access microClientConfig)
      return access microError  -- nats/nats.h:11410
   with Import => True, Convention => C, External_Name => "micro_NewClient";

   --*
   -- * @brief Destroys a microservice client.
   -- *
   -- * @param client the client to destroy.
   --

   procedure microClient_Destroy
     (client : access microClient)  -- nats/nats.h:11418
   with
     Import        => True,
     Convention    => C,
     External_Name => "microClient_Destroy";

   --*
   -- * @brief Sends a request to a microservice and receives the response.
   -- *
   -- * @param reply receives the pointer to the response NATS message. `reply` must
   -- * be freed with #natsMsg_Destroy.
   -- * @param client the client to use.
   -- * @param subject the subject to send the request on.
   -- * @param data the request data.
   -- * @param data_len the request data length.
   -- *
   -- * @return a #microError if an error occurred.
   --

   function microClient_DoRequest
     (reply    : System.Address;
      client   : access microClient;
      subject  : Interfaces.C.Strings.chars_ptr;
      data     : Interfaces.C.Strings.chars_ptr;
      data_len : int) return access microError  -- nats/nats.h:11433
   with
     Import        => True,
     Convention    => C,
     External_Name => "microClient_DoRequest";

   --* @}
   -- end of microClientFunctions
   --* \defgroup microCleanupFunctions Miscellaneous
   -- *
   -- *  Functions to destroy miscellaneous objects.
   -- *  @{
   --

   --*
   -- * @brief Destroys a #microServiceInfo object.
   -- *
   -- * @param info the object to destroy.
   --

   procedure microServiceInfo_Destroy
     (info : access microServiceInfo)  -- nats/nats.h:11449
   with
     Import        => True,
     Convention    => C,
     External_Name => "microServiceInfo_Destroy";

   --*
   -- * @brief Destroys a #microServiceStats object.
   -- *
   -- * @param stats the object to destroy.
   --

   procedure microServiceStats_Destroy
     (stats : access microServiceStats)  -- nats/nats.h:11457
   with
     Import        => True,
     Convention    => C,
     External_Name => "microServiceStats_Destroy";

   --* @}
   -- end of microCleanupFunctions
   --* @}
   -- end of microFunctions
   --* @}
   -- end of microGroup
   --*  \defgroup wildcardsGroup Wildcards
   -- *  @{
   -- *  Use of wildcards. There are two type of wildcards: `*` for partial,
   -- *  and `>` for full.
   -- *
   -- *  A subscription on subject `foo.*` would receive messages sent to:
   -- *  - `foo.bar`
   -- *  - `foo.baz`
   -- *
   -- *  but not on:
   -- *
   -- *  - `foo.bar.baz` (too many elements)
   -- *  - `bar.foo`. (does not start with `foo`).
   -- *
   -- *  A subscription on subject `foo.>` would receive messages sent to:
   -- *  - `foo.bar`
   -- *  - `foo.baz`
   -- *  - `foo.bar.baz`
   -- *
   -- *  but not on:
   -- *  - `foo` (only one element, needs at least two)
   -- *  - `bar.baz` (does not start with `foo`).
   -- ** @}

   --*  \defgroup envVariablesGroup Environment Variables
   -- *  @{
   -- *  You will find here the environment variables that change the default behavior
   -- *  of the NATS C Client library.
   -- *
   -- *  They are retrieved in #nats_Open but will not take precendence over explicit
   -- *  configuration by the application.
   -- *
   -- *  In other words, if the environment variable `NATS_DEFAULT_LIB_WRITE_DEADLINE`
   -- *  is set to say 2000 (in milliseconds, so 2 seconds), then any connection that
   -- *  is created with an option object that has not been explicitly configured
   -- *  with #natsOptions_SetWriteDeadline, will use a 2 seconds TCP write deadline,
   -- *  otherwise the value specified by the #natsOptions_SetWriteDeadline API will be used.
   -- *
   -- *  \note Using #nats_OpenWithConfig prevents the use of the environment
   -- *  variables because the library would not be able to distinguish between the
   -- *  user wanting to explicitly disable a feature or set a value to 0 from the
   -- *  normal `C` type initialization. In other words, suppose that the environment
   -- *  variable `NATS_DEFAULT_TO_LIB_MSG_DELIVERY` is set and the user calls
   -- *  #nats_OpenWithConfig, the library would not know if #natsClientConfig.DefaultToThreadPool
   -- *  is set to `false` because the user wanted to disable thread pool or because it
   -- *  is initialized to `false` when the #natsClientConfig structure is initialized
   -- *  on the stack.
   -- *
   -- *  The primary intent of these environment variables is to be able to change
   -- *  the behavior of the library without needing to modify the code, which
   -- *  is very valuable for the test suite that can be run with the same code base
   -- *  and simply setting the variable before the run.
   -- *
   -- * <table>
   -- * <tr><th>Name<th>Effect
   -- * <tr><td style="text-align: center;"><b>`NATS_DEFAULT_TO_LIB_MSG_DELIVERY`</b><td>If set (to any value), message delivery uses a global thread pool (see #natsOptions_UseGlobalMessageDelivery)
   -- * <tr><td style="text-align: center;"><b>`NATS_DEFAULT_LIB_MSG_DELIVERY_POOL_SIZE`</b><td>Sets the message delivery thread pool size (see #nats_SetMessageDeliveryPoolSize)
   -- * <tr><td style="text-align: center;"><b>`NATS_DEFAULT_LIB_WRITE_DEADLINE`</b><td>Sets the write deadline (in milliseconds). See #natsOptions_SetWriteDeadline
   -- * </table>
   -- *
   -- ** @}

end NATS.Low_Level.nats_nats_h;

pragma Style_Checks (On);
pragma Warnings (On, "-gnatwu");
