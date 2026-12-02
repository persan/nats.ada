--  Dummy placeholder
package NATS.JetStream is
   pragma Elaborate_Body;
   JSMsgSize : constant String := "Nats-Msg-Size";

   JSMsgRollup : constant String := "Nats-Rollup";

   JSMsgRollupSubject : constant String := "sub";

   JSMsgRollupAll : constant String := "all";

   JSStream       : constant String := "Nats-Stream";
   JSSequence     : constant String := "Nats-Sequence";
   JSLastSequence : constant String := "Nats-Last-Sequence";
   JSTimeStamp    : constant String := "Nats-Time-Stamp";
   JSSubject      : constant String := "Nats-Subject";

end NATS.JetStream;
