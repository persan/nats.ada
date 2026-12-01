with Ada.Long_Integer_Text_IO;
with Ada.Text_IO; use Ada.Text_IO;

with GNAT.Source_Info;
with NATS.Connections;
with NATS.Messages;
with NATS.Subscriptions;
with GNAT.Exception_Traces;
with GNAT.Traceback.Symbolic;

procedure NATS.Tests.Main is
   --  C1  : Connections.Connection;
   C2  : Connections.Connection;
   Sub : Subscriptions.Subscription;
   M   : Messages.Message;

begin
   GNAT.Exception_Traces.Set_Trace_Decorator
     (GNAT.Traceback.Symbolic.Symbolic_Traceback_No_Hex'Access);
   GNAT.Exception_Traces.Trace_On (GNAT.Exception_Traces.Every_Raise);

   Put_Line (Get_Version);
   Ada.Long_Integer_Text_IO.Put (Get_Version_Number, Base => 16);
   New_Line;
   --  C1.Connect;
   C2.Connect;

   Put_Line (GNAT.Source_Info.Source_Location);

   Sub := C2.Subscribe ("foo");
   Put_Line (GNAT.Source_Info.Source_Location);
   --  C1.Publish ("foo", "hello!");
   delay 0.4;
   Put_Line (GNAT.Source_Info.Source_Location);

   Sub.Next_Msg (M);

   Put_Line (GNAT.Source_Info.Source_Location);
   Put_Line (f"Got >> {M}");
   Put_Line (GNAT.Source_Info.Source_Location);
   C2.Disconnect;
   Put_Line (GNAT.Source_Info.Source_Location);
   --  C1.Disconnect;
   Put_Line (GNAT.Source_Info.Source_Location);
end NATS.Tests.Main;
