with Ada.Command_Line;
with Ada.Directories;
with GNATCOLL;
with GNATCOLL.Opt_Parse;
with Ada.Strings.Unbounded;
with Ada.Calendar;
with Interfaces;
with NATS.Connections;
with NATS.KV;
with NATS.Messages;
with NATS.Options;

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

   ---------------------------------------------------------------------
   --  Demo handler objects for the asynctimeout.c / connect.c ports.
   --
   --  The C examples use static callbacks; the Ada ports need handler
   --  objects whose accessibility level matches the handler-access types
   --  of the thick API, i.e. library level.
   ---------------------------------------------------------------------

   use Ada.Calendar;

   --  Shared state between the library's delivery thread and the main
   --  task of the asynctimeout port (the C example notes it should use a
   --  mutex and skips it "for demo purposes"; Ada gives us the real thing
   --  for free).
   protected AT_State is
      procedure Msg;
      --  One message was received.

      procedure Timed_Out;
      --  The subscription timed out.

      function Done (Total : Natural) return Boolean;
      --  True when Timed_Out happened, or Total messages were received.
   private
      Count     : Natural := 0;
      Expired : Boolean := False;
   end AT_State;

   type AT_Handler is new Connections.Handler with null record;
   overriding
   procedure On_Data (This : in out AT_Handler; Msg : Messages.Message);
   overriding
   procedure On_Error
     (This : in out AT_Handler; Code : Status_Code; Text : String);
   AT_Events : aliased AT_Handler;

   --  connect.c: the closed handler prints the last connection error.
   type Connect_Closed_Handler is new Options.Closed_Handler
   with null record;
   overriding
   procedure On_Closed
     (This : in out Connect_Closed_Handler; Error : String);
   Connect_Closed : aliased Connect_Closed_Handler;

   --  connect.c: the subscriber prints and counts the received messages.
   type Connect_Sub_Handler is new Connections.Handler with null record;
   overriding
   procedure On_Data
     (This : in out Connect_Sub_Handler; Msg : Messages.Message);
   Connect_Sub : aliased Connect_Sub_Handler;
   function Connect_Count return Natural;

   --  kv-get-async.c: the async-get callbacks run on library threads and
   --  must not block, so they only push the outcome on this protected FIFO
   --  (the Ada stand-in for the C example's mutex/condvar work queue); the
   --  main task pops and prints. On success the bridge hands a transient
   --  entry: the text payload is copied at push time.
   type KV_Get_Result is record
      Valid : Boolean := False;
      Key   : Ada.Strings.Unbounded.Unbounded_String;
      Rev   : Interfaces.Unsigned_64 := 0;
      Value : Ada.Strings.Unbounded.Unbounded_String;
      Code  : Status_Code := NATS.Not_Found;
   end record;
   type KV_Result_Array is array (1 .. 256) of KV_Get_Result;

   protected Results_Queue is
      procedure Push
        (Key : String; Revision : Interfaces.Unsigned_64; Val : String;
         Code : Status_Code);
      entry Pop (Out_It : out KV_Get_Result);
   private
      Slots   : KV_Result_Array;
      Head    : Natural := 0;   -- next slot to pop
      Tail    : Natural := 0;   -- next free slot
      Pending : Natural := 0;   -- items in the queue
   end Results_Queue;

   --  The demo async-get handler (library level: the C closures point at
   --  it, so it must outlive the main procedure's declarative part).
   type KV_Get_Handler is new NATS.KV.Get_Handler with null record;
   overriding
   procedure On_Get
     (This     : in out KV_Get_Handler;
      Key      : String;
      E        : NATS.KV.Kv_Entry;
      Code     : Status_Code);
   KV_Get : aliased KV_Get_Handler;

end NATS.Examples;
