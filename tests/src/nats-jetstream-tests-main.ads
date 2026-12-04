------------------------------------------------------------------------------
--  Nats.JetStream.Tests.Main
--
--  Canonical AUnit driver for the JetStream test case. Builds its own suite
--  (the shared Nats.Test_Harness.Suits builders are intentionally left
--  untouched) and maps the outcome onto the process exit status.
------------------------------------------------------------------------------
procedure NATS.JetStream.Tests.Main;
