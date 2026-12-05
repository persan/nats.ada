--  Port of nats.c examples/kv-get-async.c to Ada.
--
--  Puts N keys in a KeyValue bucket, then retrieves them all with
--  Get_Async. The get callbacks run on a library thread and must not
--  block, so they only hand the results over to the main thread through a
--  protected object (the Ada equivalent of the C example's mutex /
--  condition-variable work queue: QUEUE_MUTEX => protected entry barrier).
with Ada.Exceptions;
with Ada.Strings.Fixed;
with Ada.Text_IO;

with NATS.Connections;
with NATS.JetStream;
with NATS.KV;

procedure NATS.Examples.Kv_Get_Async is
   use Ada.Exceptions;
   use Ada.Strings.Unbounded;
   use Ada.Text_IO;

   Bucket : constant String := "kv-get-async-example";
   N_Keys : constant Integer := 10;

   ---------------------------------------------------------------
   --  The protected FIFO that replaces the C work queue.
   ---------------------------------------------------------------

begin
   --  Connect.
   declare
      Conn : NATS.Connections.Connection;
   begin
      Conn.Connect ("nats://localhost:4222");

      --  JetStream context.
      declare
         Js : NATS.JetStream.Context;
      begin
         Js.Open (Conn);

         --  Clean up a previous run, then create the bucket fresh. The
         --  pre-delete is best effort: nothing to delete on the first run.
         begin
            NATS.KV.Delete_Bucket (Js, Bucket);
         exception
            when NATS.NATS_Error =>
               null;
         end;
         declare
            KV : NATS.KV.Bucket;
         begin
            NATS.KV.Create (KV, Js, Bucket, Max_Bytes => 655_360);
            KV.Close;
         end;

         --  Put the keys.
         declare
            KV : NATS.KV.Bucket;
         begin
            NATS.KV.Open (KV, Js, Bucket);
            for I in 0 .. N_Keys - 1 loop
               declare
                  N : constant String := Ada.Strings.Fixed.Trim
                    (Integer'Image (I), Ada.Strings.Both);
               begin
                  KV.Put ("kv-" & N, "data-" & N);
               end;
            end loop;
            KV.Close;
         end;

         --  Async gets for the keys, one of them intentionally missing.
         declare
            KV : NATS.KV.Bucket;
         begin
            NATS.KV.Open (KV, Js, Bucket);
            for I in 0 .. N_Keys - 1 loop
               KV.Get_Async
                 ("kv-" & Ada.Strings.Fixed.Trim
                    (Integer'Image (I), Ada.Strings.Both),
                  NATS.Examples.KV_Get'Access);
            end loop;
            KV.Get_Async ("kv-not-there", NATS.Examples.KV_Get'Access);
            KV.Close;
         end;

         --  Pop every result the callbacks handed over.
         declare
            Got : NATS.Examples.KV_Get_Result;
         begin
            for I in 1 .. N_Keys + 1 loop
               NATS.Examples.Results_Queue.Pop (Got);
               if Got.Code = NATS.Ok then
                  Put_Line
                    ("got async: " & To_String (Got.Key)
                     & " value: (" & To_String (Got.Value) & ")"
                     & " revision:" & Got.Rev'Image);
               else
                  Put_Line
                    ("no such key: " & To_String (Got.Key)
                     & " (" & Got.Code'Image & ")");
               end if;
            end loop;
         end;

         --  Delete the bucket (kv_DeleteKeyValue).
         NATS.KV.Delete_Bucket (Js, Bucket);
         Js.Close;
      end;

      Conn.Disconnect;
   end;

exception
   when E : NATS.NATS_Error =>
      Put_Line ("error: " & Exception_Message (E));
      null;
   when E : others =>
      Put_Line ("unexpected error: " & Exception_Message (E));
      null;
end NATS.Examples.Kv_Get_Async;
