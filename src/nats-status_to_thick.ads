--  Nats.Status.Internal -- internal conversion between the thin-layer
--  `natsStatus` and the thick `Nats.Status_Code`. This is an implementation
--  detail: thick package BODIES `with` it to convert the status returned by
--  C calls. It is not part of the user-facing API and may expose the thin
--  types in this (non-user-facing) spec.
with NATS.Low_Level.nats_status_h;

private function NATS.Status_To_Thick
  (S : NATS.Low_Level.nats_status_h.natsStatus)
     return NATS.Status_Code;
