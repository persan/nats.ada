with Ada.Finalization;
with System;
package NATS.Options is
   type Option is tagged limited private;

   --  Sets the URL to connect to.
   --
   --  Sets the URL of the `NATS Server` the client should try to connect to. The
   --  URL can contain optional user name and password. %-encoding is supported for
   --  entering special characters.
   --
   --  Some valid URLS:
   --
   --  - nats://localhost:4222
   --  - nats://user\@localhost:4222
   --  - nats://user:password\@localhost:4222
   --
   --  @see natsOptions_SetServers
   --  @see natsOptions_SetUserInfo
   --  @see natsOptions_SetToken
   --
   --  @param opts the pointer to the #natsOptions object.
   --  @param url the string representing the URL the connection should use to
   --  connect to the server.
   --
   --

   --  The above is for doxygen. The proper syntax for username/password
   --  is without the '\' character:
   --
   --  nats://localhost:4222
   --  nats://user@localhost:4222
   --  nats://user:password@localhost:4222
   --

   procedure SetURL (opts : in out Option; url : String);

   --  Set the list of servers to try to (re)connect to.
   --
   --  This specifies a list of servers to try to connect (or reconnect) to.
   --  Note that if you call #natsOptions_SetURL() too, the actual list will contain
   --  the one from #natsOptions_SetURL() and the ones specified in this call.
   --
   --  @see natsOptions_SetURL
   --  @see natsOptions_SetUserInfo
   --  @see natsOptions_SetToken
   --
   --  @param opts the pointer to the #natsOptions object.
   --  @param servers the array of strings representing the server URLs.
   --  @param serversCount the size of the array.
   --

   procedure SetServers
     (opts : in out Option; servers : System.Address; serversCount : Integer);

   --  Sets the user name/password to use when not specified in the URL.
   --
   --  Credentials are usually provided through the URL in the form:
   --  <c>nats://foo:bar\@localhost:4222</c>.<br>
   --  Until now, you could specify URLs in two ways, with #natsOptions_SetServers
   --  or #natsConnection_ConnectTo. The client library would connect (or reconnect)
   --  only to this given list of URLs, so if any of the server in the list required
   --  authentication, you were responsible for providing the appropriate credentials
   --  in the URLs.<br>
   --  <br>
   --  However, with cluster auto-discovery, the client library asynchronously receives
   --  URLs of servers in the cluster. These URLs do not contain any embedded credentials.
   --  <br>
   --  You need to use this function (or #natsOptions_SetToken) to instruct the client
   --  library to use those credentials when connecting to a server that requires
   --  authentication and for which there is no embedded credentials in the URL.
   --
   --  @see natsOptions_SetToken
   --  @see natsOptions_SetURL
   --  @see natsOptions_SetServers
   --
   --  @param opts the pointer to the #natsOptions object.
   --  @param user the user name to send to the server during connect.
   --  @param password the password to send to the server during connect.
   --

   procedure SetUserInfo
     (opts : in out Option; user : String; password : String);

   --  Sets the token to use when not specified in the URL.
   --
   --  Tokens are usually provided through the URL in the form:
   --  <c>nats://mytoken\@localhost:4222</c>.<br>
   --  Until now, you could specify URLs in two ways, with #natsOptions_SetServers
   --  or #natsConnection_ConnectTo. The client library would connect (or reconnect)
   --  only to this given list of URLs, so if any of the server in the list required
   --  authentication, you were responsible for providing the appropriate token
   --  in the URLs.<br>
   --  <br>
   --  However, with cluster auto-discovery, the client library asynchronously receives
   --  URLs of servers in the cluster. These URLs do not contain any embedded tokens.
   --  <br>
   --  You need to use this function (or #natsOptions_SetUserInfo) to instruct the client
   --  library to use this token when connecting to a server that requires
   --  authentication and for which there is no embedded token in the URL.
   --
   --  @see natsOptions_SetUserInfo
   --  @see natsOptions_SetURL
   --  @see natsOptions_SetServers
   --
   --  @param opts the pointer to the #natsOptions object.
   --  @param token the token to send to the server during connect.
   --

   procedure SetToken (opts : in out Option; token : String);

   --  Sets the tokenCb to use whenever a token is needed.
   --
   --  For use cases where setting a static token through the URL<br>
   --  or through #natsOptions_SetToken is not desirable.<br>
   --  <br>
   --  This function can be used to generate a token whenever the client needs one.<br>
   --  Some example of use cases: expiring token, credential rotation, ...
   --
   --  @see natsOptions_SetToken
   --
   --  @param opts the pointer to the #natsOptions object.
   --  @param tokenCb the tokenCb to use to generate a token to the server during connect.
   --  @param closure a pointer to an user defined object (can be `NULL`). See
   --  the #natsMsgHandler prototype.
   --
   type TokenHandler_Interface is limited interface;
   type TokenHandler_Access is access all TokenHandler_Interface'Class;
   function TokenHandler (Self : in out TokenHandler_Interface) return String
   is abstract;

   procedure SetTokenHandler
     (opts : in out Option; Handler : TokenHandler_Access);

   --  Indicate if the servers list should be randomized.
   --
   --  If 'noRandomize' is true, then the list of server URLs is used in the order
   --  provided by #natsOptions_SetURL() + #natsOptions_SetServers(). Otherwise, the
   --  list is formed in a random order.
   --
   --  @param opts the pointer to the #natsOptions object.
   --  @param noRandomize if `true`, the list will be used as-is.
   --

   procedure SetNoRandomize
     (opts : in out Option; noRandomize : Boolean := True);

   --  Sets the (re)connect process timeout.
   --
   --  This timeout, expressed in milliseconds, is used to interrupt a (re)connect
   --  attempt to a `NATS Server`. This timeout is used both for the low level TCP
   --  connect call, and for timing out the response from the server to the client's
   --  initial `PING` protocol.
   --
   --  @param opts the pointer to the #natsOptions object.
   --  @param timeout the time, in milliseconds, allowed for an individual connect
   --  (or reconnect) to complete.
   --
   --

   procedure SetTimeout (opts : in out Option; timeout : Duration);
   --  Sets the name.
   --
   --  This name is sent as part of the `CONNECT` protocol. There is no default name.
   --
   --  @param opts the pointer to the #natsOptions object.
   --  @param name the name to set.
   --

   procedure SetName (opts : in out Option; name : String);

   --  Sets the secure mode.
   --
   --  Indicates to the server if the client wants a secure (SSL/TLS) connection.
   --
   --  The default is `false`.
   --
   --  \warning Once this option is set and if this #natsOptions object is passed
   --  to any #natsConnection_Connect call, and connections are still active,
   --  any other modification of the options related to TLS/SSL will return
   --  #NATS_ILLEGAL_STATE. You either need to create a new #natsOptions object
   --  and reconfigure it from scratch, or wait for the last connection that uses
   --  this #natsOptions object to be destroyed before altering the configuration.
   --
   --  @param opts the pointer to the #natsOptions object.
   --  @param secure `true` for a secure connection, `false` otherwise.
   --

   procedure SetSecure (opts : in out Option; secure : Boolean := True);

   --  Performs TLS handshake first.
   --
   --  By default, the server will first send an INFO protocol in plain text
   --  to the client. After receiving this protocol, the client and server
   --  initiate the TLS handshake.
   --
   --  This option (and similar option exists in the server) changes this
   --  behavior and requires the TLS handshake to be performed before the
   --  INFO protocol is sent.
   --
   --  If the server is configured to require the client to perform
   --  the TLS handshake first, the client will fail to connect if
   --  not setting this option. Conversely, if the client is configured
   --  with this option but the server is not, the connection will fail.
   --
   --  \warning See warning in #natsOptions_SetSecure.
   --
   --  @param opts the pointer to the #natsOptions object.
   --

   procedure TLSHandshakeFirst (opts : in out Option);

   --  Allows concurrent TLS handshakes.
   --
   --  When creating a #natsOptions object and configuring it with SSL
   --  related options, an internal SSL context (`SSL_CTX`) is stored in
   --  the #natsOptions object. If this #natsOptions object is passed to
   --  multiple #natsConnection_Connect calls, the connections share this
   --  same `SSL_CTX` object.
   --
   --  Since those connections can connect (and reconnect) from different
   --  threads, the SSL handshake process is normally protected by a mutex
   --  that belongs to the shared #natsOptions object. It was historically
   --  done this way because a data race is reported (in some cases) if
   --  not the case, and since there was no warning to users that any
   --  SSL verification callback that would be set would need to be
   --  thread safe.
   --
   --  If there is no SSL verification callback (or they are known to be
   --  thread safe), this option can be used to let the library invoke
   --  the SSL handshake without the aforementioned mutex. This can improve
   --  performance since now multiple connections can happen concurrently
   --  instead of being serialized.
   --
   --  \warning The very first SSL handshake will be done under the protection
   --  of the mutex, which means other connections (that share the same
   --  #natsOptions object) will not be able to perform their SSL handshake
   --  until the very first is complete. This is because of OpenSSL internal
   --  initialization that is performed during the first handshake. Once that
   --  is done, other SSL handshakes will be done concurrently.
   --
   --  \note If each connection has its own configured #natsOptions, then there is
   --  no concurrency issue and the SSL handshakes are already performed concurrently,
   --  and therefore this option has no effect. Of course, if SSL verification
   --  callback is passed to different #natsOptions objects, then the callback
   --  has to be thread safe. Even without this option, the risk of data race
   --  would have already existed.
   --
   --  @param opts the pointer to the #natsOptions obbject.
   --

   procedure AllowConcurrentTLSHandshakes (opts : in out Option);

   --  Loads the trusted CA certificates from a file.
   --
   --  Loads the trusted CA certificates from a file.
   --
   --  Note that the certificates are added to a SSL context for this #natsOptions
   --  object at the time of this call, so possible errors while loading the
   --  certificates will be reported now instead of when a connection is created.
   --  You can get extra information by calling #nats_GetLastError.
   --
   --  \warning See warning in #natsOptions_SetSecure.
   --
   --  @param opts the pointer to the #natsOptions object.
   --  @param fileName the file containing the CA certificates.
   --
   --

   procedure LoadCATrustedCertificates
     (opts : in out Option; fileName : String);

   --  Loads the trusted CA certificates from a directory.
   --
   --  Loads the trusted CA certificates from a directory.
   --
   --  Note that the certificates are added to a SSL context for this #natsOptions
   --  object at the time of this call, so possible errors while loading the
   --  certificates will be reported now instead of when a connection is created.
   --  You can get extra information by calling #nats_GetLastError.
   --
   --  \warning See warning in #natsOptions_SetSecure.
   --
   --  @param opts the pointer to the #natsOptions object.
   --  @param path the path containing the CA certificates.
   --
   --

   procedure LoadCATrustedCertificatesPath
     (opts : in out Option; path : String);

   --  Sets the trusted CA certificates from memory.
   --
   --  Similar to #natsOptions_LoadCATrustedCertificates expect that instead
   --  of loading from file, this loads from the given memory location.
   --
   --  If more than one certificate need to be provided, they need to be
   --  concatenated. For instance:
   --
   --  \code{.unparsed}
   --  const char *certs =
   --    "-----BEGIN CERTIFICATE-----\n"
   --    "MIIGjzCCBHegAwIBAgIJAKT2W9SKY7o4MA0GCSqGSIb3DQEBCwUAMIGLMQswCQYD\n"
   --    (...)
   --    "-----END CERTIFICATE-----\n"
   --    "-----BEGIN CERTIFICATE-----\n"
   --    "MIIXyz...\n"
   --    (...)
   --    "-----END CERTIFICATE-----\n"
   --  \endcode
   --
   --  @see natsOptions_LoadCATrustedCertificates
   --
   --  \warning See warning in #natsOptions_SetSecure.
   --
   --  @param opts the pointer to the #natsOptions object.
   --  @param certificates the string containing the concatenated CA certificates.
   --

   procedure SetCATrustedCertificates
     (opts : in out Option; certificates : String);

   --  Loads the certificate chain from a file, using the given key.
   --
   --  The certificates must be in PEM format and must be sorted starting with
   --  the subject's certificate, followed by intermediate CA certificates if
   --  applicable, and ending at the highest level (root) CA.
   --
   --  The private key file format supported is also PEM.
   --
   --  See #natsOptions_LoadCATrustedCertificates regarding error reports.
   --
   --  \warning See warning in #natsOptions_SetSecure.
   --
   --  @param opts the pointer to the #natsOptions object.
   --  @param certsFileName the file containing the client certificates.
   --  @param keyFileName the file containing the client private key.
   --

   procedure LoadCertificatesChain
     (opts : in out Option; certsFileName : String; keyFileName : String);

   --  Loads the certificate chain and key from a file on every connection attempt.
   --
   --  Similar to #natsOptions_LoadCertificatesChain expect that instead of loading
   --  from file just once, the key and certificate is read on every connection attempt.
   --  This is useful when the certificate is renewed and the application
   --  needs to pick up the new certificate without restarting.
   --
   --  @see natsOptions_LoadCertificatesChain
   --
   --  \warning See warning in #natsOptions_SetSecure.
   --
   --  @param opts the pointer to the #natsOptions object.
   --  @param certsFileName the file containing the client certificates.
   --  @param keyFileName the file containing the client private key.
   --

   procedure LoadCertificatesChainDynamic
     (opts : in out Option; certsFileName : String; keyFileName : String);

   --  Sets the client certificate and key.
   --
   --  Similar to #natsOptions_LoadCertificatesChain expect that instead
   --  of loading from file, this loads from the given memory locations.
   --
   --  @see natsOptions_LoadCertificatesChain
   --
   --  \warning See warning in #natsOptions_SetSecure.
   --
   --  @param opts the pointer to the #natsOptions object.
   --  @param cert the memory location containing the client certificates.
   --  @param key the memory location containing the client private key.
   --

   procedure SetCertificatesChain
     (opts : in out Option; cert : String; key : String);

   --  Sets the list of available ciphers.
   --
   --  \note This function does not impact TLSv1.3 ciphersuites.
   --
   --  Sets the list of available ciphers.
   --  Check https://www.openssl.org/docs/man1.1.1/man1/ciphers.html for the
   --  proper syntax. Here is an example:
   --
   --  > "-ALL:HIGH"
   --
   --  See #natsOptions_LoadCATrustedCertificates regarding error reports.
   --
   --  \warning See warning in #natsOptions_SetSecure.
   --
   --  @param opts the pointer to the #natsOptions object.
   --  @param ciphers the ciphers suite.
   --

   procedure SetCiphers (opts : in out Option; ciphers : String);

   --  Sets the list of available ciphers for TLSv1.3.
   --
   --  Sets the list of available ciphers.
   --  Check https://www.openssl.org/docs/man1.1.1/man3/SSL_CTX_set_ciphersuites.html for the
   --  proper syntax. Here is an example:
   --
   --  > "TLS_AES_256_GCM_SHA384:TLS_CHACHA20_POLY1305_SHA256:TLS_AES_128_GCM_SHA256"
   --
   --  See #natsOptions_LoadCATrustedCertificates regarding error reports.
   --
   --  \warning See warning in #natsOptions_SetSecure.
   --
   --  @param opts the pointer to the #natsOptions object.
   --  @param ciphers the ciphers suite.
   --

   procedure SetCipherSuites (opts : in out Option; ciphers : String);

   --  Sets the server certificate's expected hostname.
   --
   --  If set, the library will check that the hostname in the server
   --  certificate matches the given `hostname`. This will occur when a connection
   --  is created, not at the time of this call.
   --
   --  \warning See warning in #natsOptions_SetSecure.
   --
   --  @param opts the pointer to the #natsOptions object.
   --  @param hostname the expected server certificate hostname.
   --

   procedure SetExpectedHostname (opts : in out Option; hostname : String);

   --  Switch server certificate verification.
   --
   --  By default, the server certificate is verified. You can disable the verification
   --  by passing <c>true</c> to this function.
   --
   --  \note Setting this to true will clear SSL verification callback set via natsOptions_SetSSLVerificationCallback().
   --
   --  \warning This is fine for tests but use with caution since this is not secure.
   --
   --  \warning See warning in #natsOptions_SetSecure.
   --
   --  @param opts the pointer to the #natsOptions object.
   --  @param skip set it to <c>true</c> to disable - or skip - server certificate verification.
   --

   procedure SkipServerVerification (opts : in out Option; skip : Boolean := True);

   --  EXPERIMENTAL Sets the certificate validation callback.
   --
   --  Sets a callback used to verify the SSL certificate.
   --
   --  \note Setting a callback will enable SSL verification if disabled via
   --  #natsOptions_SkipServerVerification.
   --
   --  \warning See warning in #natsOptions_SetSecure.
   --
   --  @param opts the pointer to the #natsOptions object.
   --  @param callback the custom SSL verification handler to invoke.
   --

   --  <<TODO>>
   --  procedure SetSSLVerificationCallback (opts : in out Option; callback : natsSSLVerifyCb);

   --  Sets the verbose mode.
   --
   --  Sets the verbose mode. If `true`, sends are echoed by the server with
   --  an `OK` protocol message.
   --
   --  The default is `false`.
   --
   --  @param opts the pointer to the #natsOptions object.
   --  @param verbose `true` for a verbose protocol, `false` otherwise.
   --

   procedure SetVerbose (opts : in out Option; verbose : Boolean := True);

   --  Sets the pedantic mode.
   --
   --  Sets the pedantic mode. If `true` some extra checks will be performed
   --  by the server.
   --
   --  The default is `false`
   --
   --  @param opts the pointer to the #natsOptions object.
   --  @param pedantic `true` for a pedantic protocol, `false` otherwise.
   --

   procedure SetPedantic (opts : in out Option; pedantic : Boolean := True);

   --  Sets the ping interval.
   --
   --  Interval, expressed in milliseconds, in which the client sends `PING`
   --  protocols to the `NATS Server`.
   --
   --  @param opts the pointer to the #natsOptions object.
   --  @param interval the interval, in milliseconds, at which the connection
   --  will send `PING` protocols to the server.
   --

   procedure SetPingInterval (opts : in out Option; interval : Duration);

   --  Sets the limit of outstanding `PING`s without corresponding `PONG`s.
   --
   --  Specifies the maximum number of `PING`s without corresponding `PONG`s (which
   --  should be received from the server) before closing the connection with
   --  the #NATS_STALE_CONNECTION status. If reconnection is allowed, the client
   --  library will try to reconnect.
   --
   --  @param opts the pointer to the #natsOptions object.
   --  @param maxPingsOut the maximum number of `PING`s without `PONG`s
   --  (positive number).
   --

   procedure SetMaxPingsOut (opts : in out Option; maxPingsOut : Positive);

   --  Indicates if the connection should abort on authentication error or not.
   --
   --  If set to true, client opts out of the default connect behavior of aborting
   --  subsequent reconnect attempts if server returns the same auth error twice
   --  (regardless of reconnect policy).
   --
   --  @param opts the pointer to the #natsOptions object.
   --  @param ignore `true` if the connection should stay opened when receiving
   --  authentication errors, `false` if it should close after two errors (default behavior).
   --

   procedure SetIgnoreAuthErrorAbort
     (opts : in out Option; ignore : Boolean := True);

   --  Sets the size of the internal read/write buffers.
   --
   --  Sets the size, in bytes, of the internal read/write buffers used for
   --  reading/writing data from a socket.
   --  If not specified, or the value is 0, the library will use a default value,
   --  currently set to 32KB.
   --
   --  @param opts the pointer to the #natsOptions object.
   --  @param ioBufSize the size, in bytes, of the internal buffer for read/write
   --  operations.
   --

   procedure SetIOBufSize (opts : in out Option; ioBufSize : Natural);

   --  Indicates if the connection will be allowed to reconnect.
   --
   --  Specifies whether or not the client library should try to reconnect when
   --  losing the connection to the `NATS Server`.
   --
   --  The default is `true`.
   --
   --  @param opts the pointer to the #natsOptions object.
   --  @param allow `true` if the connection is allowed to reconnect, `false`
   --  otherwise.
   --

   procedure SetAllowReconnect (opts : in out Option; allow : Boolean := True);

   --  Controls whether a generic server protocol error triggers a reconnect
   --  instead of permanently closing the connection.
   --
   --  When a `NATS Server` sends a generic `-ERR` on an established connection --
   --  for example `'Maximum Connections Exceeded'` when the server's connection
   --  limit is briefly hit -- the default behaviour is to call the closed callback
   --  and stop all reconnect attempts, regardless of
   --  #natsOptions_SetAllowReconnect() or #natsOptions_SetMaxReconnect() settings.
   --
   --  Setting this option to `true` changes that behaviour: the library treats
   --  such errors the same as a dropped connection and routes them through the
   --  normal reconnect path. The disconnected callback fires and the library
   --  attempts to reconnect according to the configured reconnect settings (see
   --  #natsOptions_SetMaxReconnect() and #natsOptions_SetReconnectWait()). With
   --  `maxReconnect` set to `-1` (unlimited retries) this means the client will
   --  keep retrying indefinitely until the server becomes reachable again.
   --
   --  \note This option only affects generic `-ERR` messages that are not
   --  otherwise handled. `'Stale Connection'` already triggers a reconnect
   --  unconditionally; authorization errors and permissions violations cause
   --  an immediate close regardless of this setting.
   --
   --  \note The default is `false`, preserving the original behaviour so that
   --  existing users are unaffected.
   --
   --  @param opts the pointer to the #natsOptions object.
   --  @param reconnect `true` to reconnect on generic protocol errors,
   --  `false` (default) to permanently close the connection.
   --
   --  @see natsOptions_SetAllowReconnect()
   --  @see natsOptions_SetMaxReconnect()
   --

   procedure SetReconnectOnProtocolError
     (opts : in out Option; reconnect : Boolean := True);

   --  Sets the maximum number of reconnect attempts.
   --
   --  Specifies the maximum number of reconnect attempts.
   --
   --  @param opts the pointer to the #natsOptions object.
   --  @param maxReconnect the maximum number of reconnects (positive number).
   --

   procedure SetMaxReconnect (opts : in out Option; maxReconnect : Positive);

   --  Sets the time between reconnect attempts.
   --
   --  Specifies how long to wait between two reconnect attempts from the same
   --  server. This means that if you have a list with S1,S2 and are currently
   --  connected to S1, and get disconnected, the library will immediately
   --  attempt to connect to S2. If this fails, it will go back to S1, and this
   --  time will wait for `reconnectWait` milliseconds since the last attempt
   --  to connect to S1.
   --
   --  @param opts the pointer to the #natsOptions object.
   --  @param reconnectWait the time, in milliseconds, to wait between attempts
   --  to reconnect to the same server.
   --

   procedure SetReconnectWait (opts : in out Option; reconnectWait : Duration);

   --  Set the upper bound of a random delay added to reconnect wait.
   --
   --  After a disconnect, the library will try to reconnect to any server URLs
   --  in its list (the URLs are either provided by the user or discovered through
   --  gossip protocol).
   --
   --  After the library failed to reconnect to every server in the list, it
   --  will wait for `reconnectWait` as specified with #natsOptions_SetReconnectWait().
   --  This option adds some random jitter to the reconnect wait delay.
   --
   --  This will help minimize the thundering herd phenomenon. For instance, suppose
   --  a server has 1000 connections, all were created at different times, but
   --  have the same reconnect wait option. If this server suddenly stops, then all
   --  connections will detect the failure and initiate a reconnect at the same time.
   --  The issue is even greater when those connections are TLS because of the added
   --  cost of the TLS handshake.
   --
   --  @see natsOptions_SetReconnectWait()
   --
   --  @param opts the pointer to the #natsOptions object.
   --  @param jitter the jitter in milliseconds for non TLS connections.
   --  @param jitterTLS the jitter in milliseconds for TLS connections.
   --

   procedure SetReconnectJitter
     (opts : in out Option; jitter : Duration; jitterTLS : Duration);

   --  Sets the handler to invoke when the library needs to wait before the next reconnect attempts.
   --
   --  This callback is invoked after the library tried every URL in the server list
   --  and failed to reconnect. It passes to the user the current number of attempts.
   --  This function shall return the amount of time the library will sleep before attempting
   --  to reconnect again.
   --
   --  It is strongly recommended that this value contains some jitter to prevent all
   --  connections to attempt reconnecting at the same time.
   --
   --  \note When using this approach, the reconnect wait as specified by #natsOptions_SetReconnectWait()
   --  is ignored.
   --
   --  @param opts the pointer to the #natsOptions object.
   --  @param cb the custom reconnect delay handler to invoke.
   --  @param closure a pointer to an user defined object (can be `NULL`). See
   --  the #natsCustomReconnectDelayHandler prototype.
   --
   --<<TODO>>
   --  procedure SetCustomReconnectDelay
   --  (opts    : in out Option;
   --   cb      : natsCustomReconnectDelayHandler;
   --   closure : System.Address);

   --  Sets the size of the backing buffer used during reconnect.
   --
   --  Sets the size, in bytes, of the backing buffer holding published data
   --  while the library is reconnecting. Once this buffer has been exhausted,
   --  publish operations will return the #NATS_INSUFFICIENT_BUFFER error.
   --  If not specified, or the value is 0, the library will use a default value,
   --  currently set to 8MB.
   --
   --  @param opts the pointer to the #natsOptions object.
   --  @param reconnectBufSize the size, in bytes, of the backing buffer for
   --  write operations during a reconnect.
   --

   procedure SetReconnectBufSize
     (opts : in out Option; reconnectBufSize : Natural);

   --  Sets the maximum number of pending messages per subscription.
   --
   --  Specifies the maximum number of inbound messages that can be buffered in the
   --  library, for each subscription, before inbound messages are dropped and
   --  #NATS_SLOW_CONSUMER status is reported to the #natsErrHandler callback (if
   --  one has been set).
   --
   --  @see natsOptions_SetErrorHandler()
   --
   --  @param opts the pointer to the #natsOptions object.
   --  @param maxPending the number of messages allowed to be buffered by the
   --  library before triggering a slow consumer scenario.
   --

   procedure SetMaxPendingMsgs (opts : in out Option; maxPending : Natural);

   --  Sets the maximum number of pending bytes per subscription.
   --
   --  Specifies the maximum number of inbound bytes that can be buffered in the
   --  library, for each subscription, before inbound messages are dropped and
   --  #NATS_SLOW_CONSUMER status is reported to the #natsErrHandler callback (if
   --  one has been set).
   --
   --  @see natsOptions_SetErrorHandler()
   --
   --  @param opts the pointer to the #natsOptions object.
   --  @param maxPending the number of bytes allowed to be buffered by the
   --  library before triggering a slow consumer scenario.
   --

   procedure SetMaxPendingBytes (opts : in out Option; maxPending : Natural);

   --  Sets the proxy connection handler.
   --
   --  Specifies the callback to invoke for proxy connection returning the socket to use.
   --
   --  @see natsProxyConnHandler
   --
   --  @param opts the pointer to the #natsOptions object.
   --  @param proxyConnHandler the proxy connection handler callback.
   --  @param closure a pointer to an user object that will be passed to
   --  the callback. `closure` can be `NULL`.

   --<<TODO>>
   --  procedure SetProxyConnHandler
   --  (opts             : in out Option;
   --   proxyConnHandler : natsProxyConnHandler;
   --   closure          : System.Address);

   --  Sets the error handler for asynchronous events.
   --
   --  Specifies the callback to invoke when an asynchronous error
   --  occurs. This is used by applications having only asynchronous
   --  subscriptions that would not know otherwise that a problem with the
   --  connection occurred.
   --
   --  @see natsErrHandler
   --
   --  @param opts the pointer to the #natsOptions object.
   --  @param errHandler the error handler callback.
   --  @param closure a pointer to an user object that will be passed to
   --  the callback. `closure` can be `NULL`.
   --

   --<<TODO>>
   --   procedure SetErrorHandler
   --  (opts       : in out Option;
   --   errHandler : natsErrHandler;
   --   closure    : System.Address);

   --  Sets the callback to be invoked when a connection to a server
   --         is permanently lost.
   --
   --  Specifies the callback to invoke when a connection is terminally closed,
   --  that is, after all reconnect attempts have failed (when reconnection is
   --  allowed).
   --
   --  @param opts the pointer to the #natsOptions object.
   --  @param closedCb the callback to be invoked when the connection is closed.
   --  @param closure a pointer to an user object that will be passed to
   --  the callback. `closure` can be `NULL`.
   --

   --<<TODO>>
   --  procedure SetClosedCB
   --  (opts     : in out Option;
   --   closedCb : natsConnectionHandler;
   --   closure  : System.Address);

   --  Sets the callback to be invoked when the connection to a server is
   --         lost.
   --
   --  Specifies the callback to invoke when a connection to the `NATS Server`
   --  is lost.
   --
   --  \warning Invocation of this callback is asynchronous, which means that
   --  the state of the connection may have changed when this callback is
   --  invoked.
   --
   --  @param opts the pointer to the #natsOptions object.
   --  @param disconnectedCb the callback to be invoked when a connection to
   --  a server is lost
   --  @param closure a pointer to an user object that will be passed to
   --  the callback. `closure` can be `NULL`.
   --

   --<<TODO>>
   --   procedure SetDisconnectedCB
   --  (opts           : in out Option;
   --   disconnectedCb : natsConnectionHandler;
   --   closure        : System.Address);

   --  Sets the callback to be invoked when the connection has reconnected.
   --
   --  Specifies the callback to invoke when the client library has successfully
   --  reconnected to a `NATS Server`.
   --
   --  \warning Invocation of this callback is asynchronous, which means that
   --  the state of the connection may have changed when this callback is
   --  invoked.
   --
   --  @param opts the pointer to the #natsOptions object.
   --  @param reconnectedCb the callback to be invoked when the connection to
   --  a server has been re-established.
   --  @param closure a pointer to an user object that will be passed to
   --  the callback. `closure` can be `NULL`.
   --

   --<<TODO>>
   --  procedure SetReconnectedCB
   --  (opts          : in out Option;
   --   reconnectedCb : natsConnectionHandler;
   --   closure       : System.Address);

   --  Sets the callback to be invoked when new servers are discovered.
   --
   --  Specifies the callback to invoke when the client library has been notified
   --  of one or more new `NATS Servers`.
   --
   --  \warning Invocation of this callback is asynchronous, which means that
   --  the state may have changed when this callback is invoked.
   --
   --  @param opts the pointer to the #natsOptions object.
   --  @param discoveredServersCb the callback to be invoked when new servers
   --  have been discovered.
   --  @param closure a pointer to an user object that will be passed to
   --  the callback. `closure` can be `NULL`.
   --

   --<<TODO>>
   --   procedure SetDiscoveredServersCB
   --  (opts                : in out Option;
   --   discoveredServersCb : natsConnectionHandler;
   --   closure             : System.Address);

   --  Sets if the library should ignore or not discovered servers.
   --
   --  By default, when a server joins a cluster, a client is notified
   --  of the new URL and added to the list so it can be used in case
   --  of a reconnect.
   --
   --  The servers can be configured to disable this gossip, however, if
   --  not done at the servers level, this option allows the discovered
   --  servers to be ignored.
   --
   --  @param opts the pointer to the #natsOptions object.
   --  @param ignore if discovered server should be ignored or not.
   --

   procedure SetIgnoreDiscoveredServers
     (opts : in out Option; ignore : Boolean := True);

   --  Sets the callback to be invoked when server enters lame duck mode.
   --
   --  Specifies the callback to invoke when the server notifies
   --  the connection that it entered lame duck mode, that is, going to
   --  gradually disconnect all its connections before shutting down. This is
   --  often used in deployments when upgrading NATS Servers.
   --
   --  \warning Invocation of this callback is asynchronous, which means that
   --  the state may have changed when this callback is invoked.
   --
   --  @param opts the pointer to the #natsOptions object.
   --  @param lameDuckCb the callback to be invoked when server enters
   --  lame duck mode.
   --  @param closure a pointer to an user object that will be passed to
   --  the callback. `closure` can be `NULL`.
   --

   --<<TODO>>
   --   procedure SetLameDuckModeCB
   --  (opts       : in out Option;
   --   lameDuckCb : natsConnectionHandler;
   --   closure    : System.Address);

   --  Sets the external event loop and associated callbacks.
   --
   --  If you want to use an external event loop, the `NATS` library will not
   --  create a thread to read data from the socket, and will not directly write
   --  data to the socket. Instead, the library will invoke those callbacks
   --  for various events.
   --
   --  @param opts the pointer to the #natsOptions object.
   --  @param loop the `void*` pointer to the external event loop.
   --  @param attachCb the callback invoked after the connection is connected,
   --  or reconnected.
   --  @param readCb the callback invoked when the event library should start or
   --  stop polling for read events.
   --  @param writeCb the callback invoked when the event library should start or
   --  stop polling for write events.
   --  @param detachCb the callback invoked when a connection is closed.
   --

   --<<TODO>>
   --   procedure SetEventLoop
   --  (opts     : in out Option;
   --   c_loop   : System.Address;
   --   attachCb : natsEvLoop_Attach;
   --   readCb   : natsEvLoop_ReadAddRemove;
   --   writeCb  : natsEvLoop_WriteAddRemove;
   --   detachCb : natsEvLoop_Detach);

   --  Switch on/off the use of a central message delivery thread pool.
   --
   --  Normally, each asynchronous subscriber that is created has its own
   --  message delivery thread. The advantage is that it reduces lock
   --  contentions, therefore improving performance.<br>
   --  However, if an application creates many subscribers, this is not scaling
   --  well since the process would use too many threads.
   --
   --  When a connection is created from a `nats_Options` that has enabled
   --  global message delivery, asynchronous subscribers from this connection
   --  will use a shared thread pool responsible for message delivery.
   --
   --  \note The message order per subscription is still guaranteed.
   --
   --  @see nats_SetMessageDeliveryPoolSize()
   --  @see \ref envVariablesGroup
   --
   --  @param opts the pointer to the #natsOptions object.
   --  @param global if `true`, uses the global message delivery thread pool,
   --  otherwise, each asynchronous subscriber will create their own message
   --  delivery thread.
   --

   procedure UseGlobalMessageDelivery
     (opts : in out Option; global : Boolean := True);

   --  Dictates the order in which host name are resolved during connect.
   --
   --  The library would previously favor IPv6 addresses during the connect process.
   --  <br>
   --  You can now change the order, or even exclude a family of addresses, using
   --  this option. Here is the list of possible values:
   --  <br>
   --  Value | Meaning
   -- ------|--------
   --  46 | try IPv4 first, if it fails try IPv6
   --  64 | try IPv6 first, if it fails try IPv4
   --  4 | use only IPv4
   --  6 | use only IPv6
   --  0 | any family, no specific order
   --
   --  \note If this option is not set, or you specify `0` for the order, the
   --  library will use the first IP (based on the DNS configuration) for which
   --  a successful connection can be made.
   --
   --  @param opts the pointer to the #natsOptions object.
   --  @param order a string representing the order for the IP resolution.
   --

   procedure IPResolutionOrder (opts : in out Option; order : Integer);

   --  Sets if Publish calls should send data right away.
   --
   --  For throughput performance, the client library tries by default to buffer
   --  as much data as possible before sending it over TCP.
   --
   --  Setting this option to `true` will make Publish calls send the
   --  data right away, reducing latency, but also throughput.
   --
   --  A good use-case would be a connection used to solely send replies.
   --  Imagine, a requestor sending a request, waiting for the reply before
   --  sending the next request.<br>
   --  The replier application will send only one reply at a time (since
   --  it will not receive the next request until the requestor receives
   --  the reply).<br>
   --  In such case, it makes sense for the reply to be sent right away.
   --
   --  The alternative would be to call #natsConnection_Flush(),
   --  but this call requires a round-trip with the server, which is less
   --  efficient than using this option. Setting the flusher wait to `0`
   --  (see #natsOptions_SetFlusherWaitMicros()) avoids the round-trip too,
   --  but the data is still handed to the flusher thread, so each publish
   --  costs a thread wake-up before it reaches the socket. With this option
   --  the publishing thread writes the data itself.
   --
   --  Note that the Request() call already automatically sends the request
   --  as fast as possible, there is no need to set an option for that.
   --
   --  @param opts the pointer to the #natsOptions object.
   --  @param sendAsap a boolean indicating if published data should be
   --  sent right away or be buffered.
   --

   procedure SetSendAsap (opts : in out Option; sendAsap : Boolean := True);

   --  Sets the maximum time the flusher thread waits to accumulate data.
   --
   --  When data is published, the library buffers it and signals a flusher
   --  thread that writes it to the socket. When writes are frequent, the
   --  flusher waits a little before flushing so that more data can be
   --  accumulated and sent in fewer system calls, improving throughput of
   --  small messages at the expense of latency.
   --
   --  This option controls the maximum duration of that wait, expressed
   --  in **microseconds** (unlike other time-based options, which are
   --  expressed in milliseconds). The default is 1000 (1 millisecond).
   --
   --  The wait only applies when the connection is busy: writes continue to
   --  come in after the flusher is signaled, and a
   --  flush occurred within the last `flusherWaitUs` microseconds. A lone
   --  pending write is always flushed right away, so sparse traffic and a
   --  single synchronous request/reply loop do not pay the
   --  accumulation delay.
   --
   --  Setting this option to `0` makes the flusher flush as soon as it is
   --  signaled, regardless of activity, which minimizes latency in all
   --  cases, but can significantly reduce the maximum throughput of small
   --  messages published from a tight loop (more system calls, each writing
   --  less data). The default adaptive behavior provides the same latency
   --  benefit for sparse and request/reply style traffic without that
   --  throughput cost, so `0` is rarely needed.
   --
   --  \note This option has no effect if #natsOptions_SetSendAsap is set to
   --  `true`, since in that case the flusher thread is not used.
   --
   --  \note The value that yields the highest throughput depends on the
   --  machine, the message size and the publishing pattern - in our
   --  benchmarks the best value moved between 250 and 1000 microseconds
   --  across different hosts. Applications that need both maximum throughput
   --  and minimal latency should benchmark their own workload rather
   --  than assume the default is optimal.
   --
   --  \warning On Windows, waits have millisecond granularity: positive values
   --  are rounded up to the nearest millisecond, so any value between `1` and
   --  `1000` behaves like `1000` - tuning below 1 millisecond has no effect on
   --  Windows. A value of `0` fully applies on all platforms.
   --
   --  @param opts the pointer to the #natsOptions object.
   --  @param flusherWaitUs the maximum accumulation wait, in microseconds.
   --  Must be `>= 0`.
   --

   procedure SetFlusherWaitMicros
     (opts : in out Option; FlusherWait : Duration);

   --  Switches the use of old style requests.
   --
   --  Setting `useOldStyle` to `true` forces the request calls to use the original
   --  behavior, which is to create a new inbox, a new subscription on that inbox
   --  and set auto-unsubscribe to 1.
   --
   --  @param opts the pointer to the #natsOptions object.
   --  @param useOldStyle a boolean indicating if old request style should be used.
   --

   procedure UseOldRequestStyle (opts : in out Option; useOldStyle : Boolean := True);

   --  Fails pending requests on disconnect event.
   --
   --  If this option is enabled, all pending #natsConnection_Request() family
   --  calls will fail with the #NATS_CONNECTION_DISCONNECTED status.
   --
   --  \note This does not apply to requests from connections that use the
   --  old style requests.
   --
   --  @see natsOptions_UseOldRequestStyle
   --
   --  @param opts the pointer to the #natsOptions object.
   --  @param failRequests a boolean indicating if pending requests should fail
   --  when a disconnect event occurs.
   --

   procedure SetFailRequestsOnDisconnect
     (opts : in out Option; failRequests : Boolean := True);

   --  Sets if connection receives its own messages.
   --
   --  This configures whether the server will echo back messages
   --  that are sent on this connection if there is also matching subscriptions.
   --
   --  Set this to `true` to prevent the server from sending back messages
   --  produced by this connection. The default is false, that is, messages
   --  originating from this connection will be sent by the server if the
   --  connection has matching subscriptions.
   --
   --  \note This is supported on servers >= version 1.2.0. Calling
   --  #natsConnection_Connect() with the option set to `true` to server below
   --  this version will return the `NATS_NO_SERVER_SUPPORT` error.
   --
   --  @param opts the pointer to the #natsOptions object.
   --  @param noEcho a boolean indicating if sent messages can be delivered back
   --  to this connection or not.
   --

   procedure SetNoEcho (opts : in out Option; noEcho : Boolean := True);

   --  Indicates if initial connect failure should be retried or not.
   --
   --  By default, #natsConnection_Connect() attempts to connect to a server
   --  specified in provided list of servers. If it cannot connect and the list has been
   --  fully tried, the function returns an error.
   --
   --  This option is used to changed this default behavior.
   --
   --  If `retry` is set to `true` and connection cannot be established right away, the
   --  library will attempt to connect based on the reconnect attempts
   --  and delay settings.
   --
   --  \note The connect retry logic uses reconnect settings even if #natsOptions_SetAllowReconnect()
   --  has been set to false. In other words, a failed connect may be retried even though
   --  a reconnect will not be allowed should the connection to the server be lost
   --  after initial connect.
   --
   --  The behavior will then depend on the value of the `connectedCb` parameter:
   --
   --  * If `NULL`, then the call blocks until it can connect
   --  or exhausts the reconnect attempts.
   --
   --  * If not `NULL`, and no connection can be immediately
   --  established, the #natsConnection_Connect() calls returns #NATS_NOT_YET_CONNECTED
   --  to indicate that no connection is currently established, but will
   --  try asynchronously to connect using the reconnect attempts/delay settings. If
   --  the connection is later established, the specified callback will be
   --  invoked. If no connection can be made and the retry attempts are exhausted,
   --  the callback registered with #natsOptions_SetClosedCB(), if any, will be
   --  invoked.
   --
   --  \note If #natsConnection_Connect() returns `NATS_OK` (that is, a connection to
   --  a `NATS Server` was established in that call), then the `connectedCb` callback
   --  will not be invoked.
   --
   --  If `retry` is set to false, #natsConnection_Connect() behaves as originally
   --  designed, that is, returns an error and no connection object if failing to connect
   --  to any server in the list.
   --
   --  \note The `connectedCb` parameter is ignored and set to `NULL` in the options object
   --  when `retry` is set to `false`.
   --
   --  @see natsOptions_SetMaxReconnect()
   --  @see natsOptions_SetReconnectWait()
   --  @see natsOptions_SetClosedCB()
   --
   --  @param opts the pointer to the #natsOptions object.
   --  @param retry a boolean indicating if a failed connect should be retried.
   --  @param connectedCb if `retry` is true and this is not `NULL`, then the
   --  connect may be asynchronous and this callback will be invoked if the connect
   --  succeeds.
   --  @param closure a pointer to an user object that will be passed to the callback. `closure` can be `NULL`.
   --

   --<<TODO>>
   --  procedure SetRetryOnFailedConnect
   --    (opts        : in out Option;
   --     retry       : Boolean;
   --     connectedCb : natsConnectionHandler;
   --     closure     : System.Address);

   --  Connection-event handler interfaces (see also SetClosedCB below).
   --
   --  The C library invokes these callbacks from its own threads; the
   --  handler objects must stay alive for the lifetime of the connection.
   --
   --  Invoked when an asynchronous connect (retry-on-failed-connect)
   --  succeeds. Not invoked when the connect call itself returned Ok.
   type Connected_Handler is limited interface;
   procedure On_Connected
     (This : in out Connected_Handler; Url : String) is null;
   type Connected_Handler_Access is access all Connected_Handler'Class;

   --  Invoked when the connection is terminally closed (after all
   --  reconnect attempts failed, when reconnection is allowed).
   type Closed_Handler is limited interface;
   procedure On_Closed
     (This : in out Closed_Handler; Error : String) is null;
   type Closed_Handler_Access is access all Closed_Handler'Class;

   --  Instructs the library to retry a failed initial connect using the
   --  reconnect attempts / delay settings. With `Connected` null the
   --  connect call blocks until it succeeds or exhausts the attempts; with
   --  a handler the call may return Nats.Not_Yet_Connected and the handler
   --  is invoked when (if) the connect succeeds asynchronously.
   procedure Set_Retry_On_Failed_Connect
     (opts : in out Option; retry : Boolean := True;
      Connected : Connected_Handler_Access := null);

   --  Registers the handler invoked when the connection is terminally
   --  closed; pass null to clear a previously registered handler.
   procedure Set_Closed_CB
     (opts : in out Option; Handler : Closed_Handler_Access);

   --  Sets the callbacks to fetch user JWT and sign server's nonce.
   --
   --  Any time the library creates a TCP connection to the server, the server
   --  in response sends an `INFO` protocol. That `INFO` protocol, for NATS Server
   --  at v2.0.0+, may include a `nonce` for the client to sign.
   --
   --  If this option is set, the library will invoke the two handlers to fetch
   --  the user JWT and sign the server's nonce.
   --
   --  This is an option that will be used only by users that are able to
   --  sign using Ed25519 (public-key signature system). Most users will probably
   --  prefer the user of #natsOptions_SetUserCredentialsFromFiles().
   --
   --  \note natsOptions_SetUserCredentialsCallbacks() and natsOptions_SetNKey()
   --  are mutually exclusive. Calling this function will remove the NKey and
   --  replace the signature handler, that was set with natsOptions_SetNKey(),
   --  with this one.
   --
   --  @see natsUserJWTHandler
   --  @see natsSignatureHandler
   --  @see natsOptions_SetUserCredentialsFromFiles()
   --
   --  @param opts the pointer to the #natsOptions object.
   --  @param ujwtCB the callback to invoke to fetch the user JWT.
   --  @param ujwtClosure the closure that will be passed to the `ujwtCB` callback.
   --  @param sigCB the callback to invoke to sign the server nonce.
   --  @param sigClosure the closure that will be passed to the `sigCB` callback.
   --

   --<<TODO>>
   --   procedure SetUserCredentialsCallbacks
   --  (opts        : in out Option;
   --   ujwtCB      : natsUserJWTHandler;
   --   ujwtClosure : System.Address;
   --   sigCB       : natsSignatureHandler;
   --   sigClosure  : System.Address);

   --  Sets the file(s) to use to fetch user JWT and seed required to sign nonce.
   --
   --  This is a convenient option that specifies the files(s) to use to fetch
   --  the user JWT and the user seed to be used to sign the server's nonce.
   --
   --  The `userOrChainedFile` contains the user JWT token and possibly the user
   --  NKey seed. Note the format of this file:
   --
   --  \code{.unparsed}
   -- -----BEGIN NATS USER JWT-----
   --  ...an user JWT token...
   -- ------END NATS USER JWT------
   --
   --  ************************* IMPORTANT *************************
   --  NKEY Seed printed below can be used to sign and prove identity.
   --  NKEYs are sensitive and should be treated as secrets.
   --
   -- -----BEGIN USER NKEY SEED-----
   --  SU...
   -- ------END USER NKEY SEED------
   --  \endcode
   --
   --  The `---BEGIN NATS USER JWT---` header is used to detect where the user
   --  JWT is in this file.
   --
   --  If the file does not contain the user NKey seed, then the `seedFile` file
   --  name must be specified and must contain the user NKey seed.
   --
   --  \note natsOptions_SetUserCredentialsFromFiles() and natsOptions_SetNKey()
   --  are mutually exclusive. Calling this function will remove the NKey and
   --  replace the signature handler, that was set with natsOptions_SetNKey(),
   --  with an internal one that will handle the signature.
   --
   --  @param opts the pointer to the #natsOptions object.
   --  @param userOrChainedFile the name of the file containing the user JWT and
   --  possibly the user NKey seed.
   --  @param seedFile the name of the file containing the user NKey seed.
   --

   procedure SetUserCredentialsFromFiles
     (opts : in out Option; userOrChainedFile : String; seedFile : String);

   --  Sets JWT handler and handler to sign nonce that uses seed.
   --
   --  This function acts similarly to natsOptions_SetUserCredentialsFromFiles() but reads from memory instead
   --  from a file. Also it assumes that `jwtAndSeedContent` contains both the JWT and NKey seed.
   --
   --  As for the format, see natsOptions_SetUserCredentialsFromFiles() documentation.
   --
   --  @see natsOptions_SetUserCredentialsFromFiles()
   --
   --  @param opts the pointer to the #natsOptions object.
   --  @param jwtAndSeedContent string containing user JWT and user NKey seed.
   --

   procedure SetUserCredentialsFromMemory
     (opts : in out Option; jwtAndSeedContent : String);

   --  Sets the NKey public key and signature callback.
   --
   --  Any time the library creates a TCP connection to the server, the server
   --  in response sends an `INFO` protocol. That `INFO` protocol, for NATS Server
   --  at v2.0.0+, may include a `nonce` for the client to sign.
   --
   --  If this option is set, the library will add the NKey public key `pubKey`
   --  to the `CONNECT` protocol along with the server's nonce signature resulting
   --  from the invocation of the signature handler `sigCB`.
   --
   --  \note natsOptions_SetNKey() and natsOptions_SetUserCredentialsCallbacks()
   --  or natsOptions_SetUserCredentialsFromFiles() are mutually exclusive.
   --  Calling this function will remove the user JWT callback and replace the
   --  signature handler, that was set with one of the user credentials options,
   --  with this one.
   --
   --  @see natsSignatureHandler
   --
   --  @param opts the pointer to the #natsOptions object.
   --  @param pubKey the user NKey public key.
   --  @param sigCB the callback to invoke to sign the server nonce.
   --  @param sigClosure the closure that will be passed to the `sigCB` callback.
   --

   --<<TODO>>
   --   procedure SetNKey
   --  (opts       : in out Option;
   --   pubKey     : String;
   --   sigCB      : natsSignatureHandler;
   --   sigClosure : System.Address);

   --  Sets the NKey public key and its seed file.
   --
   --  Any time the library creates a TCP connection to the server, the server
   --  in response sends an `INFO` protocol. That `INFO` protocol, for NATS Server
   --  at v2.0.0+, may include a `nonce` for the client to sign.
   --
   --  If this option is set, the library will add the NKey public key `pubKey`
   --  to the `CONNECT` protocol along with the server's nonce signature signed
   --  using the private key from the provided seed file. The library takes care
   --  of clearing the memory holding the private key read from the file as soon
   --  as it is no longer needed.
   --
   --  \note natsOptions_SetNKeyFromSeed() and natsOptions_SetUserCredentialsCallbacks()
   --  or natsOptions_SetUserCredentialsFromFiles() are mutually exclusive.
   --  Calling this function will remove the user JWT callback and replace the
   --  signature handler, that was set with one of the user credentials options,
   --  with this one.
   --
   --  @see natsSignatureHandler
   --
   --  @param opts the pointer to the #natsOptions object.
   --  @param pubKey the user NKey public key.
   --  @param seedFile the name of the file containing the user NKey seed.
   --

   procedure SetNKeyFromSeed
     (opts : in out Option; pubKey : String; seedFile : String);

   --  Sets the write deadline.
   --
   --  If this is set, the socket is set to non-blocking mode and
   --  write will have a deadline set. If the deadline is reached,
   --  the write call will return an error which will translate
   --  to publish calls, or any library call trying to send data
   --  to the server, to possibly fail.
   --
   --  @param opts the pointer to the #natsOptions object.
   --  @param deadline the write deadline expressed in milliseconds.
   --  If set to 0, it means that there is no deadline and socket
   --  is in blocking mode.
   --

   procedure SetWriteDeadline (opts : in out Option; deadline : Duration);

   --  Enable/Disable the "no responders" feature.
   --
   --  By default, when a connection to a NATS Server v2.2.0+ is made,
   --  the library signals to the server that it supports the "no responders"
   --  feature, which means that if a request is made, and there are
   --  no subscriptions on the request subject (no responders), then
   --  the server sends back an empty message with the header "Status"
   --  and value "503". The request APIs capture this message and
   --  instead return a #NATS_NO_RESPONDERS status, instead of waiting
   --  for the timeout to occur and return #NATS_TIMEOUT.
   --
   --  In case where users set up their own asynchronous subscription
   --  on the reply subject and publish the request with #natsConnection_PublishRequest
   --  and the like, then the message callback may be invoked with this
   --  "no responders" message, which can be checked with #natsMsg_IsNoResponders.
   --
   --  However, if users don't want to have to deal with that, it is
   --  possible to instruct the server to disable this feature for
   --  a given connection. If that is the case, requests will behave
   --  as with pre-v2.2.0 servers, in that the request will timeout
   --  when there are no responders.
   --
   --  \note This function is to disable the feature that is normally
   --  enabled by default. Passing `false` means that it would enable
   --  it again if you had previously disable the option. However, the
   --  feature may still be disabled when connecting to a server that
   --  does not support it.
   --
   --  @see natsMsg_IsNoResponders()
   --
   --  @param opts the pointer to the #natsOptions object.
   --  @param disabled the boolean to indicate if the feature should be
   --  disabled or not.
   --

   procedure DisableNoResponders
     (opts : in out Option; disabled : Boolean := True);

   --  Sets a custom inbox prefix
   --
   --  The default inbox prefix is "_INBOX", but you can change it
   --  using this option. This can be useful when setting permissions
   --  and/or with import/exports across different accounts.
   --
   --  The prefix must be a valid subject and not contain any of the
   --  wildcards tokens `*` nor `>`.
   --
   --  To clear the custom inbox prefix, call this function with `NULL`
   --  or the empty string.
   --
   --  @param opts the pointer to the #natsOptions object.
   --  @param inboxPrefix the desired inbox prefix.
   --

   procedure SetCustomInboxPrefix (opts : in out Option; inboxPrefix : String);

   --  Sets a custom padding when allocating buffer for incoming messages
   --
   --  By default library allocates natsMsg with payload buffer size
   --  equal to payload size. Sometimes it can be useful to add some
   --  padding to the end of the buffer which can be tweaked using
   --  this option.
   --
   --  To clear the custom message buffer padding, call this function with 0.
   --  Changing this option has no effect on existing NATS connections.
   --
   --  @param opts the pointer to the #natsOptions object.
   --  @param paddingSize the desired inbox prefix.
   --

   procedure SetMessageBufferPadding
     (opts : in out Option; paddingSize : Natural);

   --  Destroys a #natsOptions object.
   --
   --  Destroys the natsOptions object, freeing used memory. See the note in
   --  the natsOptions_Create() call.
   --
   --  @param opts the pointer to the #natsOptions object to destroy.
   --

   function GetImpl (Opts : Option) return NATSOptions_Access;
private
   type Option is new Ada.Finalization.Limited_Controlled with record
      Impl : NATSOptions_Access;
   end record;
   procedure Initialize (opts : in out Option);
   procedure Finalize (opts : in out Option);
end NATS.Options;
