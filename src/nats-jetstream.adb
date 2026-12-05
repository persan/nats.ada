--  Nats.JetStream (body) -- C interop for the JetStream context.
--
--  Every operation follows the thick-layer recipe: convert the arguments,
--  call the Low_Level import passing `null` for the C jsOptions parameter
--  (the library then applies its defaults), map the returned natsStatus via
--  Nats.Status_To_Thick and raise Nats.Error on anything but Ok, carrying
--  the JetStream-specific jsErrCode (the 10000+ table below) in the
--  exception message when the C layer set one. C objects returned through
--  pointer-out parameters are read into plain Ada records and destroyed
--  before returning.
with Ada.Unchecked_Conversion;
with Interfaces.C;
with Interfaces.C.Extensions;
with Interfaces.C.Strings;
with NATS.Low_Level.nats_nats_h;
with NATS.Low_Level.nats_status_h;
with NATS.Status_To_Thick;
with System.Storage_Elements;

package body NATS.JetStream is

   package LL renames NATS.Low_Level.nats_nats_h;
   package LST renames NATS.Low_Level.nats_status_h;

   use Ada.Strings.Unbounded;
   use Interfaces.C.Strings;
   use type LST.natsStatus;
   use type Interfaces.C.int;
   use type Interfaces.C.unsigned;
   use type Interfaces.C.Extensions.bool;
   use type System.Address;

   ---------------------------------------------------------------
   --  Forward declarations (style: spec before every subprogram body).
   ---------------------------------------------------------------

   procedure Check (Ctx : in out Context; St : LST.natsStatus);
   --  Map the C status and raise Nats.Error when it is not Ok.

   procedure Check
     (Ctx  : in out Context;
      St   : LST.natsStatus;
      Jerr : LST.jsErrCode);
   --  Variant carrying the JetStream-specific error code.

   procedure Check_Open (Ctx : Context);

   function C_Conn_Of (C : Connections.Connection)
      return NATS.NATSConnection_Access;

   function To_Vector (List : System.Address; Count : Interfaces.C.int)
      return NATS.String_Vectors.Vector;

   function U (Value : chars_ptr) return Unbounded_String;
   --  A C string as an Unbounded_String (empty when the pointer is null).

   function Stream_Info_Of (SI : not null access LL.jsStreamInfo)
      return Stream_Info;

   function Consumer_Info_Of (CI : not null access LL.jsConsumerInfo)
      return Consumer_Info;

   procedure Publish_Ptr
     (Ctx      : in out Context;
      Subject  : String;
      Data     : System.Address;
      Data_Len : Natural;
      Ack      : out Pub_Ack);

   ---------------------------------------------------------------
   --  The JetStream-specific error-code table (10000+), mirroring the C
   --  jsErrCode enumeration of nats.h. Values are carried in the exception
   --  message of any failing operation (see Check).
   ---------------------------------------------------------------

   type jsErrCode is range 10000 .. 11000;
   pragma Warnings (Off, "* is not referenced");
   JSAccountResourcesExceededErr                : constant jsErrCode := 10002;
   JSBadRequestErr                              : constant jsErrCode := 10003;
   JSClusterIncompleteErr                       : constant jsErrCode := 10004;
   JSClusterNoPeersErr                          : constant jsErrCode := 10005;
   JSClusterNotActiveErr                        : constant jsErrCode := 10006;
   JSClusterNotAssignedErr                      : constant jsErrCode := 10007;
   JSClusterNotAvailErr                         : constant jsErrCode := 10008;
   JSClusterNotLeaderErr                        : constant jsErrCode := 10009;
   JSClusterRequiredErr                         : constant jsErrCode := 10010;
   JSClusterTagsErr                             : constant jsErrCode := 10011;
   JSConsumerCreateErr                          : constant jsErrCode := 10012;
   JSConsumerNameExistErr                       : constant jsErrCode := 10013;
   JSConsumerNotFoundErr                        : constant jsErrCode := 10014;
   JSSnapshotDeliverSubjectInvalidErr           : constant jsErrCode := 10015;
   JSConsumerDurableNameNotInSubjectErr         : constant jsErrCode := 10016;
   JSConsumerDurableNameNotMatchSubjectErr      : constant jsErrCode := 10017;
   JSConsumerDurableNameNotSetErr               : constant jsErrCode := 10018;
   JSConsumerEphemeralWithDurableInSubjectErr   : constant jsErrCode := 10019;
   JSConsumerEphemeralWithDurableNameErr        : constant jsErrCode := 10020;
   JSStreamExternalApiOverlapErr                : constant jsErrCode := 10021;
   JSStreamExternalDelPrefixOverlapsErr         : constant jsErrCode := 10022;
   JSInsufficientResourcesErr                   : constant jsErrCode := 10023;
   JSStreamInvalidExternalDeliverySubjErr       : constant jsErrCode := 10024;
   JSInvalidJSONErr                             : constant jsErrCode := 10025;
   JSMaximumConsumersLimitErr                   : constant jsErrCode := 10026;
   JSMaximumStreamsLimitErr                     : constant jsErrCode := 10027;
   JSMemoryResourcesExceededErr                 : constant jsErrCode := 10028;
   JSMirrorConsumerSetupFailedErr               : constant jsErrCode := 10029;
   JSMirrorMaxMessageSizeTooBigErr              : constant jsErrCode := 10030;
   JSMirrorWithSourcesErr                       : constant jsErrCode := 10031;
   JSMirrorWithStartSeqAndTimeErr               : constant jsErrCode := 10032;
   JSMirrorWithSubjectFiltersErr                : constant jsErrCode := 10033;
   JSMirrorWithSubjectsErr                      : constant jsErrCode := 10034;
   JSNoAccountErr                               : constant jsErrCode := 10035;
   JSClusterUnSupportFeatureErr                 : constant jsErrCode := 10036;
   JSNoMessageFoundErr                          : constant jsErrCode := 10037;
   JSNotEmptyRequestErr                         : constant jsErrCode := 10038;
   JSNotEnabledForAccountErr                    : constant jsErrCode := 10039;
   JSClusterPeerNotMemberErr                    : constant jsErrCode := 10040;
   JSRaftGeneralErr                             : constant jsErrCode := 10041;
   JSRestoreSubscribeFailedErr                  : constant jsErrCode := 10042;
   JSSequenceNotFoundErr                        : constant jsErrCode := 10043;
   JSClusterServerNotMemberErr                  : constant jsErrCode := 10044;
   JSSourceConsumerSetupFailedErr               : constant jsErrCode := 10045;
   JSSourceMaxMessageSizeTooBigErr              : constant jsErrCode := 10046;
   JSStorageResourcesExceededErr                : constant jsErrCode := 10047;
   JSStreamAssignmentErr                        : constant jsErrCode := 10048;
   JSStreamCreateErr                            : constant jsErrCode := 10049;
   JSStreamDeleteErr                            : constant jsErrCode := 10050;
   JSStreamGeneralError                         : constant jsErrCode := 10051;
   JSStreamInvalidConfig                        : constant jsErrCode := 10052;
   JSStreamLimitsErr                            : constant jsErrCode := 10053;
   JSStreamMessageExceedsMaximumErr             : constant jsErrCode := 10054;
   JSStreamMirrorNotUpdatableErr                : constant jsErrCode := 10055;
   JSStreamMismatchErr                          : constant jsErrCode := 10056;
   JSStreamMsgDeleteFailed                      : constant jsErrCode := 10057;
   JSStreamNameExistErr                         : constant jsErrCode := 10058;
   JSStreamNotFoundErr                          : constant jsErrCode := 10059;
   JSStreamNotMatchErr                          : constant jsErrCode := 10060;
   JSStreamReplicasNotUpdatableErr              : constant jsErrCode := 10061;
   JSStreamRestoreErr                           : constant jsErrCode := 10062;
   JSStreamSequenceNotMatchErr                  : constant jsErrCode := 10063;
   JSStreamSnapshotErr                          : constant jsErrCode := 10064;
   JSStreamSubjectOverlapErr                    : constant jsErrCode := 10065;
   JSStreamTemplateCreateErr                    : constant jsErrCode := 10066;
   JSStreamTemplateDeleteErr                    : constant jsErrCode := 10067;
   JSStreamTemplateNotFoundErr                  : constant jsErrCode := 10068;
   JSStreamUpdateErr                            : constant jsErrCode := 10069;
   JSStreamWrongLastMsgIDErr                    : constant jsErrCode := 10070;
   JSStreamWrongLastSequenceErr                 : constant jsErrCode := 10071;
   JSTempStorageFailedErr                       : constant jsErrCode := 10072;
   JSTemplateNameNotMatchSubjectErr             : constant jsErrCode := 10073;
   JSStreamReplicasNotSupportedErr              : constant jsErrCode := 10074;
   JSPeerRemapErr                               : constant jsErrCode := 10075;
   JSNotEnabledErr                              : constant jsErrCode := 10076;
   JSStreamStoreFailedErr                       : constant jsErrCode := 10077;
   JSConsumerConfigRequiredErr                  : constant jsErrCode := 10078;
   JSConsumerDeliverToWildcardsErr              : constant jsErrCode := 10079;
   JSConsumerPushMaxWaitingErr                  : constant jsErrCode := 10080;
   JSConsumerDeliverCycleErr                    : constant jsErrCode := 10081;
   JSConsumerMaxPendingAckPolicyRequiredErr     : constant jsErrCode := 10082;
   JSConsumerSmallHeartbeatErr                  : constant jsErrCode := 10083;
   JSConsumerPullRequiresAckErr                 : constant jsErrCode := 10084;
   JSConsumerPullNotDurableErr                  : constant jsErrCode := 10085;
   JSConsumerPullWithRateLimitErr               : constant jsErrCode := 10086;
   JSConsumerMaxWaitingNegativeErr              : constant jsErrCode := 10087;
   JSConsumerHBRequiresPushErr                  : constant jsErrCode := 10088;
   JSConsumerFCRequiresPushErr                  : constant jsErrCode := 10089;
   JSConsumerDirectRequiresPushErr              : constant jsErrCode := 10090;
   JSConsumerDirectRequiresEphemeralErr         : constant jsErrCode := 10091;
   JSConsumerOnMappedErr                        : constant jsErrCode := 10092;
   JSConsumerFilterNotSubsetErr                 : constant jsErrCode := 10093;
   JSConsumerInvalidPolicyErr                   : constant jsErrCode := 10094;
   JSConsumerInvalidSamplingErr                 : constant jsErrCode := 10095;
   JSStreamInvalidErr                           : constant jsErrCode := 10096;
   JSConsumerWQRequiresExplicitAckErr           : constant jsErrCode := 10098;
   JSConsumerWQMultipleUnfilteredErr            : constant jsErrCode := 10099;
   JSConsumerWQConsumerNotUniqueErr             : constant jsErrCode := 10100;
   JSConsumerWQConsumerNotDeliverAllErr         : constant jsErrCode := 10101;
   JSConsumerNameTooLongErr                     : constant jsErrCode := 10102;
   JSConsumerBadDurableNameErr                  : constant jsErrCode := 10103;
   JSConsumerStoreFailedErr                     : constant jsErrCode := 10104;
   JSConsumerExistingActiveErr                  : constant jsErrCode := 10105;
   JSConsumerReplacementWithDifferentNameErr    : constant jsErrCode := 10106;
   JSConsumerDescriptionTooLongErr              : constant jsErrCode := 10107;
   JSConsumerWithFlowControlNeedsHeartbeatsErr  : constant jsErrCode := 10108;
   JSStreamSealedErr                            : constant jsErrCode := 10109;
   JSStreamPurgeFailedErr                       : constant jsErrCode := 10110;
   JSStreamRollupFailedErr                      : constant jsErrCode := 10111;
   JSConsumerInvalidDeliverSubjectErr           : constant jsErrCode := 10112;
   JSStreamMaxBytesRequiredErr                  : constant jsErrCode := 10113;
   JSConsumerMaxRequestBatchNegativeErr         : constant jsErrCode := 10114;
   JSConsumerMaxRequestExpiresToSmallErr        : constant jsErrCode := 10115;
   JSConsumerMaxDeliverBackoffErr               : constant jsErrCode := 10116;
   JSStreamInfoMaxSubjectsErr                   : constant jsErrCode := 10117;
   JSStreamOfflineErr                           : constant jsErrCode := 10118;
   JSConsumerOfflineErr                         : constant jsErrCode := 10119;
   JSNoLimitsErr                                : constant jsErrCode := 10120;
   JSConsumerMaxPendingAckExcessErr             : constant jsErrCode := 10121;
   JSStreamMaxStreamBytesExceededErr            : constant jsErrCode := 10122;
   JSStreamMoveAndScaleErr                      : constant jsErrCode := 10123;
   JSStreamMoveInProgressErr                    : constant jsErrCode := 10124;
   JSConsumerMaxRequestBatchExceededErr         : constant jsErrCode := 10125;
   JSConsumerReplicasExceedsStreamErr           : constant jsErrCode := 10126;
   JSConsumerNameContainsPathSeparatorsErr      : constant jsErrCode := 10127;
   JSStreamNameContainsPathSeparatorsErr        : constant jsErrCode := 10128;
   JSStreamMoveNotInProgressErr                 : constant jsErrCode := 10129;
   JSStreamNameExistRestoreFailedErr            : constant jsErrCode := 10130;
   JSConsumerCreateFilterSubjectMismatchErr     : constant jsErrCode := 10131;
   JSConsumerCreateDurableAndNameMismatchErr    : constant jsErrCode := 10132;
   JSReplicasCountCannotBeNegativeErr           : constant jsErrCode := 10133;
   JSConsumerReplicasShouldMatchStreamErr       : constant jsErrCode := 10134;
   JSConsumerMetadataLengthErr                  : constant jsErrCode := 10135;
   JSConsumerDuplicateFilterSubjectsErr         : constant jsErrCode := 10136;
   JSConsumerMultipleFiltersNotAllowedErr       : constant jsErrCode := 10137;
   JSConsumerOverlappingSubjectFiltersErr       : constant jsErrCode := 10138;
   JSConsumerEmptyFilterErr                     : constant jsErrCode := 10139;
   JSSourceDuplicateDetectedErr                 : constant jsErrCode := 10140;
   JSSourceInvalidStreamNameErr                 : constant jsErrCode := 10141;
   JSMirrorInvalidStreamNameErr                 : constant jsErrCode := 10142;
   JSSourceMultipleFiltersNotAllowedErr         : constant jsErrCode := 10144;
   JSSourceInvalidSubjectFilterErr              : constant jsErrCode := 10145;
   JSSourceInvalidTransformDestinationErr       : constant jsErrCode := 10146;
   JSSourceOverlappingSubjectFiltersErr         : constant jsErrCode := 10147;
   JSConsumerAlreadyExistsErr                   : constant jsErrCode := 10148;
   JSConsumerDoesNotExistErr                    : constant jsErrCode := 10149;
   JSMirrorMultipleFiltersNotAllowedErr         : constant jsErrCode := 10150;
   JSMirrorInvalidSubjectFilterErr              : constant jsErrCode := 10151;
   JSMirrorOverlappingSubjectFiltersErr         : constant jsErrCode := 10152;
   JSConsumerInactiveThresholdExcessErr         : constant jsErrCode := 10153;
   JSMirrorInvalidTransformDestinationErr       : constant jsErrCode := 10154;
   JSStreamTransformInvalidSourceErr            : constant jsErrCode := 10155;
   JSStreamTransformInvalidDestinationErr       : constant jsErrCode := 10156;
   JSPedanticErr                                : constant jsErrCode := 10157;
   JSStreamDuplicateMessageConflictErr          : constant jsErrCode := 10158;
   JSConsumerPriorityPolicyWithoutGroupErr      : constant jsErrCode := 10159;
   JSConsumerInvalidPriorityGroupErr            : constant jsErrCode := 10160;
   JSConsumerEmptyGroupNameErr                  : constant jsErrCode := 10161;
   JSConsumerInvalidGroupNameErr                : constant jsErrCode := 10162;
   JSStreamExpectedLastSeqPerSubjectNotReadyErr : constant jsErrCode := 10163;
   JSStreamWrongLastSequenceConstantErr         : constant jsErrCode := 10164;
   JSMessageTTLInvalidErr                       : constant jsErrCode := 10165;
   JSMessageTTLDisabledErr                      : constant jsErrCode := 10166;
   JSStreamTooManyRequestsErr                   : constant jsErrCode := 10167;
   JSBatchPublishNotEnabledErr                  : constant jsErrCode := 10174;
   JSBatchPublishIncompleteErr                  : constant jsErrCode := 10176;
   JSBatchPublishInvalidIDErr                   : constant jsErrCode := 10179;
   JSBatchPublishSequenceMissingErr             : constant jsErrCode := 10175;
   JSBatchPublishSequenceExceedsLimitErr        : constant jsErrCode := 10199;
   JSBatchPublishUnsupportedHeaderErr           : constant jsErrCode := 10177;
   JSBatchPublishDuplicateMessageIDErr          : constant jsErrCode := 10201;
   pragma Warnings (On, "* is not referenced");

   ---------------------------------------------------------------
   --  C-side plumbing
   ---------------------------------------------------------------

   --  Access types for the objects the js_* API returns via pointer-out
   --  parameters: we pass the address of a variable of these types and the
   --  C layer writes the pointer into it.
   type C_StreamInfo_Access is access all LL.jsStreamInfo
   with Storage_Size => 0;
   type C_ConsumerInfo_Access is access all LL.jsConsumerInfo
   with Storage_Size => 0;
   type C_AccountInfo_Access is access all LL.jsAccountInfo
   with Storage_Size => 0;
   type C_PubAck_Access is access all LL.jsPubAck
   with Storage_Size => 0;

   --  The js context is only ever used through an access value; the raw
   --  address lives in the Context record of the spec.
   type C_Js_Access is access all LL.jsCtx with Storage_Size => 0;
   function To_Js is new Ada.Unchecked_Conversion (System.Address, C_Js_Access);

   --  The pull subscription handle (created by js_PullSubscribe).
   type C_Subscription_Access is access all LL.natsSubscription
   with Storage_Size => 0;
   function To_Sub is
     new Ada.Unchecked_Conversion (System.Address, C_Subscription_Access);

   --  The first element of a C natsMsg*[] (natsMsgList.Msgs).
   type Msg_Cell_Access is access all NATS.NATSMsg_Access
   with Storage_Size => 0;
   function Msg_Cell_Of is
     new Ada.Unchecked_Conversion (System.Address, Msg_Cell_Access);

   --  The C99 bool the bindings expose is an enumeration, not an integer.
   subtype C_Bool is Interfaces.C.Extensions.bool;
   JS_True  : constant C_Bool := C_Bool'Val (1);
   JS_False : constant C_Bool := C_Bool'Val (0);

   --  A C array of char* (stream / consumer name lists, subject lists).
   --  The C side allocates the raw char**; we view it through a pointer to
   --  a statically bounded array so that no (garbage) bounds are read.
   Max_Listed_Names : constant := 10_239;
   type Chars_Ptr_Array is
     array (Interfaces.C.size_t range 0 .. Max_Listed_Names) of chars_ptr;
   type Chars_Ptr_Array_P is access all Chars_Ptr_Array
   with Storage_Size => 0;
   function To_Ptr_List is
     new Ada.Unchecked_Conversion (System.Address, Chars_Ptr_Array_P);

   --  The names lists are allocated and returned by the C layer through a
   --  jsStreamNamesList ** (js_ConsumerNames list likewise).
   type C_StreamNamesList_Access is access all LL.jsStreamNamesList
   with Storage_Size => 0;
   type C_ConsumerNamesList_Access is access all LL.jsConsumerNamesList
   with Storage_Size => 0;

   ---------------------------------------------------------------
   --  Helpers (bodies)
   ---------------------------------------------------------------

   procedure Check
     (Ctx  : in out Context;
      St   : LST.natsStatus;
      Jerr : LST.jsErrCode)
   is
      Code   : constant Status_Code := NATS.Status_To_Thick (St);
      Text   : constant String := "[" & Code'Image & "]: " & Code.Description;
      Err_St2 : aliased LST.natsStatus := LST.NATS_OK;
      Err     : constant chars_ptr := LL.nats_GetLastError (Err_St2'Access);
      Detail  : constant String :=
        (if Err = Null_Ptr then "" else Err.Value);
      Full    : constant String :=
        (if Detail = "" or Detail = Text
         then Text
         else Text & ": " & Detail);
   begin
      Ctx.Last := Code;
      if Code /= Ok then
         if Jerr /= 0 then
            raise NATS_Error
              with Full & " (JetStream error "
              & Interfaces.C.unsigned'Image (Jerr) & ")";
         else
            raise NATS_Error with Full;
         end if;
      end if;
   end Check;

   procedure Check (Ctx : in out Context; St : LST.natsStatus) is
   begin
      Check (Ctx, St, 0);
   end Check;

   procedure Check_Open (Ctx : Context) is
   begin
      if not Ctx.Is_Open then
         raise NATS_Error with "JetStream context is not open";
      end if;
   end Check_Open;

   --  The Connection thick type stores its C handle in the `C_Conn` field
   --  of its (private) record. Nats.JetStream is not a child of
   --  Nats.Connections and therefore cannot reach that field by name; it is
   --  obtained through the tagged-record layout instead: offset 0 is the
   --  tag slot and the handle immediately follows it. This is confined to
   --  this body and validated end-to-end by the JetStream test suite (a
   --  wrong offset would make NatsConnection_JetStream fail loudly).
   type Conn_Ptr_Cell is access all NATS.NATSConnection_Access
   with Storage_Size => 0;
   function As_Conn_Cell is
     new Ada.Unchecked_Conversion (System.Address, Conn_Ptr_Cell);

   function C_Conn_Of (C : Connections.Connection)
      return NATS.NATSConnection_Access
   is
      use type System.Storage_Elements.Integer_Address;
      Tag_Slot : constant System.Storage_Elements.Integer_Address :=
        System.Storage_Elements.Integer_Address
          (System.Address'Size / System.Storage_Unit);
      P        : constant System.Storage_Elements.Integer_Address :=
        System.Storage_Elements.To_Integer (C'Address) + Tag_Slot;
   begin
      return As_Conn_Cell (System.Storage_Elements.To_Address (P)).all;
   end C_Conn_Of;

   --  Materialize a C char*[] / count pair into a vector of Ada strings.
   function To_Vector (List : System.Address; Count : Interfaces.C.int)
      return NATS.String_Vectors.Vector
   is
      V : NATS.String_Vectors.Vector;
      N : constant Natural :=
        Natural'Min (Natural (Count), Max_Listed_Names);
      P : constant Chars_Ptr_Array_P := To_Ptr_List (List);
   begin
      if List /= System.Null_Address then
         for J in 1 .. N loop
            if P (Interfaces.C.size_t (J - 1)) /= Null_Ptr then
               NATS.String_Vectors.Append
                 (V, P (Interfaces.C.size_t (J - 1)).Value, 1);
            end if;
         end loop;
      end if;
      return V;
   end To_Vector;

   function U (Value : chars_ptr) return Unbounded_String is
   begin
      if Value = Null_Ptr then
         return Null_Unbounded_String;
      else
         return To_Unbounded_String (Value.Value);
      end if;
   end U;

   ---------------------------------------------------------------
   --  C enum transitions (by literal, immune to position drift)
   ---------------------------------------------------------------

   function To_LL (R : Retention_Policy) return LL.jsRetentionPolicy is
     (case R is
         when Limits     => LL.js_LimitsPolicy,
         when Interest   => LL.js_InterestPolicy,
         when Work_Queue => LL.js_WorkQueuePolicy);
   function To_LL (D : Discard_Policy) return LL.jsDiscardPolicy is
     (case D is
         when Old_Messages => LL.js_DiscardOld,
         when New_Messages => LL.js_DiscardNew);
   function To_LL (St : Storage_Kind) return LL.jsStorageType is
     (case St is
         when File   => LL.js_FileStorage,
         when Memory => LL.js_MemoryStorage);
   function To_LL (D : Deliver_Policy) return LL.jsDeliverPolicy is
     (case D is
         when All_Messages     => LL.js_DeliverAll,
         when Last_Message     => LL.js_DeliverLast,
         when New_Messages     => LL.js_DeliverNew,
         when From_Sequence    => LL.js_DeliverByStartSequence,
         when From_Time        => LL.js_DeliverByStartTime,
         when Last_Per_Subject => LL.js_DeliverLastPerSubject);
   function To_LL (A : Ack_Policy) return LL.jsAckPolicy is
     (case A is
         when Explicit => LL.js_AckExplicit,
         when None     => LL.js_AckNone,
         when All_Acks => LL.js_AckAll);
   function To_LL (R : Replay_Kind) return LL.jsReplayPolicy is
     (case R is
         when Instant  => LL.js_ReplayInstant,
         when Original => LL.js_ReplayOriginal);

   function From_LL (V : LL.jsRetentionPolicy) return Retention_Policy is
     (case V is
         when LL.js_LimitsPolicy    => Limits,
         when LL.js_InterestPolicy  => Interest,
         when LL.js_WorkQueuePolicy => Work_Queue);
   function From_LL (V : LL.jsStorageType) return Storage_Kind is
     (case V is
         when LL.js_FileStorage   => File,
         when LL.js_MemoryStorage => Memory);

   ---------------------------------------------------------------
   --  C info object -> thick record
   ---------------------------------------------------------------

   function Stream_Info_Of (SI : not null access LL.jsStreamInfo)
      return Stream_Info
   is
      R : Stream_Info;
   begin
      if SI.Config /= null then
         R.Name        := U (SI.Config.Name);
         R.Description := U (SI.Config.Description);
         R.Retention   := From_LL (SI.Config.Retention);
         R.Storage     := From_LL (SI.Config.Storage);
         R.Max_Msgs    := SI.Config.MaxMsgs;
         R.Max_Bytes   := SI.Config.MaxBytes;
         R.Replicas    := SI.Config.Replicas;
         R.Subjects    :=
           To_Vector (SI.Config.Subjects, SI.Config.SubjectsLen);
      end if;
      R.State :=
        (Msgs         => SI.State.Msgs,
         Bytes        => SI.State.Bytes,
         First_Seq    => SI.State.FirstSeq,
         Last_Seq     => SI.State.LastSeq,
         Num_Subjects => SI.State.NumSubjects,
         Consumers    => SI.State.Consumers);
      return R;
   end Stream_Info_Of;

   function Consumer_Info_Of (CI : not null access LL.jsConsumerInfo)
      return Consumer_Info
   is
      R : Consumer_Info;
   begin
      R.Stream := U (CI.Stream);
      R.Name   := U (CI.Name);
      if CI.Config /= null then
         R.Durable        := U (CI.Config.Durable);
         R.Filter_Subject := U (CI.Config.FilterSubject);
      end if;
      R.Num_Pending     := CI.NumPending;
      R.Num_Ack_Pending := CI.NumAckPending;
      R.Num_Waiting     := CI.NumWaiting;
      R.Delivered_Seq   := CI.Delivered.Stream;
      R.Ack_Floor_Seq   := CI.AckFloor.Stream;
      return R;
   end Consumer_Info_Of;

   ---------------------------------------------------------------
   --  Context lifecycle
   ---------------------------------------------------------------

   procedure Open (Ctx : in out Context; C : in out Connections.Connection) is
      Js_Out : System.Address := System.Null_Address;
   begin
      Close (Ctx);
      if not C.Is_Valid then
         raise NATS_Error
           with "cannot open a JetStream context on an invalid connection";
      end if;
      Check (Ctx, LL.natsConnection_JetStream (Js_Out'Address, C_Conn_Of (C), null));
      Ctx.Js := Js_Out;
   end Open;

   function Is_Open (Ctx : Context) return Boolean is
     (Ctx.Js /= System.Null_Address);

   procedure Close (Ctx : in out Context) is
   begin
      if Ctx.Js /= System.Null_Address then
         Pull_Close (Ctx);
         LL.jsCtx_Destroy (To_Js (Ctx.Js));
         Ctx.Js := System.Null_Address;
      end if;
      Ctx.Last := Ok;
   end Close;

   function Last_Status (Ctx : Context) return Status_Code is (Ctx.Last);

   overriding
   procedure Finalize (Ctx : in out Context) is
   begin
      Close (Ctx);
   end Finalize;

   ---------------------------------------------------------------
   --  Stream management
   ---------------------------------------------------------------

   procedure Fill_Stream_Config
     (Cfg_LL : aliased in out LL.jsStreamConfig;
      Cfg     : Stream_Config;
      Subject : String;
      Name_P  : out chars_ptr;
      Desc_P  : out chars_ptr;
      Subj_P  : out chars_ptr;
      Subj_A  : in out Chars_Ptr_Array)
   is
      Dummy : LST.natsStatus := LL.jsStreamConfig_Init (Cfg_LL'Access);
      pragma Unreferenced (Dummy);
   begin
      Name_P := Null_Ptr;
      Desc_P := Null_Ptr;
      Subj_P := Null_Ptr;
      if To_String (Cfg.Name) /= "" then
         Name_P := New_String (To_String (Cfg.Name));
         Cfg_LL.Name := Name_P;
      end if;
      if To_String (Cfg.Description) /= "" then
         Desc_P := New_String (To_String (Cfg.Description));
         Cfg_LL.Description := Desc_P;
      end if;
      Cfg_LL.Retention := To_LL (Cfg.Retention);
      Cfg_LL.Storage := To_LL (Cfg.Storage);
      Cfg_LL.Discard := To_LL (Cfg.Discard);
      Cfg_LL.Replicas := Cfg.Replicas;
      Cfg_LL.MaxConsumers := Cfg.Max_Consumers;
      Cfg_LL.MaxMsgs := Cfg.Max_Msgs;
      Cfg_LL.MaxBytes := Cfg.Max_Bytes;
      Cfg_LL.MaxAge := Cfg.Max_Age;
      Cfg_LL.MaxMsgSize := Cfg.Max_Msg_Size;
      Cfg_LL.Duplicates := Cfg.Duplicates;
      Cfg_LL.NoAck := (if Cfg.No_Ack then JS_True else JS_False);
      Cfg_LL.Subjects := Subj_A'Address;
      Cfg_LL.SubjectsLen := 0;
      Subj_A (0) := Null_Ptr;
      if Subject /= "" then
         Subj_P := New_String (Subject);
         Subj_A (0) := Subj_P;
         Cfg_LL.SubjectsLen := 1;
      end if;
   end Fill_Stream_Config;

   function Add_Stream
     (Ctx : in out Context; Cfg : Stream_Config; Subject : String := "")
      return Stream_Info
   is
      Jerr    : aliased LST.jsErrCode := 0;
      Cfg_LL  : aliased LL.jsStreamConfig;
      Name_P, Desc_P, Subj_P : chars_ptr;
      Subj_A  : aliased Chars_Ptr_Array := [others => Null_Ptr];
      SI      : C_StreamInfo_Access := null;
      R       : Stream_Info;
   begin
      Check_Open (Ctx);
      Fill_Stream_Config (Cfg_LL, Cfg, Subject, Name_P, Desc_P, Subj_P, Subj_A);
      Check
        (Ctx,
         LL.js_AddStream (SI'Address, To_Js (Ctx.Js), Cfg_LL'Access, null, Jerr'Access),
         Jerr);
      R := Stream_Info_Of (SI);
      LL.jsStreamInfo_Destroy (SI);
      Free (Name_P);
      Free (Desc_P);
      Free (Subj_P);
      return R;
   end Add_Stream;

   procedure Add_Stream
     (Ctx : in out Context; Cfg : Stream_Config; Subject : String := "")
   is
      R : Stream_Info := Add_Stream (Ctx, Cfg, Subject);
      pragma Unreferenced (R);
   begin
      null;
   end Add_Stream;

   function Update_Stream
     (Ctx : in out Context; Cfg : Stream_Config; Subject : String := "")
      return Stream_Info
   is
      Jerr    : aliased LST.jsErrCode := 0;
      Cfg_LL  : aliased LL.jsStreamConfig;
      Name_P, Desc_P, Subj_P : chars_ptr;
      Subj_A  : aliased Chars_Ptr_Array := [others => Null_Ptr];
      SI      : C_StreamInfo_Access := null;
      R       : Stream_Info;
   begin
      Check_Open (Ctx);
      Fill_Stream_Config (Cfg_LL, Cfg, Subject, Name_P, Desc_P, Subj_P, Subj_A);
      Check
        (Ctx,
         LL.js_UpdateStream (SI'Address, To_Js (Ctx.Js), Cfg_LL'Access, null, Jerr'Access),
         Jerr);
      R := Stream_Info_Of (SI);
      LL.jsStreamInfo_Destroy (SI);
      Free (Name_P);
      Free (Desc_P);
      Free (Subj_P);
      return R;
   end Update_Stream;

   procedure Update_Stream
     (Ctx : in out Context; Cfg : Stream_Config; Subject : String := "")
   is
      R : Stream_Info := Update_Stream (Ctx, Cfg, Subject);
      pragma Unreferenced (R);
   begin
      null;
   end Update_Stream;

   procedure Delete_Stream (Ctx : in out Context; Name : String) is
      Jerr    : aliased LST.jsErrCode := 0;
      Name_P  : chars_ptr := New_String (Name);
   begin
      Check_Open (Ctx);
      Check
        (Ctx,
         LL.js_DeleteStream (To_Js (Ctx.Js), Name_P, null, Jerr'Access),
         Jerr);
      Free (Name_P);
   end Delete_Stream;

   procedure Purge_Stream (Ctx : in out Context; Name : String) is
      Jerr    : aliased LST.jsErrCode := 0;
      Name_P  : chars_ptr := New_String (Name);
   begin
      Check_Open (Ctx);
      Check
        (Ctx,
         LL.js_PurgeStream (To_Js (Ctx.Js), Name_P, null, Jerr'Access),
         Jerr);
      Free (Name_P);
   end Purge_Stream;

   function Get_Stream_Info (Ctx : in out Context; Name : String)
      return Stream_Info
   is
      Jerr   : aliased LST.jsErrCode := 0;
      Name_P : chars_ptr := New_String (Name);
      SI     : C_StreamInfo_Access := null;
      R      : Stream_Info;
   begin
      Check_Open (Ctx);
      Check
        (Ctx,
         LL.js_GetStreamInfo (SI'Address, To_Js (Ctx.Js), Name_P, null, Jerr'Access),
         Jerr);
      R := Stream_Info_Of (SI);
      LL.jsStreamInfo_Destroy (SI);
      Free (Name_P);
      return R;
   end Get_Stream_Info;

   function Stream_Names (Ctx : in out Context)
      return NATS.String_Vectors.Vector
   is
      Jerr      : aliased LST.jsErrCode := 0;
      List_Cell : C_StreamNamesList_Access := null;
      St        : LST.natsStatus;
   begin
      Check_Open (Ctx);
      --  The C layer allocates the list and returns NOT_FOUND when there
      --  is no stream at all; both are mapped to an empty vector.
      St := LL.js_StreamNames
        (List_Cell'Address, To_Js (Ctx.Js), null, Jerr'Access);
      if NATS.Status_To_Thick (St) /= Not_Found then
         Check (Ctx, St, Jerr);
         declare
            R : constant NATS.String_Vectors.Vector :=
              To_Vector (List_Cell.List, List_Cell.Count);
         begin
            LL.jsStreamNamesList_Destroy (List_Cell);
            return R;
         end;
      end if;
      Ctx.Last := Ok;
      return R : NATS.String_Vectors.Vector do
         null;
      end return;
   end Stream_Names;

   ---------------------------------------------------------------
   --  Consumer management
   ---------------------------------------------------------------

   procedure Fill_Consumer_Config
     (Ctx      : in out Context;
      Cfg      : Consumer_Config;
      Cfg_LL   : aliased in out LL.jsConsumerConfig;
      Name_P   : out chars_ptr;
      Desc_P   : out chars_ptr;
      Dur_P    : out chars_ptr;
      Filter_P : out chars_ptr;
      DSub_P   : out chars_ptr;
      DGrp_P   : out chars_ptr)
   is
      pragma Unreferenced (Ctx);
      Dummy : LST.natsStatus := LL.jsConsumerConfig_Init (Cfg_LL'Access);
      pragma Unreferenced (Dummy);
   begin
      Name_P := Null_Ptr;
      Desc_P := Null_Ptr;
      Dur_P  := Null_Ptr;
      Filter_P := Null_Ptr;
      DSub_P := Null_Ptr;
      DGrp_P := Null_Ptr;
      if To_String (Cfg.Name) /= "" then
         Name_P := New_String (To_String (Cfg.Name));
         Cfg_LL.Name := Name_P;
      end if;
      if To_String (Cfg.Durable) /= "" then
         Dur_P := New_String (To_String (Cfg.Durable));
         Cfg_LL.Durable := Dur_P;
      end if;
      if To_String (Cfg.Description) /= "" then
         Desc_P := New_String (To_String (Cfg.Description));
         Cfg_LL.Description := Desc_P;
      end if;
      if To_String (Cfg.Filter_Subject) /= "" then
         Filter_P := New_String (To_String (Cfg.Filter_Subject));
         Cfg_LL.FilterSubject := Filter_P;
      end if;
      if To_String (Cfg.Deliver_Subject) /= "" then
         DSub_P := New_String (To_String (Cfg.Deliver_Subject));
         Cfg_LL.DeliverSubject := DSub_P;
      end if;
      if To_String (Cfg.Deliver_Group) /= "" then
         DGrp_P := New_String (To_String (Cfg.Deliver_Group));
         Cfg_LL.DeliverGroup := DGrp_P;
      end if;
      Cfg_LL.DeliverPolicy := To_LL (Cfg.Delivery_Policy);
      Cfg_LL.OptStartSeq := Cfg.Start_Sequence;
      Cfg_LL.OptStartTime := Cfg.Start_Time;
      Cfg_LL.AckPolicy := To_LL (Cfg.Ack_Mode);
      Cfg_LL.AckWait := Cfg.Ack_Wait;
      Cfg_LL.MaxDeliver := Cfg.Max_Deliver;
      Cfg_LL.ReplayPolicy := To_LL (Cfg.Replay);
      Cfg_LL.RateLimit := Cfg.Rate_Limit;
      Cfg_LL.MaxWaiting := Cfg.Max_Waiting;
      Cfg_LL.MaxAckPending := Cfg.Max_Ack_Pending;
      Cfg_LL.HeadersOnly := (if Cfg.Headers_Only then JS_True else JS_False);
      Cfg_LL.MemoryStorage := (if Cfg.Memory_Storage then JS_True else JS_False);
      Cfg_LL.MaxRequestBatch := Cfg.Max_Request_Batch;
      Cfg_LL.MaxRequestExpires := Cfg.Max_Request_Expires;
      Cfg_LL.Replicas := Cfg.Replicas;
      Cfg_LL.FlowControl := (if Cfg.Flow_Control then JS_True else JS_False);
   end Fill_Consumer_Config;

   function Add_Consumer
     (Ctx : in out Context; Stream : String; Cfg : Consumer_Config)
      return Consumer_Info
   is
      Jerr     : aliased LST.jsErrCode := 0;
      Stream_P : chars_ptr := New_String (Stream);
      Cfg_LL   : aliased LL.jsConsumerConfig;
      Name_P, Desc_P, Dur_P, Filter_P, DSub_P, DGrp_P : chars_ptr;
      CI       : C_ConsumerInfo_Access := null;
      R        : Consumer_Info;
   begin
      Check_Open (Ctx);
      Fill_Consumer_Config (Ctx, Cfg, Cfg_LL, Name_P, Desc_P, Dur_P,
                            Filter_P, DSub_P, DGrp_P);
      Check
        (Ctx,
         LL.js_AddConsumer
           (CI'Address, To_Js (Ctx.Js), Stream_P, Cfg_LL'Access, null, Jerr'Access),
         Jerr);
      R := Consumer_Info_Of (CI);
      LL.jsConsumerInfo_Destroy (CI);
      Free (Stream_P);
      Free (Name_P);
      Free (Desc_P);
      Free (Dur_P);
      Free (Filter_P);
      Free (DSub_P);
      Free (DGrp_P);
      return R;
   end Add_Consumer;

   procedure Add_Consumer
     (Ctx : in out Context; Stream : String; Cfg : Consumer_Config)
   is
      R : Consumer_Info := Add_Consumer (Ctx, Stream, Cfg);
      pragma Unreferenced (R);
   begin
      null;
   end Add_Consumer;

   function Update_Consumer
     (Ctx : in out Context; Stream : String; Cfg : Consumer_Config)
      return Consumer_Info
   is
      Jerr     : aliased LST.jsErrCode := 0;
      Stream_P : chars_ptr := New_String (Stream);
      Cfg_LL   : aliased LL.jsConsumerConfig;
      Name_P, Desc_P, Dur_P, Filter_P, DSub_P, DGrp_P : chars_ptr;
      CI       : C_ConsumerInfo_Access := null;
      R        : Consumer_Info;
   begin
      Check_Open (Ctx);
      Fill_Consumer_Config (Ctx, Cfg, Cfg_LL, Name_P, Desc_P, Dur_P,
                            Filter_P, DSub_P, DGrp_P);
      Check
        (Ctx,
         LL.js_UpdateConsumer
           (CI'Address, To_Js (Ctx.Js), Stream_P, Cfg_LL'Access, null, Jerr'Access),
         Jerr);
      R := Consumer_Info_Of (CI);
      LL.jsConsumerInfo_Destroy (CI);
      Free (Stream_P);
      Free (Name_P);
      Free (Desc_P);
      Free (Dur_P);
      Free (Filter_P);
      Free (DSub_P);
      Free (DGrp_P);
      return R;
   end Update_Consumer;

   function Get_Consumer_Info
     (Ctx : in out Context; Stream : String; Name : String)
      return Consumer_Info
   is
      Jerr     : aliased LST.jsErrCode := 0;
      Stream_P : chars_ptr := New_String (Stream);
      Name_P   : chars_ptr := New_String (Name);
      CI       : C_ConsumerInfo_Access := null;
      R        : Consumer_Info;
   begin
      Check_Open (Ctx);
      Check
        (Ctx,
         LL.js_GetConsumerInfo
           (CI'Address, To_Js (Ctx.Js), Stream_P, Name_P, null, Jerr'Access),
         Jerr);
      R := Consumer_Info_Of (CI);
      LL.jsConsumerInfo_Destroy (CI);
      Free (Stream_P);
      Free (Name_P);
      return R;
   end Get_Consumer_Info;

   procedure Delete_Consumer
     (Ctx : in out Context; Stream : String; Name : String)
   is
      Jerr     : aliased LST.jsErrCode := 0;
      Stream_P : chars_ptr := New_String (Stream);
      Name_P   : chars_ptr := New_String (Name);
   begin
      Check_Open (Ctx);
      Check
        (Ctx,
         LL.js_DeleteConsumer (To_Js (Ctx.Js), Stream_P, Name_P, null, Jerr'Access),
         Jerr);
      Free (Stream_P);
      Free (Name_P);
   end Delete_Consumer;

   function Consumer_Names
     (Ctx : in out Context; Stream : String) return NATS.String_Vectors.Vector
   is
      Jerr      : aliased LST.jsErrCode := 0;
      Stream_P  : chars_ptr := New_String (Stream);
      List_Cell : C_ConsumerNamesList_Access := null;
      St        : LST.natsStatus;
   begin
      Check_Open (Ctx);
      --  Same pattern as Stream_Names: the C layer allocates the list and
      --  returns NOT_FOUND when the stream has no (or no such) consumers.
      St := LL.js_ConsumerNames
        (List_Cell'Address, To_Js (Ctx.Js), Stream_P, null, Jerr'Access);
      if NATS.Status_To_Thick (St) /= Not_Found then
         Check (Ctx, St, Jerr);
         declare
            R : constant NATS.String_Vectors.Vector :=
              To_Vector (List_Cell.List, List_Cell.Count);
         begin
            LL.jsConsumerNamesList_Destroy (List_Cell);
            Free (Stream_P);
            return R;
         end;
      end if;
      Ctx.Last := Ok;
      return R : NATS.String_Vectors.Vector do
         null;
      end return;
   end Consumer_Names;

   ---------------------------------------------------------------
   --  Publishing / subscribing / message retrieval (bodies)
   ---------------------------------------------------------------

   procedure Publish_Ptr
     (Ctx      : in out Context;
      Subject  : String;
      Data     : System.Address;
      Data_Len : Natural;
      Ack      : out Pub_Ack)
   is
      Jerr     : aliased LST.jsErrCode := 0;
      Subj     : constant chars_ptr := New_String (Subject);
      Ack_Cell : C_PubAck_Access := null;
   begin
      Ack := (others => <>);
      Check_Open (Ctx);
      Check
        (Ctx,
         LL.js_Publish
           (Ack_Cell'Address,
            To_Js (Ctx.Js),
            Subj,
            Data,
            Interfaces.C.int (Data_Len),
            null,
            Jerr'Access),
         Jerr);
      pragma Warnings (Off, "condition is always True");
      if Ack_Cell /= null then
         Ack :=
           (Stream    => U (Ack_Cell.Stream),
            Sequence  => Ack_Cell.Sequence,
            Domain    => U (Ack_Cell.Domain),
            Duplicate => Ack_Cell.Duplicate = JS_True);
         LL.jsPubAck_Destroy (Ack_Cell);
      end if;
      pragma Warnings (On, "condition is always True");
   end Publish_Ptr;

   function Publish
     (Ctx : in out Context; Subject : String; Data : String) return Pub_Ack
   is
      Ack : Pub_Ack;
   begin
      Publish_Ptr (Ctx, Subject, Data'Address, Data'Length, Ack);
      return Ack;
   end Publish;

   procedure Publish (Ctx : in out Context; Subject : String; Data : String) is
      Ack : Pub_Ack;
   begin
      Publish_Ptr (Ctx, Subject, Data'Address, Data'Length, Ack);
   end Publish;

   procedure Publish
     (Ctx     : in out Context;
      Subject : String;
      Data    : Ada.Streams.Stream_Element_Array)
   is
      Ack : Pub_Ack;
   begin
      Publish_Ptr (Ctx, Subject, Data'Address, Data'Length, Ack);
   end Publish;

   function Publish
     (Ctx     : in out Context;
      Subject : String;
      Data    : Ada.Streams.Stream_Element_Array) return Pub_Ack
   is
      Ack : Pub_Ack;
   begin
      Publish_Ptr (Ctx, Subject, Data'Address, Data'Length, Ack);
      return Ack;
   end Publish;

   procedure Pull_Subscribe
     (Ctx     : in out Context;
      Subject : String;
      Durable : String := "")
   is
      Jerr     : aliased LST.jsErrCode := 0;
      Subj     : chars_ptr := New_String (Subject);
      Dur      : chars_ptr := Null_Ptr;
      Sub_Cell : System.Address := System.Null_Address;
   begin
      Check_Open (Ctx);
      Pull_Close (Ctx);
      if Durable /= "" then
         Dur := New_String (Durable);
      end if;
      Check
        (Ctx,
         LL.js_PullSubscribe
           (Sub_Cell'Address,
            To_Js (Ctx.Js),
            Subj,
            Dur,
            null,
            null,
            Jerr'Access),
         Jerr);
      Ctx.Cur_Pull := Sub_Cell;
      Free (Subj);
      Free (Dur);
   end Pull_Subscribe;

   procedure Pull_Close (Ctx : in out Context) is
   begin
      if Ctx.Cur_Pull /= System.Null_Address then
         LL.natsSubscription_Destroy (To_Sub (Ctx.Cur_Pull));
         Ctx.Cur_Pull := System.Null_Address;
      end if;
   end Pull_Close;

   function Pull_Is_Open (Ctx : Context) return Boolean is
     (Ctx.Cur_Pull /= System.Null_Address);

   function Fetch
     (Ctx     : in out Context;
      Timeout : Duration := 5.0) return NATS.Messages.Message
   is
      Jerr    : aliased LST.jsErrCode := 0;
      Sub     : constant C_Subscription_Access := To_Sub (Ctx.Cur_Pull);
      MsgList : aliased LL.natsMsgList;
      St      : LST.natsStatus;
      Code    : Status_Code;
      M       : NATS.NATSMsg_Access := null;
   begin
      if not Pull_Is_Open (Ctx) then
         raise NATS_Error with "no pull subscription is open";
      end if;
      MsgList.Msgs := System.Null_Address;
      MsgList.Count := 0;
      St := LL.natsSubscription_Fetch
        (MsgList'Access, Sub, 1, NATS.To_MS (Timeout), Jerr'Access);
      Code := NATS.Status_To_Thick (St);
      Ctx.Last := Code;
      if Code /= Ok then
         if Jerr /= 0 then
            raise NATS_Error
              with "[" & Code'Image & "]: " & Code.Description
              & " (JetStream error " & Interfaces.C.unsigned'Image (Jerr) & ")";
         else
            raise NATS_Error
              with "[" & Code'Image & "]: " & Code.Description;
         end if;
      end if;
      M := Msg_Cell_Of (MsgList.Msgs).all;
      --  Hand the message to the thick wrapper (it owns it) and null the
      --  slot so that destroying the list leaves this one alone.
      Msg_Cell_Of (MsgList.Msgs).all := null;
      LL.natsMsgList_Destroy (MsgList'Access);
      return R : NATS.Messages.Message do
         R.Set (M, Owned => True);
      end return;
   end Fetch;

   procedure Subscribe_Sync
     (Ctx     : in out Context;
      S       : in out Subscriptions.Subscription;
      Subject : String;
      Durable : String := "")
   is
      Jerr     : aliased LST.jsErrCode := 0;
      Subj     : chars_ptr := New_String (Subject);
      Dur      : chars_ptr := Null_Ptr;
      Sub_Cell : NATS.NATSSubscription_Access := null;
   begin
      if Durable /= "" then
         Dur := New_String (Durable);
      end if;
      Check
        (Ctx,
         LL.js_SubscribeSync (Sub_Cell'Address, To_Js (Ctx.Js), Subj, null, null, Jerr'Access),
         Jerr);
      S.Set (Sub_Cell);
      Free (Subj);
      Free (Dur);
   end Subscribe_Sync;

   function Get_Message
     (Ctx      : in out Context;
      Stream   : String;
      Sequence : Interfaces.Unsigned_64) return NATS.Messages.Message
   is
      Jerr     : aliased LST.jsErrCode := 0;
      Stream_P : chars_ptr := New_String (Stream);
      M        : NATS.NATSMsg_Access := null;
   begin
      Check_Open (Ctx);
      Check
        (Ctx,
         LL.js_GetMsg (M'Address, To_Js (Ctx.Js), Stream_P, Sequence, null, Jerr'Access),
         Jerr);
      Free (Stream_P);
      return R : NATS.Messages.Message do
         R.Set (M, Owned => True);
      end return;
   end Get_Message;

   function Get_Last_Message
     (Ctx : in out Context; Stream : String; Subject : String)
      return NATS.Messages.Message
   is
      Jerr     : aliased LST.jsErrCode := 0;
      Stream_P : chars_ptr := New_String (Stream);
      Subj_P   : chars_ptr := New_String (Subject);
      M        : NATS.NATSMsg_Access := null;
   begin
      Check_Open (Ctx);
      Check
        (Ctx,
         LL.js_GetLastMsg (M'Address, To_Js (Ctx.Js), Stream_P, Subj_P, null, Jerr'Access),
         Jerr);
      Free (Stream_P);
      Free (Subj_P);
      return R : NATS.Messages.Message do
         R.Set (M, Owned => True);
      end return;
   end Get_Last_Message;

   --  Delete the message with the given sequence from the stream.
   procedure Delete_Message
     (Ctx      : in out Context;
      Stream   : String;
      Sequence : Interfaces.Unsigned_64)
   is
      Jerr     : aliased LST.jsErrCode := 0;
      Stream_P : chars_ptr := New_String (Stream);
   begin
      Check_Open (Ctx);
      Check
        (Ctx,
         LL.js_DeleteMsg (To_Js (Ctx.Js), Stream_P, Sequence, null, Jerr'Access),
         Jerr);
      Free (Stream_P);
   end Delete_Message;

   ---------------------------------------------------------------
   --  Account usage
   ---------------------------------------------------------------

   function Get_Account_Info (Ctx : in out Context) return Account_Info is
      Jerr : aliased LST.jsErrCode := 0;
      AI   : C_AccountInfo_Access := null;
      R    : Account_Info;
   begin
      Check_Open (Ctx);
      Check
        (Ctx,
         LL.js_GetAccountInfo (AI'Address, To_Js (Ctx.Js), null, Jerr'Access),
         Jerr);
      R :=
        (Memory    => AI.Memory,
         Store     => AI.Store,
         Streams   => AI.Streams,
         Consumers => AI.Consumers);
      LL.jsAccountInfo_Destroy (AI);
      return R;
   end Get_Account_Info;

   --  NOTE: Nats.JetStream is a child of Nats and therefore can see the
   --  parent's private types (NATSMsg_Access, NATSSubscription_Access and
   --  NATSConnection_Access) -- that is how the C handles produced above are
   --  handed over to the standard Message / Subscription wrappers.

end NATS.JetStream;
