

function Nats.Status_To_Thick
  (S : NATS.Low_Level.nats_status_h.natsStatus) return Nats.Status_Code
is
   use NATS.Low_Level.Nats_Status_H;
begin
   case S is
      when NATS_OK                         =>
         return Ok;

      when NATS_ERR                        =>
         return Error;

      when NATS_PROTOCOL_ERROR             =>
         return Protocol_Error;

      when NATS_IO_ERROR                   =>
         return Io_Error;

      when NATS_LINE_TOO_LONG              =>
         return Line_Too_Long;

      when NATS_CONNECTION_CLOSED          =>
         return Connection_Closed;

      when NATS_NO_SERVER                  =>
         return No_Server;

      when NATS_STALE_CONNECTION           =>
         return Stale_Connection;

      when NATS_SECURE_CONNECTION_WANTED   =>
         return Secure_Connection_Wanted;

      when NATS_SECURE_CONNECTION_REQUIRED =>
         return Secure_Connection_Required;

      when NATS_CONNECTION_DISCONNECTED    =>
         return Connection_Disconnected;

      when NATS_CONNECTION_AUTH_FAILED     =>
         return Connection_Auth_Failed;

      when NATS_NOT_PERMITTED              =>
         return Not_Permitted;

      when NATS_NOT_FOUND                  =>
         return Not_Found;

      when NATS_ADDRESS_MISSING            =>
         return Address_Missing;

      when NATS_INVALID_SUBJECT            =>
         return Invalid_Subject;

      when NATS_INVALID_ARG                =>
         return Invalid_Arg;

      when NATS_INVALID_SUBSCRIPTION       =>
         return Invalid_Subscription;

      when NATS_INVALID_TIMEOUT            =>
         return Invalid_Timeout;

      when NATS_ILLEGAL_STATE              =>
         return Illegal_State;

      when NATS_SLOW_CONSUMER              =>
         return Slow_Consumer;

      when NATS_MAX_PAYLOAD                =>
         return Max_Payload;

      when NATS_MAX_DELIVERED_MSGS         =>
         return Max_Delivered_Msgs;

      when NATS_INSUFFICIENT_BUFFER        =>
         return Insufficient_Buffer;

      when NATS_NO_MEMORY                  =>
         return No_Memory;

      when NATS_SYS_ERROR                  =>
         return Sys_Error;

      when NATS_TIMEOUT                    =>
         return Timeout;

      when NATS_FAILED_TO_INITIALIZE       =>
         return Failed_To_Initialize;

      when NATS_NOT_INITIALIZED            =>
         return Not_Initialized;

      when NATS_SSL_ERROR                  =>
         return Ssl_Error;

      when NATS_NO_SERVER_SUPPORT          =>
         return No_Server_Support;

      when NATS_NOT_YET_CONNECTED          =>
         return Not_Yet_Connected;

      when NATS_DRAINING                   =>
         return Draining;

      when NATS_INVALID_QUEUE_NAME         =>
         return Invalid_Queue_Name;

      when NATS_NO_RESPONDERS              =>
         return No_Responders;

      when NATS_MISMATCH                   =>
         return Mismatch;

      when NATS_MISSED_HEARTBEAT           =>
         return Missed_Heartbeat;

      when NATS_LIMIT_REACHED              =>
         return Limit_Reached;

      when NATS_PIN_ID_MISMATCH            =>
         return Pin_Id_Mismatch;

      when NATS_INVALID_CONFIG             =>
         return Invalid_Config;

      when NATS_MAX_STATUS_VALUE           =>
         return Max_Status_Value;
   end case;
end Nats.Status_To_Thick;
