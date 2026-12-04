------------------------------------------------------------------------------
--  Nats.JetStream.Tests (body)
--
--  Test routines for the Nats.JetStream package. Every test talks to the
--  live server on localhost:4222 (-js). Each test uses its own stream name
--  and removes it in a cleanup block, so re-runs are idempotent even after
--  a failure.
------------------------------------------------------------------------------
with Ada.Containers;      use Ada.Containers;
with Ada.Exceptions;
with Ada.Strings.Fixed;
with Ada.Strings.Unbounded;
with AUnit.Assertions;  use AUnit.Assertions;
with GNAT.Source_Info;
with NATS.Connections;
with NATS.Messages;
with NATS.Subscriptions;

package body NATS.JetStream.Tests is

   Test_Case_Name : constant String := GNAT.Source_Info.Enclosing_Entity;

   use Ada.Strings.Unbounded;
   use type Interfaces.Unsigned_64;
   use type Ada.Streams.Stream_Element_Offset;

   --  Stream (and consumer) names, one per test, "tjs_" prefixed so any
   --  leftovers are easy to spot with a nats CLI.
   S_Add      : constant String := "tjs_add";
   S_Pub      : constant String := "tjs_pub";
   S_Get      : constant String := "tjs_get";
   S_Del      : constant String := "tjs_delmsg";
   S_Pull     : constant String := "tjs_pull";
   S_Cons     : constant String := "tjs_cons";
   S_Purge    : constant String := "tjs_purge";
   S_Upd      : constant String := "tjs_update";

   function Name (Test : Test_Case) return AUnit.Message_String is
   begin
      return AUnit.Format (Test_Case_Name);
   end Name;

   --  Best-effort stream removal (cleanup must not raise).
   procedure Safe_Delete_Stream (Ctx : in out Context; Name : String) is
   begin
      Delete_Stream (Ctx, Name);
   exception
      when others =>
         null;
   end Safe_Delete_Stream;

   --  Remove all test streams (idempotent start for every test).
   procedure Set_Up_Case (Test : in out Test_Case) is
      pragma Unreferenced (Test);
      C   : Connections.Connection;
      Ctx : Context;
   begin
      NATS.Initialize (0);
      C.Connect;
      Open (Ctx, C);
      Safe_Delete_Stream (Ctx, S_Add);
      Safe_Delete_Stream (Ctx, S_Pub);
      Safe_Delete_Stream (Ctx, S_Get);
      Safe_Delete_Stream (Ctx, S_Del);
      Safe_Delete_Stream (Ctx, S_Pull);
      Safe_Delete_Stream (Ctx, S_Cons);
      Safe_Delete_Stream (Ctx, S_Purge);
      Safe_Delete_Stream (Ctx, S_Upd);
      begin
         Delete_Consumer (Ctx, S_Pull, "tjs_pull_dur_1");
      exception
         when others =>
            null;
      end;
      begin
         Delete_Consumer (Ctx, S_Cons, "tjs_cons_1");
      exception
         when others =>
            null;
      end;
      C.Disconnect;
   end Set_Up_Case;

   --  A small stream config for the tests.
   function Test_Stream (Name : String; Subject : String) return Stream_Config is
      Cfg : Stream_Config;
   begin
      Cfg.Name := To_Unbounded_String (Name);
      return Cfg;
   end Test_Stream;

   --  Forward declarations (style: spec before every subprogram body).
   procedure Open_Succeeds
     (Test : in out AUnit.Test_Cases.Test_Case'Class);
   procedure Add_And_Get_Stream
     (Test : in out AUnit.Test_Cases.Test_Case'Class);
   procedure Publish_Ack_And_State
     (Test : in out AUnit.Test_Cases.Test_Case'Class);
   procedure Get_Messages
     (Test : in out AUnit.Test_Cases.Test_Case'Class);
   procedure Delete_Msg_Shrinks_State
     (Test : in out AUnit.Test_Cases.Test_Case'Class);
   procedure Pull_Subscribe_Receives
     (Test : in out AUnit.Test_Cases.Test_Case'Class);
   procedure Consumer_Lifecycle
     (Test : in out AUnit.Test_Cases.Test_Case'Class);
   procedure Stream_Names_Contains
     (Test : in out AUnit.Test_Cases.Test_Case'Class);
   procedure Account_Info_Available
     (Test : in out AUnit.Test_Cases.Test_Case'Class);
   procedure Missing_Message_Rectifies_Error
     (Test : in out AUnit.Test_Cases.Test_Case'Class);
   procedure Purge_Empties_State
     (Test : in out AUnit.Test_Cases.Test_Case'Class);
   procedure Update_Stream_Changes_Limit
     (Test : in out AUnit.Test_Cases.Test_Case'Class);
   procedure Closed_Context_Raises
     (Test : in out AUnit.Test_Cases.Test_Case'Class);

   procedure Register_Tests (Test : in out Test_Case) is
   begin
      AUnit.Test_Cases.Registration.Register_Routine
        (Test, Open_Succeeds'Access, "Open_Succeeds");
      AUnit.Test_Cases.Registration.Register_Routine
        (Test, Add_And_Get_Stream'Access, "Add_And_Get_Stream");
      AUnit.Test_Cases.Registration.Register_Routine
        (Test, Publish_Ack_And_State'Access, "Publish_Ack_And_State");
      AUnit.Test_Cases.Registration.Register_Routine
        (Test, Get_Messages'Access, "Get_Messages");
      AUnit.Test_Cases.Registration.Register_Routine
        (Test, Delete_Msg_Shrinks_State'Access, "Delete_Msg_Shrinks_State");
      AUnit.Test_Cases.Registration.Register_Routine
        (Test, Pull_Subscribe_Receives'Access, "Pull_Subscribe_Receives");
      AUnit.Test_Cases.Registration.Register_Routine
        (Test, Consumer_Lifecycle'Access, "Consumer_Lifecycle");
      AUnit.Test_Cases.Registration.Register_Routine
        (Test, Stream_Names_Contains'Access, "Stream_Names_Contains");
      AUnit.Test_Cases.Registration.Register_Routine
        (Test, Account_Info_Available'Access, "Account_Info_Available");
      AUnit.Test_Cases.Registration.Register_Routine
        (Test, Missing_Message_Rectifies_Error'Access, "Missing_Message_Rectifies_Error");
      AUnit.Test_Cases.Registration.Register_Routine
        (Test, Purge_Empties_State'Access, "Purge_Empties_State");
      AUnit.Test_Cases.Registration.Register_Routine
        (Test, Update_Stream_Changes_Limit'Access, "Update_Stream_Changes_Limit");
      AUnit.Test_Cases.Registration.Register_Routine
        (Test, Closed_Context_Raises'Access, "Closed_Context_Raises");
   end Register_Tests;

   ----------------------------------------------------------------
   --  Open_Succeeds
   ----------------------------------------------------------------
   procedure Open_Succeeds
     (Test : in out AUnit.Test_Cases.Test_Case'Class)
   is
      pragma Unreferenced (Test);
      C   : Connections.Connection;
      Ctx : Context;
   begin
      C.Connect;
      Assert (not Ctx.Is_Open, "fresh context must not be open");
      Open (Ctx, C);
      Assert (Ctx.Is_Open, "Open must open the context");
      Assert (Ctx.Last_Status = Ok, "Open status must be Ok");
      Close (Ctx);
      Assert (not Ctx.Is_Open, "Close must close the context");
      Close (Ctx);  -- double close must be a no-op
      Open (Ctx, C);
      Assert (Ctx.Is_Open, "re-open must work after Close");
      C.Disconnect;
   end Open_Succeeds;

   ----------------------------------------------------------------
   --  Add_And_Get_Stream
   ----------------------------------------------------------------
   procedure Add_And_Get_Stream
     (Test : in out AUnit.Test_Cases.Test_Case'Class)
   is
      pragma Unreferenced (Test);
      use type Storage_Kind;
      use type Retention_Policy;
      C      : Connections.Connection;
      Ctx    : Context;
      Info   : Stream_Info;
      Raised : Boolean := False;
   begin
      C.Connect;
      Open (Ctx, C);
      Info := Add_Stream (Ctx, Test_Stream (S_Add, "tjs.add.>"), Subject => "tjs.add.>");
      Assert
        (To_String (Info.Name) = S_Add,
         "Add_Stream must echo the name (got """ & To_String (Info.Name) & """)");
      Assert (Info.Storage = Memory, "storage must be Memory");
      Assert (Info.Retention = Limits, "retention must be Limits");
      Assert (Info.State.Msgs = 0, "fresh stream must have 0 messages");

      Info := Get_Stream_Info (Ctx, S_Add);
      Assert
        (To_String (Info.Name) = S_Add,
         "Get_Stream_Info name (got """ & To_String (Info.Name) & """)");
      Assert
        (Info.Subjects.Length = 1
         and then Info.Subjects.First_Element = "tjs.add.>",
         "stream must report its subject");

      Delete_Stream (Ctx, S_Add);
      begin
         Info := Get_Stream_Info (Ctx, S_Add);
      exception
         when NATS_Error =>
            Raised := True;
      end;
      Assert (Raised, "Get_Stream_Info on a deleted stream must raise");
      C.Disconnect;
   exception
      when others =>
         Safe_Delete_Stream (Ctx, S_Add);
         raise;
   end Add_And_Get_Stream;

   ----------------------------------------------------------------
   --  Publish_Ack_And_State
   ----------------------------------------------------------------
   procedure Publish_Ack_And_State
     (Test : in out AUnit.Test_Cases.Test_Case'Class)
   is
      pragma Unreferenced (Test);
      C      : Connections.Connection;
      Ctx    : Context;
      Ack    : Pub_Ack;
      Info   : Stream_Info;
      Data   : Ada.Streams.Stream_Element_Array (1 .. 4);
   begin
      C.Connect;
      Open (Ctx, C);
      declare
         Ignore : Stream_Info :=
           Add_Stream (Ctx, Test_Stream (S_Pub, "tjs.pub.1"), Subject => "tjs.pub.1");
         pragma Unreferenced (Ignore);
      begin
         null;
      end;
      Ack := Publish (Ctx, "tjs.pub.1", "hello");
      Assert
        (To_String (Ack.Stream) = S_Pub,
         "ack stream (got """ & To_String (Ack.Stream) & """)");
      Assert (Ack.Sequence >= 1, "ack sequence must be >= 1");
      Assert (not Ack.Duplicate, "ack must not be flagged duplicate");

      --  The byte-array flavor must work too.
      Data := (1, 2, 3, 4);
      Ack := Publish (Ctx, "tjs.pub.1", Data);
      Assert (Ack.Sequence >= 2, "second ack sequence must be >= 2");

      Info := Get_Stream_Info (Ctx, S_Pub);
      Assert
        (Info.State.Msgs = 2,
         "stream must hold 2 messages (got "
         & Interfaces.Unsigned_64'Image (Info.State.Msgs) & ")");
      C.Disconnect;
   exception
      when others =>
         Safe_Delete_Stream (Ctx, S_Pub);
         raise;
   end Publish_Ack_And_State;

   ----------------------------------------------------------------
   --  Get_Messages
   ----------------------------------------------------------------
   procedure Get_Messages
     (Test : in out AUnit.Test_Cases.Test_Case'Class)
   is
      pragma Unreferenced (Test);
      C      : Connections.Connection;
      Ctx    : Context;
      Ack    : Pub_Ack;
   begin
      C.Connect;
      Open (Ctx, C);
      declare
         Ignore : Stream_Info :=
           Add_Stream (Ctx, Test_Stream (S_Get, "tjs.get.1"), Subject => "tjs.get.1");
         pragma Unreferenced (Ignore);
      begin
         null;
      end;
      Ack := Publish (Ctx, "tjs.get.1", "first");
      Publish (Ctx, "tjs.get.1", "second");

      declare
         use type Ada.Streams.Stream_Element_Offset;
         Msg : Messages.Message := Get_Message (Ctx, S_Get, Ack.Sequence);
      begin
         Assert (not Msg.Is_Null, "Get_Message must find the message");
         Assert
           (Msg.Text = "first",
            "Get_Message payload (got """ & Msg.Text & """)");
         Assert
           (Msg.Subject = "tjs.get.1",
            "Get_Message subject (got """ & Msg.Subject & """)");
      end;

      declare
         Last : Messages.Message := Get_Last_Message (Ctx, S_Get, "tjs.get.1");
      begin
         Assert (not Last.Is_Null, "Get_Last_Message must find a message");
         Assert
           (Last.Text = "second",
            "Get_Last_Message payload (got """ & Last.Text & """)");
         Assert (Last.Data_Length > 0, "last message must have payload bytes");
      end;
      C.Disconnect;
   exception
      when others =>
         Safe_Delete_Stream (Ctx, S_Get);
         raise;
   end Get_Messages;

   ----------------------------------------------------------------
   --  Delete_Msg_Shrinks_State
   ----------------------------------------------------------------
   procedure Delete_Msg_Shrinks_State
     (Test : in out AUnit.Test_Cases.Test_Case'Class)
   is
      pragma Unreferenced (Test);
      C    : Connections.Connection;
      Ctx  : Context;
      Ack1 : Pub_Ack;
      Info : Stream_Info;
   begin
      C.Connect;
      Open (Ctx, C);
      declare
         Ignore : Stream_Info :=
           Add_Stream (Ctx, Test_Stream (S_Del, "tjs.del.1"), Subject => "tjs.del.1");
         pragma Unreferenced (Ignore);
      begin
         null;
      end;
      Ack1 := Publish (Ctx, "tjs.del.1", "one");
      Publish (Ctx, "tjs.del.1", "two");

      Delete_Message (Ctx, S_Del, Ack1.Sequence);
      Info := Get_Stream_Info (Ctx, S_Del);
      Assert
        (Info.State.Msgs = 1,
         "deleting a message must leave 1 (got "
         & Interfaces.Unsigned_64'Image (Info.State.Msgs) & ")");
      C.Disconnect;
   exception
      when others =>
         Safe_Delete_Stream (Ctx, S_Del);
         raise;
   end Delete_Msg_Shrinks_State;

   ----------------------------------------------------------------
   --  Pull_Subscribe_Receives
   ----------------------------------------------------------------
   procedure Pull_Subscribe_Receives
     (Test : in out AUnit.Test_Cases.Test_Case'Class)
   is
      pragma Unreferenced (Test);
      C     : Connections.Connection;
      Ctx   : Context;
      Ack   : Pub_Ack;
   begin
      C.Connect;
      Open (Ctx, C);
      declare
         Ignore : Stream_Info :=
           Add_Stream (Ctx, Test_Stream (S_Pull, "tjs.pull.1"), Subject => "tjs.pull.1");
         pragma Unreferenced (Ignore);
      begin
         null;
      end;
      Pull_Subscribe (Ctx, Subject => "tjs.pull.1", Durable => "tjs_pull_dur_1");
      Assert (Pull_Is_Open (Ctx), "pull subscription must be open");

      Ack := Publish (Ctx, "tjs.pull.1", "pulled");
      pragma Unreferenced (Ack);

      declare
         Msg : Messages.Message := Fetch (Ctx, Timeout => 5.0);
      begin
         Assert
           (Msg.Text = "pulled",
            "pull subscription payload (got """ & Msg.Text & """)");
      end;

      C.Disconnect;
   exception
      when others =>
         Safe_Delete_Stream (Ctx, S_Pull);
         raise;
   end Pull_Subscribe_Receives;

   ----------------------------------------------------------------
   --  Consumer_Lifecycle
   ----------------------------------------------------------------
   procedure Consumer_Lifecycle
     (Test : in out AUnit.Test_Cases.Test_Case'Class)
   is
      pragma Unreferenced (Test);
      C      : Connections.Connection;
      Ctx    : Context;
      Info   : Consumer_Info;
      Cfg    : Consumer_Config;
      Names  : NATS.String_Vectors.Vector;
      Raised : Boolean := False;
   begin
      C.Connect;
      Open (Ctx, C);
      declare
         Ignore : Stream_Info :=
           Add_Stream (Ctx, Test_Stream (S_Cons, "tjs.cons.1"), Subject => "tjs.cons.1");
         pragma Unreferenced (Ignore);
      begin
         null;
      end;
      Cfg.Durable := To_Unbounded_String ("tjs_cons_1");
      Cfg.Filter_Subject := To_Unbounded_String ("tjs.cons.1");
      Info := Add_Consumer (Ctx, S_Cons, Cfg);
      Assert
        (To_String (Info.Name) = "tjs_cons_1",
         "consumer name (got """ & To_String (Info.Name) & """)");
      Assert
        (To_String (Info.Durable) = "tjs_cons_1",
         "consumer durable (got """ & To_String (Info.Durable) & """)");
      Assert
        (To_String (Info.Stream) = S_Cons,
         "consumer stream (got """ & To_String (Info.Stream) & """)");

      Info := Get_Consumer_Info (Ctx, S_Cons, "tjs_cons_1");
      Assert
        (To_String (Info.Name) = "tjs_cons_1",
         "Get_Consumer_Info name");

      Names := Consumer_Names (Ctx, S_Cons);
      Assert (Names.Length = 1, "stream must have exactly one consumer");
      Assert
        (Names.First_Element = "tjs_cons_1",
         "consumer name in list");

      Delete_Consumer (Ctx, S_Cons, "tjs_cons_1");
      Names := Consumer_Names (Ctx, S_Cons);
      Assert (Names.Length = 0, "stream must have no consumer after delete");
      begin
         Info := Get_Consumer_Info (Ctx, S_Cons, "tjs_cons_1");
      exception
         when NATS_Error =>
            Raised := True;
      end;
      Assert (Raised, "Get_Consumer_Info after delete must raise");
      C.Disconnect;
   exception
      when others =>
         Safe_Delete_Stream (Ctx, S_Cons);
         raise;
   end Consumer_Lifecycle;

   ----------------------------------------------------------------
   --  Stream_Names_Contains
   ----------------------------------------------------------------
   procedure Stream_Names_Contains
     (Test : in out AUnit.Test_Cases.Test_Case'Class)
   is
      pragma Unreferenced (Test);
      C   : Connections.Connection;
      Ctx : Context;
      Names : NATS.String_Vectors.Vector;
      Found : Boolean := False;
   begin
      C.Connect;
      Open (Ctx, C);
      declare
         Ignore : Stream_Info :=
           Add_Stream (Ctx, Test_Stream (S_Add & "_n", "tjs.addn.1"), Subject => "tjs.addn.1");
         pragma Unreferenced (Ignore);
      begin
         null;
      end;
      Names := Stream_Names (Ctx);
      for I in 1 .. Natural (Names.Length) loop
         if Names.Element (I) = S_Add & "_n" then
            Found := True;
         end if;
      end loop;
      Assert (Found, "Stream_Names must contain the created stream");
      Safe_Delete_Stream (Ctx, S_Add & "_n");
      C.Disconnect;
   end Stream_Names_Contains;

   ----------------------------------------------------------------
   --  Account_Info_Available
   ----------------------------------------------------------------
   procedure Account_Info_Available
     (Test : in out AUnit.Test_Cases.Test_Case'Class)
   is
      pragma Unreferenced (Test);
      use type Interfaces.Integer_64;
      use type Interfaces.Unsigned_64;
   use type Ada.Streams.Stream_Element_Offset;
      C     : Connections.Connection;
      Ctx   : Context;
      Acc   : Account_Info;
   begin
      C.Connect;
      Open (Ctx, C);
      declare
         Ignore : Stream_Info :=
           Add_Stream (Ctx, Test_Stream (S_Pub & "_a", "tjs.puba.1"), Subject => "tjs.puba.1");
         pragma Unreferenced (Ignore);
      begin
         null;
      end;
      Acc := Get_Account_Info (Ctx);
      Assert (Acc.Streams >= 1, "account must report at least one stream");
      Assert (Acc.Consumers >= 0, "consumer count must not be negative");
      Assert (Acc.Memory + Acc.Store > 0, "account must report some usage");
      Safe_Delete_Stream (Ctx, S_Pub & "_a");
      C.Disconnect;
   end Account_Info_Available;

   ----------------------------------------------------------------
   --  Missing_Message_Rectifies_Error
   ----------------------------------------------------------------
   procedure Missing_Message_Rectifies_Error
     (Test : in out AUnit.Test_Cases.Test_Case'Class)
   is
      pragma Unreferenced (Test);
      C      : Connections.Connection;
      Ctx    : Context;
      Raised : Boolean := False;
   begin
      C.Connect;
      Open (Ctx, C);
      declare
         Ignore : Stream_Info :=
           Add_Stream (Ctx, Test_Stream (S_Get & "_m", "tjs.getm.1"), Subject => "tjs.getm.1");
         pragma Unreferenced (Ignore);
      begin
         null;
      end;
      begin
         declare
            Msg : Messages.Message :=
              Get_Last_Message (Ctx, S_Get & "_m", "tjs.getm.nomsg");
         begin
            if Msg.Is_Null then
               null;  --  simply touch the message; the raise is what we expect
            end if;
         end;
      exception
         when Event : NATS_Error =>
            Raised := True;
            declare
               T : constant String := Ada.Exceptions.Exception_Message (Event);
            begin
               Assert
                 (T'Length > 0
                  and then (Ada.Strings.Fixed.Index (T, "JetStream error") > 0
                            or else Ada.Strings.Fixed.Index (T, "NOT_FOUND") > 0),
                  "missing-message error must carry a JetStream code (got """ & T & """)");
            end;
      end;
      Assert (Raised, "Get_Last_Message on an empty subject must raise");
      Safe_Delete_Stream (Ctx, S_Get & "_m");
      C.Disconnect;
   end Missing_Message_Rectifies_Error;

   ----------------------------------------------------------------
   --  Purge_Empties_State
   ----------------------------------------------------------------
   procedure Purge_Empties_State
     (Test : in out AUnit.Test_Cases.Test_Case'Class)
   is
      pragma Unreferenced (Test);
      C    : Connections.Connection;
      Ctx  : Context;
      Info : Stream_Info;
   begin
      C.Connect;
      Open (Ctx, C);
      declare
         Ignore : Stream_Info :=
           Add_Stream (Ctx, Test_Stream (S_Purge, "tjs.purge.1"), Subject => "tjs.purge.1");
         pragma Unreferenced (Ignore);
      begin
         null;
      end;
      Publish (Ctx, "tjs.purge.1", "one");
      Publish (Ctx, "tjs.purge.1", "two");
      Purge_Stream (Ctx, S_Purge);
      Info := Get_Stream_Info (Ctx, S_Purge);
      Assert
        (Info.State.Msgs = 0,
         "purged stream must hold 0 messages (got "
         & Interfaces.Unsigned_64'Image (Info.State.Msgs) & ")");
      C.Disconnect;
   exception
      when others =>
         Safe_Delete_Stream (Ctx, S_Purge);
         raise;
   end Purge_Empties_State;

   ----------------------------------------------------------------
   --  Update_Stream_Changes_Limit
   ----------------------------------------------------------------
   procedure Update_Stream_Changes_Limit
     (Test : in out AUnit.Test_Cases.Test_Case'Class)
   is
      pragma Unreferenced (Test);
      use type Interfaces.Integer_64;
      C    : Connections.Connection;
      Ctx  : Context;
      Cfg  : Stream_Config;
      Info : Stream_Info;
   begin
      C.Connect;
      Open (Ctx, C);
      Cfg := Test_Stream (S_Upd, "tjs.upd.1");
      declare
         Ignore : Stream_Info := Add_Stream (Ctx, Cfg, Subject => "tjs.upd.1");
         pragma Unreferenced (Ignore);
      begin
         null;
      end;
      Cfg.Max_Msgs := 42;
      Info := Update_Stream (Ctx, Cfg, Subject => "tjs.upd.1");
      Assert (Info.Max_Msgs = 42, "updated Max_Msgs must be 42");
      Info := Get_Stream_Info (Ctx, S_Upd);
      Assert (Info.Max_Msgs = 42, "Get_Stream_Info must see the new limit");
      C.Disconnect;
   exception
      when others =>
         Safe_Delete_Stream (Ctx, S_Upd);
         raise;
   end Update_Stream_Changes_Limit;

   ----------------------------------------------------------------
   --  Closed_Context_Raises
   ----------------------------------------------------------------
   procedure Closed_Context_Raises
     (Test : in out AUnit.Test_Cases.Test_Case'Class)
   is
      pragma Unreferenced (Test);
      C      : Connections.Connection;
      Ctx    : Context;
      Ack    : Pub_Ack;
      Raised : Boolean := False;
   begin
      C.Connect;
      Open (Ctx, C);
      Close (Ctx);
      begin
         Ack := Publish (Ctx, "tjs.closed.1", "x");
         null;
      exception
         when E : NATS_Error =>
            Raised := True;
            Assert
              (Ada.Exceptions.Exception_Message (E) = "JetStream context is not open",
               "closed-context error message");
      end;
      Assert (Raised, "Publish on a closed context must raise");
      C.Disconnect;
   end Closed_Context_Raises;

end NATS.JetStream.Tests;