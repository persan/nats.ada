pragma Ada_2012;

pragma Style_Checks (Off);
pragma Warnings (Off, "-gnatwu");

with Interfaces.C; use Interfaces.C;

package NATS.Low_Level.nats_status_h is

  -- Copyright 2015-2025 The NATS Authors
  -- Licensed under the Apache License, Version 2.0 (the "License");
  -- you may not use this file except in compliance with the License.
  -- You may obtain a copy of the License at
  -- http://www.apache.org/licenses/LICENSE-2.0
  -- Unless required by applicable law or agreed to in writing, software
  -- distributed under the License is distributed on an "AS IS" BASIS,
  -- WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
  -- See the License for the specific language governing permissions and
  -- limitations under the License.
  --/ The connection state
  -- This is deprecated and applications referencing connection
  -- status should be updated to use the values prefixed with NATS_CONN_STATUS_.
  --/< The connection has been disconnected
  --/< The connection is in the process or connecting
  --/< The connection is connected
  --/< The connection is closed
  --/< The connection is in the process or reconnecting
  --/< The connection is draining subscriptions
  --/< The connection is draining publishers
  --/< The connection has been disconnected
  --/< The connection is in the process or connecting
  --/< The connection is connected
  --/< The connection is closed
  --/< The connection is in the process or reconnecting
  --/< The connection is draining subscriptions
  --/< The connection is draining publishers
   type natsConnStatus is 
     (NATS_CONN_STATUS_DISCONNECTED,
      NATS_CONN_STATUS_CONNECTING,
      NATS_CONN_STATUS_CONNECTED,
      NATS_CONN_STATUS_CLOSED,
      NATS_CONN_STATUS_RECONNECTING,
      NATS_CONN_STATUS_DRAINING_SUBS,
      NATS_CONN_STATUS_DRAINING_PUBS)
   with Convention => C;  -- nats/status.h:46

  --/ Status returned by most of the APIs
  --/< Success
  --/< Generic error
  --/< Error when parsing a protocol message,
  --/  or not getting the expected message.
  --/< IO Error (network communication).
  --/< The protocol message read from the socket
  --/  does not fit in the read buffer.
  --/< Operation on this connection failed because
  --/  the connection is closed.
  --/< Unable to connect, the server could not be
  --/  reached or is not running.
  --/< The server closed our connection because it
  --/  did not receive PINGs at the expected interval.
  --/< The client is configured to use TLS, but the
  --/  server is not.
  --/< The server expects a TLS connection.
  --/< The connection was disconnected. Depending on
  --/  the configuration, the connection may reconnect.
  --/< The connection failed due to authentication error.
  --/< The action is not permitted.
  --/< An action could not complete because something
  --/  was not found. So far, this is an internal error.
  --/< Incorrect URL. For instance no host specified in
  --/  the URL.
  --/< Invalid subject, for instance NULL or empty string.
  --/< An invalid argument is passed to a function. For
  --/  instance passing NULL to an API that does not
  --/  accept this value.
  --/< The call to a subscription function fails because
  --/  the subscription has previously been closed.
  --/< Timeout must be positive numbers.
  --/< An unexpected state, for instance calling
  --/  #natsSubscription_NextMsg() on an asynchronous
  --/  subscriber.
  --/< The maximum number of messages waiting to be
  --/  delivered has been reached. Messages are dropped.
  --/< Attempt to send a payload larger than the maximum
  --/  allowed by the NATS Server.
  --/< Attempt to receive more messages than allowed, for
  --/  instance because of #natsSubscription_AutoUnsubscribe().
  --/< A buffer is not large enough to accommodate the data.
  --/< An operation could not complete because of insufficient
  --/  memory.
  --/< Some system function returned an error.
  --/< An operation timed-out. For instance
  --/  #natsSubscription_NextMsg().
  --/< The library failed to initialize.
  --/< The library is not yet initialized.
  --/< An SSL error occurred when trying to establish a
  --/  connection.
  --/< The server does not support this action.
  --/< A connection could not be immediately established and
  --/  #natsOptions_SetRetryOnFailedConnect() specified
  --/  a connected callback. The connect is retried asynchronously.
  --/< A connection and/or subscription entered the draining mode.
  --/  Some operations will fail when in that mode.
  --/< An invalid queue name was passed when creating a queue subscription.
  --/< No responders were running when the server received the request.
  --/< For JetStream subscriptions, it means that a consumer sequence mismatch was discovered.
  --/< For JetStream subscriptions, it means that the library detected that server heartbeats have been missed.
  --/< Attempt to receive messages than allowed by the byte limit, for
  --/  instance in js_PullSubscribeAsync().
  --/< Pin ID sent in the request does not match the currently pinned
  --/  consumer subscriber ID on the server.
  --/< The config is not valid for the operation. For example, requesting
  --/  counters when AllowMsgCounter has not been set on the stream configuration.
  --/< Maximum status value, this element MUST be the last one
   type natsStatus is 
     (NATS_OK,
      NATS_ERR,
      NATS_PROTOCOL_ERROR,
      NATS_IO_ERROR,
      NATS_LINE_TOO_LONG,
      NATS_CONNECTION_CLOSED,
      NATS_NO_SERVER,
      NATS_STALE_CONNECTION,
      NATS_SECURE_CONNECTION_WANTED,
      NATS_SECURE_CONNECTION_REQUIRED,
      NATS_CONNECTION_DISCONNECTED,
      NATS_CONNECTION_AUTH_FAILED,
      NATS_NOT_PERMITTED,
      NATS_NOT_FOUND,
      NATS_ADDRESS_MISSING,
      NATS_INVALID_SUBJECT,
      NATS_INVALID_ARG,
      NATS_INVALID_SUBSCRIPTION,
      NATS_INVALID_TIMEOUT,
      NATS_ILLEGAL_STATE,
      NATS_SLOW_CONSUMER,
      NATS_MAX_PAYLOAD,
      NATS_MAX_DELIVERED_MSGS,
      NATS_INSUFFICIENT_BUFFER,
      NATS_NO_MEMORY,
      NATS_SYS_ERROR,
      NATS_TIMEOUT,
      NATS_FAILED_TO_INITIALIZE,
      NATS_NOT_INITIALIZED,
      NATS_SSL_ERROR,
      NATS_NO_SERVER_SUPPORT,
      NATS_NOT_YET_CONNECTED,
      NATS_DRAINING,
      NATS_INVALID_QUEUE_NAME,
      NATS_NO_RESPONDERS,
      NATS_MISMATCH,
      NATS_MISSED_HEARTBEAT,
      NATS_LIMIT_REACHED,
      NATS_PIN_ID_MISMATCH,
      NATS_INVALID_CONFIG,
      NATS_MAX_STATUS_VALUE)
   with Convention => C;  -- nats/status.h:144

  --/< Resource limits exceeded for account
  --/< Bad request
  --/< Incomplete results
  --/< No suitable peers for placement
  --/< JetStream not in clustered mode
  --/< JetStream cluster not assigned to this server
  --/< JetStream system temporarily unavailable
  --/< JetStream cluster can not handle request
  --/< JetStream clustering support required
  --/< Tags placement not supported for operation
  --/< General consumer creation failure string
  --/< Consumer name already in use
  --/< Consumer not found
  --/< Deliver subject not valid
  --/< Consumer expected to be durable but no durable name set in subject
  --/< Consumer name in subject does not match durable name in request
  --/< Consumer expected to be durable but a durable name was not set
  --/< Consumer expected to be ephemeral but detected a durable name set in subject
  --/< Consumer expected to be ephemeral but a durable name was set in request
  --/< Stream external api prefix must not overlap
  --/< Stream external delivery prefix overlaps with stream subject
  --/< Insufficient resources
  --/< Stream external delivery prefix must not contain wildcards
  --/< Invalid JSON
  --/< Maximum consumers exceeds account limit
  --/< Maximum number of streams reached
  --/< Insufficient memory resources available
  --/< Generic mirror consumer setup failure
  --/< Stream mirror must have max message size >= source
  --/< Stream mirrors can not also contain other sources
  --/< Stream mirrors can not have both start seq and start time configured
  --/< Stream mirrors can not contain filtered subjects
  --/< Stream mirrors can not also contain subjects
  --/< Account not found
  --/< Not currently supported in clustered mode
  --/< No message found
  --/< Expected an empty request payload
  --/< JetStream not enabled for account
  --/< Peer not a member
  --/< General RAFT error
  --/< JetStream unable to subscribe to restore snapshot
  --/< Sequence not found
  --/< Server is not a member of the cluster
  --/< General source consumer setup failure
  --/< Stream source must have max message size >= target
  --/< Insufficient storage resources available
  --/< Generic stream assignment error
  --/< Generic stream creation error
  --/< General stream deletion error
  --/< General stream failure
  --/< Stream configuration validation error
  --/< General stream limits exceeded error
  --/< Message size exceeds maximum allowed
  --/< Mirror configuration can not be updated
  --/< Stream name in subject does not match request
  --/< Generic message deletion failure error
  --/< Stream name already in use
  --/< Stream not found
  --/< Expected stream does not match
  --/< Replicas configuration can not be updated
  --/< Restore failed
  --/< Expected stream sequence does not match
  --/< Snapshot failed
  --/< Subjects overlap with an existing stream
  --/< Generic template creation failed
  --/< Generic stream template deletion failed error
  --/< Template not found
  --/< Generic stream update error
  --/< Wrong last msg ID
  --/< Wrong last sequence
  --/< JetStream unable to open temp storage for restore
  --/< Template name in subject does not match request
  --/< Replicas > 1 not supported in non-clustered mode
  --/< Peer remap failed
  --/< JetStream not enabled
  --/< Generic error when storing a message failed
  --/< Consumer config required
  --/< Consumer deliver subject has wildcards
  --/< Consumer in push mode can not set max waiting
  --/< Consumer deliver subject forms a cycle
  --/< Consumer requires ack policy for max ack pending
  --/< Consumer idle heartbeat needs to be >= 100ms
  --/< Consumer in pull mode requires explicit ack policy
  --/< Consumer in pull mode requires a durable name
  --/< Consumer in pull mode can not have rate limit set
  --/< Consumer max waiting needs to be positive
  --/< Consumer idle heartbeat requires a push based consumer
  --/< Consumer flow control requires a push based consumer
  --/< Consumer direct requires a push based consumer
  --/< Consumer direct requires an ephemeral consumer
  --/< Consumer direct on a mapped consumer
  --/< Consumer filter subject is not a valid subset of the interest subjects
  --/< Generic delivery policy error
  --/< Failed to parse consumer sampling configuration
  --/< Stream not valid
  --/< Workqueue stream requires explicit ack
  --/< Multiple non-filtered consumers not allowed on workqueue stream
  --/< Filtered consumer not unique on workqueue stream
  --/< Consumer must be deliver all on workqueue stream
  --/< Consumer name is too long
  --/< Durable name can not contain '.', '*', '>'
  --/< Error creating store for consumer
  --/< Consumer already exists and is still active
  --/< Consumer replacement durable config not the same
  --/< Consumer description is too long
  --/< Consumer with flow control also needs heartbeats
  --/< Invalid operation on sealed stream
  --/< Generic stream purge failure
  --/< Generic stream rollup failure
  --/< Invalid push consumer deliver subject
  --/< Account requires a stream config to have max bytes set
  --/< Consumer max request batch needs to be > 0
  --/< Consumer max request expires needs to be > 1ms
  --/< Max deliver is required to be > length of backoff values
  --/< Subject details would exceed maximum allowed
  --/< Stream is offline
  --/< Consumer is offline
  --/< No JetStream default or applicable tiered limit present
  --/< Consumer max ack pending exceeds system limit
  --/< Stream max bytes exceeds account limit max stream bytes
  --/< Cannot move and scale a stream in a single update
  --/< Stream move already in progress
  --/< Consumer max request batch exceeds server limit
  --/< Consumer config replica count exceeds parent stream
  --/< Consumer name can not contain path separators
  --/< Stream name can not contain path separators
  --/< Stream move not in progress
  --/< Stream name already in use, cannot restore
  --/< Consumer create request did not match filtered subject from create subject
  --/< Consumer Durable and Name have to be equal if both are provided
  --/< Replicas count cannot be negative
  --/< Consumer config replicas must match interest retention stream's replicas
  --/< Consumer metadata exceeds maximum size
  --/< Consumer cannot have both FilterSubject and FilterSubjects specified
  --/< Consumer with multiple subject filters cannot use subject based API
  --/< Consumer subject filters cannot overlap
  --/< Consumer filter in FilterSubjects cannot be empty
  --/< Source stream, filter and transform (plus external if present) must form a unique combination
  --/< Sourced stream name is invalid
  --/< Mirrored stream name is invalid
  --/< Source with multiple subject transforms cannot also have a single subject filter
  --/< Source transform source error
  --/< Source transform error
  --/< Source subject filters cannot overlap
  --/< Action CREATE is used for a existing consumer with a different config
  --/< Action UPDATE is used for a non-existing consumer
  --/< Mirror with multiple subject transforms cannot also have a single subject filter
  --/< Mirror transform source error
  --/< Mirror subject filters cannot overlap
  --/< Consumer inactive threshold exceeds system limit
  --/< Mirror transform error
  --/< Stream transform source error
  --/< Stream transform destination error
  --/< Pedantic mode error
  --/< Duplicate message id is in process
  --/< Setting PriorityPolicy requires at least one PriorityGroup to be set
  --/< Provided priority group does not exist for this consumer"
  --/< Group name cannot be an empty string
  --/< Valid priority group name must match A-Z, a-z, 0-9, -_/=)+ and may not exceed 16 characters
  --/< Expected last sequence per subject temporarily unavailable
  --/< Wrong last sequence
  --/< Invalid per-message TTL
  --/< Per-message TTL is disabled
  --/< Too many requests
  --/< Batch publish not enabled on stream
  --/< Batch publish is incomplete and was abandoned
  --/< Batch publish ID is invalid (exceeds 64 characters)
  --/< Batch publish sequence is missing
  --/< Batch publish sequence exceeds server limit (default 1000)
  --/< Batch publish unsupported header used (Nats-Expected-Last-Msg-Id)
  -- Copyright 2015-2025 The NATS Authors
   subtype jsErrCode is unsigned;
   jsErrCode_JSAccountResourcesExceededErr : constant jsErrCode := 10002;
   jsErrCode_JSBadRequestErr : constant jsErrCode := 10003;
   jsErrCode_JSClusterIncompleteErr : constant jsErrCode := 10004;
   jsErrCode_JSClusterNoPeersErr : constant jsErrCode := 10005;
   jsErrCode_JSClusterNotActiveErr : constant jsErrCode := 10006;
   jsErrCode_JSClusterNotAssignedErr : constant jsErrCode := 10007;
   jsErrCode_JSClusterNotAvailErr : constant jsErrCode := 10008;
   jsErrCode_JSClusterNotLeaderErr : constant jsErrCode := 10009;
   jsErrCode_JSClusterRequiredErr : constant jsErrCode := 10010;
   jsErrCode_JSClusterTagsErr : constant jsErrCode := 10011;
   jsErrCode_JSConsumerCreateErr : constant jsErrCode := 10012;
   jsErrCode_JSConsumerNameExistErr : constant jsErrCode := 10013;
   jsErrCode_JSConsumerNotFoundErr : constant jsErrCode := 10014;
   jsErrCode_JSSnapshotDeliverSubjectInvalidErr : constant jsErrCode := 10015;
   jsErrCode_JSConsumerDurableNameNotInSubjectErr : constant jsErrCode := 10016;
   jsErrCode_JSConsumerDurableNameNotMatchSubjectErr : constant jsErrCode := 10017;
   jsErrCode_JSConsumerDurableNameNotSetErr : constant jsErrCode := 10018;
   jsErrCode_JSConsumerEphemeralWithDurableInSubjectErr : constant jsErrCode := 10019;
   jsErrCode_JSConsumerEphemeralWithDurableNameErr : constant jsErrCode := 10020;
   jsErrCode_JSStreamExternalApiOverlapErr : constant jsErrCode := 10021;
   jsErrCode_JSStreamExternalDelPrefixOverlapsErr : constant jsErrCode := 10022;
   jsErrCode_JSInsufficientResourcesErr : constant jsErrCode := 10023;
   jsErrCode_JSStreamInvalidExternalDeliverySubjErr : constant jsErrCode := 10024;
   jsErrCode_JSInvalidJSONErr : constant jsErrCode := 10025;
   jsErrCode_JSMaximumConsumersLimitErr : constant jsErrCode := 10026;
   jsErrCode_JSMaximumStreamsLimitErr : constant jsErrCode := 10027;
   jsErrCode_JSMemoryResourcesExceededErr : constant jsErrCode := 10028;
   jsErrCode_JSMirrorConsumerSetupFailedErr : constant jsErrCode := 10029;
   jsErrCode_JSMirrorMaxMessageSizeTooBigErr : constant jsErrCode := 10030;
   jsErrCode_JSMirrorWithSourcesErr : constant jsErrCode := 10031;
   jsErrCode_JSMirrorWithStartSeqAndTimeErr : constant jsErrCode := 10032;
   jsErrCode_JSMirrorWithSubjectFiltersErr : constant jsErrCode := 10033;
   jsErrCode_JSMirrorWithSubjectsErr : constant jsErrCode := 10034;
   jsErrCode_JSNoAccountErr : constant jsErrCode := 10035;
   jsErrCode_JSClusterUnSupportFeatureErr : constant jsErrCode := 10036;
   jsErrCode_JSNoMessageFoundErr : constant jsErrCode := 10037;
   jsErrCode_JSNotEmptyRequestErr : constant jsErrCode := 10038;
   jsErrCode_JSNotEnabledForAccountErr : constant jsErrCode := 10039;
   jsErrCode_JSClusterPeerNotMemberErr : constant jsErrCode := 10040;
   jsErrCode_JSRaftGeneralErr : constant jsErrCode := 10041;
   jsErrCode_JSRestoreSubscribeFailedErr : constant jsErrCode := 10042;
   jsErrCode_JSSequenceNotFoundErr : constant jsErrCode := 10043;
   jsErrCode_JSClusterServerNotMemberErr : constant jsErrCode := 10044;
   jsErrCode_JSSourceConsumerSetupFailedErr : constant jsErrCode := 10045;
   jsErrCode_JSSourceMaxMessageSizeTooBigErr : constant jsErrCode := 10046;
   jsErrCode_JSStorageResourcesExceededErr : constant jsErrCode := 10047;
   jsErrCode_JSStreamAssignmentErr : constant jsErrCode := 10048;
   jsErrCode_JSStreamCreateErr : constant jsErrCode := 10049;
   jsErrCode_JSStreamDeleteErr : constant jsErrCode := 10050;
   jsErrCode_JSStreamGeneralError : constant jsErrCode := 10051;
   jsErrCode_JSStreamInvalidConfig : constant jsErrCode := 10052;
   jsErrCode_JSStreamLimitsErr : constant jsErrCode := 10053;
   jsErrCode_JSStreamMessageExceedsMaximumErr : constant jsErrCode := 10054;
   jsErrCode_JSStreamMirrorNotUpdatableErr : constant jsErrCode := 10055;
   jsErrCode_JSStreamMismatchErr : constant jsErrCode := 10056;
   jsErrCode_JSStreamMsgDeleteFailed : constant jsErrCode := 10057;
   jsErrCode_JSStreamNameExistErr : constant jsErrCode := 10058;
   jsErrCode_JSStreamNotFoundErr : constant jsErrCode := 10059;
   jsErrCode_JSStreamNotMatchErr : constant jsErrCode := 10060;
   jsErrCode_JSStreamReplicasNotUpdatableErr : constant jsErrCode := 10061;
   jsErrCode_JSStreamRestoreErr : constant jsErrCode := 10062;
   jsErrCode_JSStreamSequenceNotMatchErr : constant jsErrCode := 10063;
   jsErrCode_JSStreamSnapshotErr : constant jsErrCode := 10064;
   jsErrCode_JSStreamSubjectOverlapErr : constant jsErrCode := 10065;
   jsErrCode_JSStreamTemplateCreateErr : constant jsErrCode := 10066;
   jsErrCode_JSStreamTemplateDeleteErr : constant jsErrCode := 10067;
   jsErrCode_JSStreamTemplateNotFoundErr : constant jsErrCode := 10068;
   jsErrCode_JSStreamUpdateErr : constant jsErrCode := 10069;
   jsErrCode_JSStreamWrongLastMsgIDErr : constant jsErrCode := 10070;
   jsErrCode_JSStreamWrongLastSequenceErr : constant jsErrCode := 10071;
   jsErrCode_JSTempStorageFailedErr : constant jsErrCode := 10072;
   jsErrCode_JSTemplateNameNotMatchSubjectErr : constant jsErrCode := 10073;
   jsErrCode_JSStreamReplicasNotSupportedErr : constant jsErrCode := 10074;
   jsErrCode_JSPeerRemapErr : constant jsErrCode := 10075;
   jsErrCode_JSNotEnabledErr : constant jsErrCode := 10076;
   jsErrCode_JSStreamStoreFailedErr : constant jsErrCode := 10077;
   jsErrCode_JSConsumerConfigRequiredErr : constant jsErrCode := 10078;
   jsErrCode_JSConsumerDeliverToWildcardsErr : constant jsErrCode := 10079;
   jsErrCode_JSConsumerPushMaxWaitingErr : constant jsErrCode := 10080;
   jsErrCode_JSConsumerDeliverCycleErr : constant jsErrCode := 10081;
   jsErrCode_JSConsumerMaxPendingAckPolicyRequiredErr : constant jsErrCode := 10082;
   jsErrCode_JSConsumerSmallHeartbeatErr : constant jsErrCode := 10083;
   jsErrCode_JSConsumerPullRequiresAckErr : constant jsErrCode := 10084;
   jsErrCode_JSConsumerPullNotDurableErr : constant jsErrCode := 10085;
   jsErrCode_JSConsumerPullWithRateLimitErr : constant jsErrCode := 10086;
   jsErrCode_JSConsumerMaxWaitingNegativeErr : constant jsErrCode := 10087;
   jsErrCode_JSConsumerHBRequiresPushErr : constant jsErrCode := 10088;
   jsErrCode_JSConsumerFCRequiresPushErr : constant jsErrCode := 10089;
   jsErrCode_JSConsumerDirectRequiresPushErr : constant jsErrCode := 10090;
   jsErrCode_JSConsumerDirectRequiresEphemeralErr : constant jsErrCode := 10091;
   jsErrCode_JSConsumerOnMappedErr : constant jsErrCode := 10092;
   jsErrCode_JSConsumerFilterNotSubsetErr : constant jsErrCode := 10093;
   jsErrCode_JSConsumerInvalidPolicyErr : constant jsErrCode := 10094;
   jsErrCode_JSConsumerInvalidSamplingErr : constant jsErrCode := 10095;
   jsErrCode_JSStreamInvalidErr : constant jsErrCode := 10096;
   jsErrCode_JSConsumerWQRequiresExplicitAckErr : constant jsErrCode := 10098;
   jsErrCode_JSConsumerWQMultipleUnfilteredErr : constant jsErrCode := 10099;
   jsErrCode_JSConsumerWQConsumerNotUniqueErr : constant jsErrCode := 10100;
   jsErrCode_JSConsumerWQConsumerNotDeliverAllErr : constant jsErrCode := 10101;
   jsErrCode_JSConsumerNameTooLongErr : constant jsErrCode := 10102;
   jsErrCode_JSConsumerBadDurableNameErr : constant jsErrCode := 10103;
   jsErrCode_JSConsumerStoreFailedErr : constant jsErrCode := 10104;
   jsErrCode_JSConsumerExistingActiveErr : constant jsErrCode := 10105;
   jsErrCode_JSConsumerReplacementWithDifferentNameErr : constant jsErrCode := 10106;
   jsErrCode_JSConsumerDescriptionTooLongErr : constant jsErrCode := 10107;
   jsErrCode_JSConsumerWithFlowControlNeedsHeartbeatsErr : constant jsErrCode := 10108;
   jsErrCode_JSStreamSealedErr : constant jsErrCode := 10109;
   jsErrCode_JSStreamPurgeFailedErr : constant jsErrCode := 10110;
   jsErrCode_JSStreamRollupFailedErr : constant jsErrCode := 10111;
   jsErrCode_JSConsumerInvalidDeliverSubjectErr : constant jsErrCode := 10112;
   jsErrCode_JSStreamMaxBytesRequiredErr : constant jsErrCode := 10113;
   jsErrCode_JSConsumerMaxRequestBatchNegativeErr : constant jsErrCode := 10114;
   jsErrCode_JSConsumerMaxRequestExpiresToSmallErr : constant jsErrCode := 10115;
   jsErrCode_JSConsumerMaxDeliverBackoffErr : constant jsErrCode := 10116;
   jsErrCode_JSStreamInfoMaxSubjectsErr : constant jsErrCode := 10117;
   jsErrCode_JSStreamOfflineErr : constant jsErrCode := 10118;
   jsErrCode_JSConsumerOfflineErr : constant jsErrCode := 10119;
   jsErrCode_JSNoLimitsErr : constant jsErrCode := 10120;
   jsErrCode_JSConsumerMaxPendingAckExcessErr : constant jsErrCode := 10121;
   jsErrCode_JSStreamMaxStreamBytesExceededErr : constant jsErrCode := 10122;
   jsErrCode_JSStreamMoveAndScaleErr : constant jsErrCode := 10123;
   jsErrCode_JSStreamMoveInProgressErr : constant jsErrCode := 10124;
   jsErrCode_JSConsumerMaxRequestBatchExceededErr : constant jsErrCode := 10125;
   jsErrCode_JSConsumerReplicasExceedsStreamErr : constant jsErrCode := 10126;
   jsErrCode_JSConsumerNameContainsPathSeparatorsErr : constant jsErrCode := 10127;
   jsErrCode_JSStreamNameContainsPathSeparatorsErr : constant jsErrCode := 10128;
   jsErrCode_JSStreamMoveNotInProgressErr : constant jsErrCode := 10129;
   jsErrCode_JSStreamNameExistRestoreFailedErr : constant jsErrCode := 10130;
   jsErrCode_JSConsumerCreateFilterSubjectMismatchErr : constant jsErrCode := 10131;
   jsErrCode_JSConsumerCreateDurableAndNameMismatchErr : constant jsErrCode := 10132;
   jsErrCode_JSReplicasCountCannotBeNegativeErr : constant jsErrCode := 10133;
   jsErrCode_JSConsumerReplicasShouldMatchStreamErr : constant jsErrCode := 10134;
   jsErrCode_JSConsumerMetadataLengthErr : constant jsErrCode := 10135;
   jsErrCode_JSConsumerDuplicateFilterSubjectsErr : constant jsErrCode := 10136;
   jsErrCode_JSConsumerMultipleFiltersNotAllowedErr : constant jsErrCode := 10137;
   jsErrCode_JSConsumerOverlappingSubjectFiltersErr : constant jsErrCode := 10138;
   jsErrCode_JSConsumerEmptyFilterErr : constant jsErrCode := 10139;
   jsErrCode_JSSourceDuplicateDetectedErr : constant jsErrCode := 10140;
   jsErrCode_JSSourceInvalidStreamNameErr : constant jsErrCode := 10141;
   jsErrCode_JSMirrorInvalidStreamNameErr : constant jsErrCode := 10142;
   jsErrCode_JSSourceMultipleFiltersNotAllowedErr : constant jsErrCode := 10144;
   jsErrCode_JSSourceInvalidSubjectFilterErr : constant jsErrCode := 10145;
   jsErrCode_JSSourceInvalidTransformDestinationErr : constant jsErrCode := 10146;
   jsErrCode_JSSourceOverlappingSubjectFiltersErr : constant jsErrCode := 10147;
   jsErrCode_JSConsumerAlreadyExistsErr : constant jsErrCode := 10148;
   jsErrCode_JSConsumerDoesNotExistErr : constant jsErrCode := 10149;
   jsErrCode_JSMirrorMultipleFiltersNotAllowedErr : constant jsErrCode := 10150;
   jsErrCode_JSMirrorInvalidSubjectFilterErr : constant jsErrCode := 10151;
   jsErrCode_JSMirrorOverlappingSubjectFiltersErr : constant jsErrCode := 10152;
   jsErrCode_JSConsumerInactiveThresholdExcessErr : constant jsErrCode := 10153;
   jsErrCode_JSMirrorInvalidTransformDestinationErr : constant jsErrCode := 10154;
   jsErrCode_JSStreamTransformInvalidSourceErr : constant jsErrCode := 10155;
   jsErrCode_JSStreamTransformInvalidDestinationErr : constant jsErrCode := 10156;
   jsErrCode_JSPedanticErr : constant jsErrCode := 10157;
   jsErrCode_JSStreamDuplicateMessageConflictErr : constant jsErrCode := 10158;
   jsErrCode_JSConsumerPriorityPolicyWithoutGroupErr : constant jsErrCode := 10159;
   jsErrCode_JSConsumerInvalidPriorityGroupErr : constant jsErrCode := 10160;
   jsErrCode_JSConsumerEmptyGroupNameErr : constant jsErrCode := 10161;
   jsErrCode_JSConsumerInvalidGroupNameErr : constant jsErrCode := 10162;
   jsErrCode_JSStreamExpectedLastSeqPerSubjectNotReadyErr : constant jsErrCode := 10163;
   jsErrCode_JSStreamWrongLastSequenceConstantErr : constant jsErrCode := 10164;
   jsErrCode_JSMessageTTLInvalidErr : constant jsErrCode := 10165;
   jsErrCode_JSMessageTTLDisabledErr : constant jsErrCode := 10166;
   jsErrCode_JSStreamTooManyRequestsErr : constant jsErrCode := 10167;
   jsErrCode_JSBatchPublishNotEnabledErr : constant jsErrCode := 10174;
   jsErrCode_JSBatchPublishIncompleteErr : constant jsErrCode := 10176;
   jsErrCode_JSBatchPublishInvalidIDErr : constant jsErrCode := 10179;
   jsErrCode_JSBatchPublishSequenceMissingErr : constant jsErrCode := 10175;
   jsErrCode_JSBatchPublishSequenceExceedsLimitErr : constant jsErrCode := 10199;
   jsErrCode_JSBatchPublishUnsupportedHeaderErr : constant jsErrCode := 10177;
   jsErrCode_JSBatchPublishDuplicateMessageIDErr : constant jsErrCode := 10201;  -- nats/status.h:320

end NATS.Low_Level.nats_status_h;

pragma Style_Checks (On);
pragma Warnings (On, "-gnatwu");
