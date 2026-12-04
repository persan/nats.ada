------------------------------------------------------------------------------
--  NATS.Options.Tests (Register_Tests subunit)
------------------------------------------------------------------------------
separate (NATS.Options.Tests)
procedure Register_Tests (Test : in out Test_Case) is
   use AUnit.Test_Cases.Registration;
begin
   --  Connection / server selection
   Register_Routine (Test, Set_URL'Access,
                     "Set_URL");
   Register_Routine (Test, Set_Servers'Access,
                     "Set_Servers");
   Register_Routine (Test, Set_User_Info'Access,
                     "Set_User_Info");
   Register_Routine (Test, Set_Token'Access,
                     "Set_Token");
   Register_Routine (Test, Set_Token_Handler_Valid'Access,
                     "Set_Token_Handler_Valid");
   Register_Routine (Test, Set_Token_Handler_Null_Raises'Access,
                     "Set_Token_Handler_Null_Raises");
   Register_Routine (Test, Set_No_Randomize'Access,
                     "Set_No_Randomize");
   Register_Routine (Test, Set_Timeout_Positive'Access,
                     "Set_Timeout_Positive");
   Register_Routine (Test, Set_Timeout_Negative_Raises'Access,
                     "Set_Timeout_Negative_Raises");
   Register_Routine (Test, Set_Name'Access,
                     "Set_Name");
   Register_Routine (Test, Set_Verbose'Access,
                     "Set_Verbose");
   Register_Routine (Test, Set_Pedantic'Access,
                     "Set_Pedantic");
   Register_Routine (Test, Set_Ping_Interval'Access,
                     "Set_Ping_Interval");
   Register_Routine (Test, Set_Max_Pings_Out'Access,
                     "Set_Max_Pings_Out");
   Register_Routine (Test, Set_Ignore_Auth_Error_Abort'Access,
                     "Set_Ignore_Auth_Error_Abort");
   Register_Routine (Test, Set_IO_Buf_Size'Access,
                     "Set_IO_Buf_Size");
   Register_Routine (Test, Set_Allow_Reconnect'Access,
                     "Set_Allow_Reconnect");
   Register_Routine (Test, Set_Reconnect_On_Protocol_Error'Access,
                     "Set_Reconnect_On_Protocol_Error");
   Register_Routine (Test, Set_Max_Reconnect'Access,
                     "Set_Max_Reconnect");
   Register_Routine (Test, Set_Reconnect_Wait_Positive'Access,
                     "Set_Reconnect_Wait_Positive");
   Register_Routine (Test, Set_Reconnect_Wait_Negative_Raises'Access,
                     "Set_Reconnect_Wait_Negative_Raises");
   Register_Routine (Test, Set_Reconnect_Jitter_Positive'Access,
                     "Set_Reconnect_Jitter_Positive");
   Register_Routine (Test, Set_Reconnect_Jitter_Negative_Raises'Access,
                     "Set_Reconnect_Jitter_Negative_Raises");
   Register_Routine (Test, Set_Reconnect_Buf_Size'Access,
                     "Set_Reconnect_Buf_Size");
   Register_Routine (Test, Set_Max_Pending_Msgs'Access,
                     "Set_Max_Pending_Msgs");
   Register_Routine (Test, Set_Max_Pending_Bytes'Access,
                     "Set_Max_Pending_Bytes");
   Register_Routine (Test, Set_Ignore_Discovered_Servers'Access,
                     "Set_Ignore_Discovered_Servers");
   Register_Routine (Test, Use_Global_Message_Delivery'Access,
                     "Use_Global_Message_Delivery");
   Register_Routine (Test, IP_Resolution_Order'Access,
                     "IP_Resolution_Order");
   Register_Routine (Test, Set_Send_Asap'Access,
                     "Set_Send_Asap");
   Register_Routine (Test, Set_Flusher_Wait_Micros_Positive'Access,
                     "Set_Flusher_Wait_Micros_Positive");
   Register_Routine (Test, Set_Flusher_Wait_Negative_Raises'Access,
                     "Set_Flusher_Wait_Negative_Raises");
   Register_Routine (Test, Use_Old_Request_Style'Access,
                     "Use_Old_Request_Style");
   Register_Routine (Test, Set_Fail_Requests_On_Disconnect'Access,
                     "Set_Fail_Requests_On_Disconnect");
   Register_Routine (Test, Set_No_Echo'Access,
                     "Set_No_Echo");
   Register_Routine (Test, Set_Write_Deadline_Positive'Access,
                     "Set_Write_Deadline_Positive");
   Register_Routine (Test, Set_Write_Deadline_Negative_Raises'Access,
                     "Set_Write_Deadline_Negative_Raises");
   Register_Routine (Test, Disable_No_Responders'Access,
                     "Disable_No_Responders");
   Register_Routine (Test, Set_Custom_Inbox_Prefix'Access,
                     "Set_Custom_Inbox_Prefix");
   Register_Routine (Test, Set_Message_Buffer_Padding'Access,
                     "Set_Message_Buffer_Padding");
   Register_Routine (Test, Set_User_Credentials_From_Files_Raises'Access,
                     "Set_User_Credentials_From_Files_Raises");
   Register_Routine (Test, Set_NKey_From_Seed_Raises'Access,
                     "Set_NKey_From_Seed_Raises");
   Register_Routine (Test, Get_Impl_Non_Null'Access,
                     "Get_Impl_Non_Null");
   --  TLS options: present in the (TLS-off) C library, so each raises.
   Register_Routine (Test, Set_Secure_Raises'Access,
                     "Set_Secure_Raises");
   Register_Routine (Test, TLS_Handshake_First_Raises'Access,
                     "TLS_Handshake_First_Raises");
   Register_Routine (Test, Allow_Concurrent_TLS_Handshakes_Raises'Access,
                     "Allow_Concurrent_TLS_Handshakes_Raises");
   Register_Routine (Test, Load_CA_Trusted_Certificates_Raises'Access,
                     "Load_CA_Trusted_Certificates_Raises");
   Register_Routine (Test, Set_CA_Trusted_Certificates_Raises'Access,
                     "Set_CA_Trusted_Certificates_Raises");
   Register_Routine (Test, Load_Certificates_Chain_Raises'Access,
                     "Load_Certificates_Chain_Raises");
   Register_Routine (Test, Set_Certificates_Chain_Raises'Access,
                     "Set_Certificates_Chain_Raises");
   Register_Routine (Test, Set_Ciphers_Raises'Access,
                     "Set_Ciphers_Raises");
   Register_Routine (Test, Set_Expected_Hostname_Raises'Access,
                     "Set_Expected_Hostname_Raises");
   Register_Routine (Test, Skip_Server_Verification_Raises'Access,
                     "Skip_Server_Verification_Raises");
end Register_Tests;
