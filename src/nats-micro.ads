with Nats.Connections;
with System;

package NATS.Micro is

   API_PREFIX          : constant String := "$SRV";
   INFO_RESPONSE_TYPE  : constant String := "io.nats.micro.v1.info_response";
   INFO_VERB           : constant String := "INFO";
   PING_RESPONSE_TYPE  : constant String := "io.nats.micro.v1.ping_response";
   PING_VERB           : constant String := "PING";
   STATS_RESPONSE_TYPE : constant String := "io.nats.micro.v1.stats_response";
   STATS_VERB          : constant String := "STATS";
   STATUS_HDR          : constant String := "Nats-Status";
   ERROR_HDR           : constant String := "Nats-Service-Error";
   ERROR_CODE_HDR      : constant String := "Nats-Service-Error-Code";
   -------------------------------------

   type Endpoint_Config is tagged limited null record;
   type Service_Config is tagged limited null record;
   type Service is tagged limited null record;
   procedure AddService
     (new_microservice : Service;
      nc               : Nats.Connections.Connection;
      config           : Service_Config);
   --   Adds an endpoint to a microservice and starts listening for messages.
   --
   --  Endpoints are currently destroyed when the service is stopped, there is no
   --  present way to remove or stop individual endpoints.
   --
   --  @param m the #microService that the endpoint will be added to.
   --  @param config a #Endpoint_Config object with the configuration of the
   --  endpoint. See #micro_endpoint_config_s for descriptions of the fields.
   --
   --  @return a #microError if an error occurred.
   --
   --  @see #Destroy, #Endpoint_Config
   --

   procedure AddEndpoint
     (m : aliased in out Service; config : access Endpoint_Config);

   --   Adds an group (prefix) to a microservice.
   --
   --  Groups are associated with a service, and are destroyed when the service is
   --  destroyed.
   --
   --  @param new_group the location where to store the pointer to the new
   --  #microGroup object.
   --  @param m the #microService that the group will be added to.
   --  @param config group parameters.
   --
   --  @return a #microError if an error occurred.
   --
   --  @see #microGroup_AddGroup, #microGroup_AddEndpoint
   --

   procedure AddGroup
     (new_group : System.Address; m : in out Service; config : Group_Config);

   --   Destroys a microservice, stopping it first if needed.
   --
   --  @note This function may fail while stopping the service, do not assume
   --  unconditional success if clean up is important.
   --
   --  @param m the #microService to stop and destroy.
   --
   --  @return a #microError if an error occurred.
   --
   --  @see #Stop, #Run
   --

   procedure Destroy (m : aliased in out Service);

   --   Returns the connection associated with the service. If the service
   --  was successfully started, it is safe to assume it's not NULL, however it may
   --  already have been disconnected or closed.
   --
   --  @param m the #microService.
   --
   --  @return a #natsConnection associated with the service.
   --

   function GetConnection
     (m : aliased in out Service) return access NatsConnection;

   --   Returns a #microServiceInfo for a microservice.
   --
   --  @note the #microServiceInfo struct returned by this call should be freed with
   --  #microServiceInfo_Destroy.
   --
   --  @param new_info receives the pointer to the #microServiceInfo.
   --  @param m the #microService to query.
   --
   --  @return a #microError if an error occurred.
   --
   --  @see #microServiceInfo, #Service_info_s
   --

   procedure GetInfo (new_info : System.Address; m : aliased in out Service);

   --   Returns the pointer to state data (closure). It is originally
   --  provided in #Service_Config.State.
   --
   --  @param m the #microService.
   --
   --  @return the state pointer.
   --
   --  @see #Service_Config
   --

   function GetState
     (m : aliased in out Service) return System.Address  -- nats/nats.h:10911
   with Import => True, Convention => C, External_Name => "GetState";

   --   Returns run-time statistics for a microservice.
   --
   --  @note the #microServiceStats struct returned by this call should be freed
   --  with #microServiceStats_Destroy.
   --
   --  @param new_stats receives the pointer to the #microServiceStats.
   --  @param m the #microService to query.
   --
   --  @return a #microError if an error occurred.
   --
   --  @see #microServiceStats, #Service_stats_s
   --

   procedure GetStats (new_stats : System.Address; m : aliased in out Service);

   --   Checks if the service is stopped.
   --
   --  @param m the #microService.
   --
   --  @return `true` if stopped, otherwise `false`.
   --
   --  @see #micro_AddService, #Stop, #Run
   --

   function IsStopped (m : Service) return Boolean;

   --   Waits for a microservice to stop.
   --
   --  #micro_AddService starts the service with async subscriptions.
   --  #Run waits for the service to stop.
   --
   --  @param m the #microService.
   --
   --  @return a #microError for invalid arguments, otherwise always succeeds.
   --
   --  @see #micro_AddService, #Stop
   --

   procedure Run (m : aliased in out Service);

   --   Stops a running microservice.
   --
   --  Drains and closes the all subscriptions (endpoints and monitoring), resets
   --  the stats, and calls the `Done` callback for the service, so it can do its
   --  own clean up if needed.
   --
   --  It is possible that this call encounters an error while stopping the service,
   --  in which case it aborts and returns the error. The service then may be in a
   --  partially stopped state, and the `Done` callback will not have been called.
   --
   --  @param m the #microService.
   --
   --  @return a #microError if an error occurred.
   --
   --  @see #micro_AddService, #Run
   --

   procedure Stop (m : aliased in out Service);

   --  end of microServiceFunctions
   --* \defgroup microGroupFunctions microGroup
   --
   --   Functions that operate with #microGroup.
   --   @{
   --

   --   Adds a sub-group to #microGroup.
   --
   --  The new subgroup will be prefixed as "parent_prefix.prefix.". Groups are
   --  associated with a service, and are destroyed when the service is destroyed.
   --
   --  @param new_group the location where to store the pointer to the new
   --  #microGroup object.
   --  @param parent the #microGroup that the new group will be added to.
   --  @param config group parameters.
   --
   --  @return a #microError if an error occurred.
   --
   --  @see #microGroup_AddGroup, #microGroup_AddEndpoint
   --
   ---------------------------------------------------------------------------------------------
   --------------------------------

   type MicroGroup is tagged limited null record;
   type microError is tagged limited null record;

   function microGroup_AddGroup
     (new_group : System.Address;
      parent    : access microGroup;
      config    : Group_Config) return access microError  -- nats/nats.h:10995
   with
     Import        => True,
     Convention    => C,
     External_Name => "microGroup_AddGroup";

   --   Adds an endpoint to a #microGroup and starts listening for messages.
   --
   --  This is a convenience method to add an endpoint with its `Subject` and `Name`
   --  prefixed with the group's prefix.
   --
   --  @param g the #microGroup that the endpoint will be added to.
   --  @param config a #Endpoint_Config object with the configuration of the
   --  endpoint. See #micro_endpoint_config_s for descriptions of the fields.
   --
   --  @return a #microError if an error occurred.
   --
   --  @see #Destroy, #AddEndpoint, #Endpoint_Config
   --

   function microGroup_AddEndpoint
     (g : access microGroup; config : access Endpoint_Config)
      return access microError  -- nats/nats.h:11011
   with
     Import        => True,
     Convention    => C,
     External_Name => "microGroup_AddEndpoint";

   --  end of microGroupFunctions
   --* \defgroup microRequestFunctions microRequest
   --
   --   Functions that operate with #microRequest.
   --   @{
   --

   --   Adds a header to the underlying NATS request message.
   --
   --  @param req the request.
   --  @param key the key under which the `value` will be stored. It can't ne `NULL`
   --  or empty.
   --  @param value the string to add to the values associated with the given `key`.
   --  The value can be `NULL` or empty string.
   --
   --  @return a #microError if an error occurred.
   --
   --  @see #natsMsgHeader_Add, #microRequest_DeleteHeader, #microRequest_GetHeaderKeys,
   --  #microRequest_GetHeaderValue, #microRequest_GetHeaderValues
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

   --   Deletes a header from the underlying NATS request message.
   --
   --  @param req the request.
   --  @param key the key to delete from the headers map.
   --
   --  @return a #microError if an error occurred.
   --
   --  @see #natsMsgHeader_Delete, #microRequest_AddHeader
   --

   function microRequest_DeleteHeader
     (req : access microRequest; key : Interfaces.C.Strings.chars_ptr)
      return access microError  -- nats/nats.h:11047
   with
     Import        => True,
     Convention    => C,
     External_Name => "microRequest_DeleteHeader";

   --   Returns the connection associated with the request.
   --
   --  @param req the request.
   --
   --  @return a #natsConnection associated with the request. In fact, it's the
   --  connection associated with the service, so by the time the request handler is
   --  invoked the connection state may be different from when it was received.
   --

   function microRequest_GetConnection
     (req : access microRequest)
      return access natsConnection  -- nats/nats.h:11058
   with
     Import        => True,
     Convention    => C,
     External_Name => "microRequest_GetConnection";

   --   Returns the data in the the request, as a byte array.
   --
   --  @note The request owns the data, so it should not be freed other than with
   --  `microRequest_Destroy`.
   --  @note The data is not `NULL` terminated. Use `microRequest_GetDataLength` to
   --  obtain the number of bytes.
   --
   --  @param req the request.
   --
   --  @return a pointer to the request's data.
   --
   --  @see #natsMsg_GetData, #microRequest_GetDataLength
   --

   function microRequest_GetData
     (req : access microRequest)
      return Interfaces.C.Strings.chars_ptr  -- nats/nats.h:11074
   with
     Import        => True,
     Convention    => C,
     External_Name => "microRequest_GetData";

   --   Returns the number of data bytes in the the request.
   --
   --  @param req the request.
   --
   --  @return the number of data bytes in the request.
   --
   --  @see #natsMsg_GetDataLength, #microRequest_GetData
   --

   function microRequest_GetDataLength
     (req : access microRequest) return int  -- nats/nats.h:11085
   with
     Import        => True,
     Convention    => C,
     External_Name => "microRequest_GetDataLength";

   --* \brief Returns the pointer to the user-provided endpoint state, if
   --  the request is associated with an endpoint.
   --
   --  @param req the request.
   --
   --  @return the `state` pointer provided in Endpoint_Config.
   --
   --  @see #Endpoint_Config, #micro_endpoint_config_s
   --

   function microRequest_GetEndpointState
     (req : access microRequest) return System.Address  -- nats/nats.h:11097
   with
     Import        => True,
     Convention    => C,
     External_Name => "microRequest_GetEndpointState";

   --   Gets the list of all header keys in the NATS message underlying the
   --  request.
   --
   --  The returned strings are own by the library and MUST not be freed or altered.
   --  However, the returned array `keys` MUST be freed by the user.
   --
   --  @param req the request.
   --  @param keys the memory location where the library will store the pointer to
   --  the array of keys.
   --  @param count the memory location where the library will store the number of
   --  keys returned.
   --
   --  @return a #microError if an error occurred.
   --
   --  @see #natsMsgHeader_Keys, #microRequest_GetHeaderValue, #microRequest_GetHeaderValues
   --

   function microRequest_GetHeaderKeys
     (req : access microRequest; keys : System.Address; count : access int)
      return access microError  -- nats/nats.h:11116
   with
     Import        => True,
     Convention    => C,
     External_Name => "microRequest_GetHeaderKeys";

   --   Get the header entry associated with `key` from the NATS message underlying the request.
   --
   --  @param req the request.
   --  @param key the key for which the value is requested.
   --  @param value the memory location where the library will store the pointer to the first
   --  value (if more than one is found) associated with the `key`.
   --
   --  @return a #microError if an error occurred.
   --
   --  @see #natsMsgHeader_Get, #microRequest_GetHeaderValue, #microRequest_GetHeaderValues
   --

   function microRequest_GetHeaderValue
     (req   : access microRequest;
      key   : Interfaces.C.Strings.chars_ptr;
      value : System.Address) return access microError  -- nats/nats.h:11130
   with
     Import        => True,
     Convention    => C,
     External_Name => "microRequest_GetHeaderValue";

   --   Get all header values associated with `key` from the NATS message
   --  underlying the request.
   --
   --  @param req the request.
   --  @param key the key for which the values are requested.
   --  @param values the memory location where the library will store the pointer to
   --  the array value (if more than one is found) associated with the `key`.
   --  @param count the memory location where the library will store the number of
   --  values returned.
   --
   --  @return a #microError if an error occurred.
   --
   --  @see #natsMsgHeader_Values, #microRequest_GetHeaderValue,
   --  #microRequest_GetHeaderKeys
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

   --   Get the NATS message underlying the request.
   --
   --  @param req the request.
   --
   --  @return the pointer to #natsMsg.
   --

   function microRequest_GetMsg
     (req : access microRequest) return access natsMsg  -- nats/nats.h:11157
   with
     Import        => True,
     Convention    => C,
     External_Name => "microRequest_GetMsg";

   --   Returns the reply subject set in this message.
   --
   --  Returns the reply, possibly `NULL`.
   --
   --  @warning The string belongs to the message and must not be freed.
   --  Copy it if needed.
   --
   --  @param req the request.
   --

   function microRequest_GetReply
     (req : access microRequest)
      return Interfaces.C.Strings.chars_ptr  -- nats/nats.h:11169
   with
     Import        => True,
     Convention    => C,
     External_Name => "microRequest_GetReply";

   --   Returns the pointer to the microservice associated with the request.
   --
   --  @param req the request.
   --
   --  @return the microservice pointer.
   --

   procedure MicroRequest_GetService
     (req : access MicroRequest; S : out Service);

   --   Returns the pointer to the user-provided service state.
   --
   --  @param req the request.
   --
   --  @return the `state` pointer provided in Service_Config.
   --
   --  @see #Service_Config, #Service_config_s
   --

   function microRequest_GetServiceState
     (req : access microRequest) return System.Address  -- nats/nats.h:11189
   with
     Import        => True,
     Convention    => C,
     External_Name => "microRequest_GetServiceState";

   --   Returns the subject of the request message.
   --
   --  @warning The string belongs to the message and must not be freed.
   --  Copy it if needed.
   --
   --  @param req the request.
   --

   function microRequest_GetSubject
     (req : access microRequest)
      return Interfaces.C.Strings.chars_ptr  -- nats/nats.h:11199
   with
     Import        => True,
     Convention    => C,
     External_Name => "microRequest_GetSubject";

   --*
   --  @brief Respond to a request, on the same NATS connection.
   --
   --  @param req the request.
   --  @param data the response data.
   --  @param len the length of the response data.
   --
   --  @return an error, if any.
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
   --  @brief Respond to a request with a simple error.
   --
   --  If err is NULL, `RespondError` does nothing.
   --
   --  @note microRequest_RespondError is called automatically if the handler returns
   --  an error. Usually, there is no need for a handler to use this function
   --  directly. If the request
   --
   --  @param req the request.
   --  @param err the error to include in the response header. If `NULL`, no error.
   --
   --  @return an error, if any.
   --

   function microRequest_RespondError
     (req : access microRequest; err : access microError)
      return access microError  -- nats/nats.h:11228
   with
     Import        => True,
     Convention    => C,
     External_Name => "microRequest_RespondError";

   --*
   --  @brief Respond to a message, with an OK or an error.
   --
   --  If err is NULL, `RespondErrorWithData` is equivalent to `Respond`. If err is
   --  not NULL, the response will include the error in the response header, and err
   --  will be freed.
   --
   --  The following example illustrates idiomatic usage in a request handler. Since
   --  this handler handles its own error responses, the only error it might return
   --  would be a failure to send the response.
   --
   --  \code{.c}
   --  err = somefunc();
   --  if (err != NULL) {
   --      return microRequest_RespondCustom(req, err, error_data, data_len);
   --  }
   --  ...
   --  \endcode
   --
   --  Or, if the request handler has its own cleanup logic:
   --
   --  \code{.c}
   --  if (err = somefunc(), err != NULL)
   --      goto CLEANUP;
   --  ...
   --
   --  CLEANUP:
   --  if (err != NULL) {
   --      return microRequest_RespondCustom(req, err, error_data, data_len);
   --  }
   --  return NULL;
   --  \endcode
   --
   --  @param req the request.
   --  @param err the error to include in the response header. If `NULL`, no error.
   --  @param data the response data.
   --  @param len the length of the response data.
   --
   --  @note
   --
   --
   --  @return an error, if any.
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

   --   Add `value` to the header associated with `key` in the NATS message
   --  underlying the request.
   --
   --  @param req the request.
   --  @param key the key under which the `value` will be stored. It can't ne `NULL`
   --  or empty.
   --  @param value the string to store under the given `key`. The value can be
   --  `NULL` or empty string.
   --
   --  @return a #microError if an error occurred.
   --
   --  @see #natsMsgHeader_Set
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
   --
   --   Functions that create and manipulate #microError.
   --   @{
   --

   --   creates a new #microError, with a printf-like formatted message.
   --
   --  @note Errors must be freed with #microError_Destroy, but often they are
   --  simply returned up the call stack.
   --
   --  @param format printf-like format.
   --
   --  @return a new #microError or micro_ErrorOutOfMemory.
   --

   function micro_Errorf
     (format : Interfaces.C.Strings.chars_ptr  -- , ...
      ) return access microError  -- nats/nats.h:11310
   with Import => True, Convention => C, External_Name => "micro_Errorf";

   --   creates a new #microError, with a code and a printf-like formatted
   --  message.
   --
   --  @note Errors must be freed with #microError_Destroy, but often they are
   --  simply returned up the call stack.
   --
   --  @param code an `int` code, loosely modeled after the HTTP status code.
   --  @param format printf-like format.
   --
   --  @return a new #microError or micro_ErrorOutOfMemory.
   --

   function micro_ErrorfCode
     (code   : int;
      format : Interfaces.C.Strings.chars_ptr  -- , ...
      ) return access microError  -- nats/nats.h:11324
   with Import => True, Convention => C, External_Name => "micro_ErrorfCode";

   --   Wraps a NATS status into a #microError, if not a NATS_OK.
   --
   --  @param s NATS status of receiving the response.
   --
   --  @return a new #microError or `NULL` if no error if found.
   --

   function micro_ErrorFromStatus
     (s : NATS.Low_Level.nats_status_h.natsStatus)
      return access microError  -- nats/nats.h:11333
   with
     Import        => True,
     Convention    => C,
     External_Name => "micro_ErrorFromStatus";

   --   returns the int code of the error.
   --
   --  @param err the error.
   --
   --  @return the int code.
   --

   function microError_Code
     (err : access microError) return int  -- nats/nats.h:11342
   with Import => True, Convention => C, External_Name => "microError_Code";

   --   destroys a #microError.
   --
   --  @param err the error.
   --

   procedure microError_Destroy (err : access microError)  -- nats/nats.h:11349
   with Import => True, Convention => C, External_Name => "microError_Destroy";

   --*
   --  @brief Returns the NATS status associated with the error.
   --
   --  @param err
   --
   --  @return the status
   --

   function microError_Status
     (err : access microError)
      return NATS.Low_Level.nats_status_h.natsStatus  -- nats/nats.h:11361
   with Import => True, Convention => C, External_Name => "microError_Status";

   --*
   --  @brief Returns a printable string with the error message.
   --
   --  This function outputs into a user-provided buffer, and returns a "`%s`-able"
   --  pointer to it.
   --
   --  @param err the error.
   --  @param buf the output buffer.
   --  @param len the capacity of the output buffer.
   --  @return `buf`
   --

   function microError_String
     (err : access microError;
      buf : Interfaces.C.Strings.chars_ptr;
      len : size_t) return Interfaces.C.Strings.chars_ptr  -- nats/nats.h:11375
   with Import => True, Convention => C, External_Name => "microError_String";

   --*
   --  @brief Wraps an existing #microError with a higher printf-like formatted
   --  message.
   --
   --  @warning The original error may be freed and should not be referred to after
   --  having been wrapped.
   --
   --  @param err the original error
   --  @param format the new message to prepend to the original error message.
   --  @param ...
   --
   --  @return a new, wrapped, error.
   --

   function microError_Wrapf
     (err    : access microError;
      format : Interfaces.C.Strings.chars_ptr  -- , ...
      ) return access microError  -- nats/nats.h:11391
   with Import => True, Convention => C, External_Name => "microError_Wrapf";

   --* @}
   -- end of microErrorFunctions
   --* \defgroup microClientFunctions microClient
   --
   --   @{
   --

   --*
   --  @brief Creates a new microservice client.
   --
   --  @param new_client received the pointer to the new client.
   --  @param nc a NATS connection.
   --  @param cfg for future use, use NULL for now.
   --
   --  @return a #microError if an error occurred.
   --

   function micro_NewClient
     (new_client : System.Address;
      nc         : access natsConnection;
      cfg        : access microClientConfig)
      return access microError  -- nats/nats.h:11410
   with Import => True, Convention => C, External_Name => "micro_NewClient";

   --*
   --  @brief Destroys a microservice client.
   --
   --  @param client the client to destroy.
   --

   procedure microClient_Destroy
     (client : access microClient)  -- nats/nats.h:11418
   with
     Import        => True,
     Convention    => C,
     External_Name => "microClient_Destroy";

   --*
   --  @brief Sends a request to a microservice and receives the response.
   --
   --  @param reply receives the pointer to the response NATS message. `reply` must
   --  be freed with #natsMsg_Destroy.
   --  @param client the client to use.
   --  @param subject the subject to send the request on.
   --  @param data the request data.
   --  @param data_len the request data length.
   --
   --  @return a #microError if an error occurred.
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
   --
   --   Functions to destroy miscellaneous objects.
   --   @{
   --

   --*
   --  @brief Destroys a #microServiceInfo object.
   --
   --  @param info the object to destroy.
   --

   procedure microServiceInfo_Destroy
     (info : in out ServiceInfo)  -- nats/nats.h:11449
   with
     Import        => True,
     Convention    => C,
     External_Name => "microServiceInfo_Destroy";

   --*
   --  @brief Destroys a #microServiceStats object.
   --
   --  @param stats the object to destroy.
   --

   procedure microServiceStats_Destroy
     (stats : in out ServiceStats)  -- nats/nats.h:11457
   with
     Import        => True,
     Convention    => C,
     External_Name => "microServiceStats_Destroy";
end NATS.Micro;
