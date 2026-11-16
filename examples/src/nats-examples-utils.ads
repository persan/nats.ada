--  Nats.Examples.Utils -- shared helpers for the ports of the nats.c
--  root examples (the ones built on examples.h): command-line parsing
--  and performance reporting. The C programs share the globals of
--  examples.h; the Ada ports pass the values explicitly.
with Ada.Calendar;

package Nats.Examples.Utils is


   procedure Print_Perf
     (Label : String; Count : Natural; Start : Ada.Calendar.Time);
   --  Prints "<Label> N messages in X milliseconds (Y msgs/sec)", like
   --  printPerf() in examples.h.

end Nats.Examples.Utils;
