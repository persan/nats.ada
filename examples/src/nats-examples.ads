with Ada.Command_Line;
with Ada.Directories;
with GNATCOLL;
with GNATCOLL.Opt_Parse;
with Ada.Strings.Unbounded;
with Ada.Calendar;

package NATS.Examples is
   package Args is
      use Ada.Strings.Unbounded;
      use GNATCOLL.Opt_Parse;
      Command_Name : constant String :=
        Ada.Directories.Simple_Name (Ada.Command_Line.Command_Name);

      Parser : GNATCOLL.Opt_Parse.Argument_Parser :=
        GNATCOLL.Opt_Parse.Create_Argument_Parser
          (Help => f"Help for {Command_Name}.", Command_Name => Command_Name);

      Default_URL : constant Unbounded_String :=
        To_Unbounded_String ("nats://localhost:4222");
      package Url is new
        GNATCOLL.Opt_Parse.Parse_Option
          (Parser      => Parser,
           Long        => "--url",
           Arg_Type    => Unbounded_String,
           Default_Val => Default_URL,
           Usage_Text  => f"URL to NATS Server  default is: {Default_URL}");

      Default_Subject : constant Unbounded_String :=
        To_Unbounded_String ("foo");
      package Subject is new
        GNATCOLL.Opt_Parse.Parse_Option
          (Parser      => Parser,
           Long        => "--subject",
           Arg_Type    => Unbounded_String,
           Default_Val => Default_Subject,
           Usage_Text  => f"Subject,  default is: {Default_Subject}");

      Default_Payload : constant Unbounded_String :=
        To_Unbounded_String ("foo");
      package Payload is new
        GNATCOLL.Opt_Parse.Parse_Option
          (Parser      => Parser,
           Long        => "--subject",
           Arg_Type    => Unbounded_String,
           Default_Val => Default_Payload,
           Usage_Text  => f"Payload,  default is: {Default_Payload}");

      function Convert (S : String) return Natural
      is (Natural'Value (S));
      Default_Count : constant Natural := 10;
      package Count is new
        GNATCOLL.Opt_Parse.Parse_Option
          (Parser      => Parser,
           Long        => "--count",
           Arg_Type    => Natural,
           Default_Val => Default_Count,
           Usage_Text  => f"Payload,  default is: {Default_Count}");
      Default_Name  : constant Unbounded_String := To_Unbounded_String ("foo");

      package Name is new
        GNATCOLL.Opt_Parse.Parse_Option
          (Parser      => Parser,
           Long        => "--name",
           Arg_Type    => Unbounded_String,
           Default_Val => Default_Name,
           Usage_Text  => f"Payload,  default is: {Default_Name}");

      package Print is new
        Parse_Flag
          (Parser => Parser,
           Short  => "-p",
           Long   => "--print",
           Help   => "Whether the tool should bve verbose");

      package Trace is new
        Parse_Flag
          (Parser => Parser,
           Short  => "-t",
           Long   => "--trace",
           Help   => "Log all exceptions to standard output");

      package Sync is new
        Parse_Flag
          (Parser => Parser,
           Short  => "-p",
           Long   => "--sync",
           Help   => "Whether the tool should be quiet or not");

      function Convert (S : String) return Duration
      is (Duration'Value (S));
      Default_Timeout : constant Duration := Duration'Last;
      package Timeout is new
        GNATCOLL.Opt_Parse.Parse_Option
          (Parser      => Parser,
           Long        => "--timeout",
           Arg_Type    => Duration,
           Default_Val => Default_Timeout,
           Usage_Text  => f"Timeout,  in duration default is: infinite");

      --  JetStream examples (js_pub, js_sub) get their stream/consumer
      --  names from here; declaring the options OUTSIDE of this package
      --  (against this Parser) crashes at program exit inside the
      --  GNATCOLL.Opt_Parse finalization, so keep all options here.
      Default_Stream : constant Unbounded_String :=
        To_Unbounded_String ("jetstream_ada");
      package Stream is new
        GNATCOLL.Opt_Parse.Parse_Option
          (Parser      => Parser,
           Long        => "--stream",
           Arg_Type    => Unbounded_String,
           Default_Val => Default_Stream,
           Usage_Text  => f"Stream name, default is: {Default_Stream}");

      Default_Durable : constant Unbounded_String :=
        To_Unbounded_String ("jetstream_ada_dur");
      package Durable is new
        GNATCOLL.Opt_Parse.Parse_Option
          (Parser      => Parser,
           Long        => "--durable",
           Arg_Type    => Unbounded_String,
           Default_Val => Default_Durable,
           Usage_Text  => f"Durable consumer name, default is: "
                          & "{Default_Durable}");

   end Args;
   procedure Print_Perf
     (Label : String; Count : Natural; Start : Ada.Calendar.Time);
   --  Prints "<Label> N messages in X milliseconds (Y msgs/sec)", like
   --  printPerf() in examples.h.
end NATS.Examples;
