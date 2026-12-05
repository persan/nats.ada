# nats-ada: Ada bindings for NATS (based on nats.c)

Ada thick bindings for the [NATS messaging system](https://nats.io/), built on
top of the official C client library (nats.c). The binding layer is generated
from the C headers (`src/gen/`), and a hand-written "thick" layer on top makes
the API idiomatic Ada: packages per C class, exceptions instead of status
returns, no C pointer juggling in user code.

The C library version these bindings were generated against is **3.15.0**
(`Nats.Version`, runtime-checked with `Nats.Get_Version`).

```
Application code
    |
NATS.Connections / NATS.Subscriptions / NATS.Messages / NATS.Headers / ...
    |                      thick layer (hand written, this project's API)
NATS.Low_Level.nats_nats_h / nats_status_h
    |                      generated bindings for nats.h
nats.c (lib:nats)
    |
NATS server (nats-server)
```

## Layout

| Path            | Contents                                                        |
|-----------------|-----------------------------------------------------------------|
| `src/`          | The thick layer, one package per C class                        |
| `src/gen/`      | Generated low-level bindings (do not edit)                      |
| `examples/`     | Ports of the nats.c example programs to the thick layer         |
| `tests/`        | AUnit test suites (core, options, JetStream) + combined harness |
| `nats.c/`       | The C library sources, used for building and as a reference     |
| `build-nats-c.py`, `wrk.py`, `Makefile` | helpers to build the C library and regenerate `src/gen/` from `nats.h` |

## The thick layer

Every raising operation in the thick layer raises the single exception
`NATS.NATS_Error` with the message contract
`"[<Status_Code>]: <description>"` (plus the C library's own detail text and
the JetStream error code when one is set). Non-raising flavors exist where
the C API distinguishes "empty/absent" from "error".

| Package               | Wraps                                            |
|-----------------------|--------------------------------------------------|
| `NATS`                | error/status contract, version, `Initialize`     |
| `NATS.Connections`    | `natsConnection`: connect / publish / subscribe / request / reply, headers, connected URL / last error |
| `NATS.Subscriptions`  | `natsSubscription`: push subscriptions, `Next_Msg`, timeouts |
| `NATS.Messages`       | `natsMsg`: payload, headers, reply-to (owned handles, RAII) |
| `NATS.Headers`        | `natsMsg_Header*`: key/value pairs               |
| `NATS.Options`        | `natsOptions`: URLs, credentials, TLS, reconnect + connected/closed callbacks |
| `NATS.JetStream`      | `jsCtx`: publish (sync `Pub_Ack`), pull `Fetch`, push sync subs, stream/consumer management, message retrieval, account info |
| `NATS.KV`             | `kvStore`: bucket open/create/delete, put, get (sync + async via a `Get_Handler` interface), RAII entries |
| `NATS.String_Vectors` | string lists shared by the API                   |
| `NATS.Low_Level.*`    | raw generated C import interface                 |

Identifying traits of the thick layer:

- **One Ada package per C class**, mirroring nats.c, without exposing the
  generated low-level types in user-facing declarations.
- **RAII**: connections, subscriptions, KV buckets and KV entries are limited
  controlled (or explicitly destroyed) records that release the C handle.
- **Callbacks** (message data, connect/closed events, async KV gets) are
  dispatched to dispatching objects (`Handler`-style limited interfaces).
  Handler objects must outlive the C closure that points at them (library
  level for the demo handlers).
- C conventions are honoured where they matter, e.g.
  `js_*Names` lists allocate and report `NATS_NOT_FOUND` for empty lists, and
  JetStream pull subscriptions are used through `Fetch` (3.15 refuses
  `Next_Msg` on pull subs).

## Building

### Via Alire

The project is an Alire crate (`alire.toml`, crate name `nats`). With
[Alire](https://alire.ada.dev/) installed and `nats.c` built (below):

```sh
alr build
```

Alire resolves and builds the dependencies (gnatcoll) and the community
toolchain automatically, then builds the library project `nats-ada.gpr`.
Other Alire-based projects can depend on it with `alr with nats` — the
crate's only exposed project file is `nats-ada.gpr`.

### Directly with gprbuild

The library builds with GNAT (developed on GNAT Pro 27.0w / gnat 27, Ada
2022-ish flags, Latin-1 sources):

```sh
gprbuild -P nats-ada.gpr
```

`nats-ada.gpr` builds the C-dependent pieces through `nats-c.gpr`; the
generated bindings in `src/gen/` are produced from `nats.h` by the generator
scripts (see `Makefile` targets).

Examples and tests (AUnit 26.0; point `GPR_PROJECT_PATH` at your AUnit
library tree):

```sh
gprbuild -P examples/nats-ada-examples.gpr
gprbuild -P tests/nats-ada-tests.gpr
```

## Examples

Each example is a main under `examples/src`, `NATS.Examples.<Name>`:

| Example            | C source (nats.c/examples) | Notes                                     |
|--------------------|----------------------------|--------------------------------------------|
| `publisher`, `subscriber`, `pub_str/pub_msg/pub_bytes`, `queue_group`, `replier_load`, `requestor_load` | getstarted + async suite | core publish/subscribe, queues, load replier |
| `async_sub`, `pub_sub` | async patterns           | message-handler subscriptions             |
| `js_pub`, `js_sub` | JetStream publish + pull   | create stream, publish, durable pull with `Fetch`, teardown |
| `kv_get_async`     | `kv-get-async.c`           | KV bucket, async gets bridged from library threads to the main task through a protected-object queue |
| `headers`          | `getstarted/headers.c`     | publish with headers, verify them on receive |
| `async_timeout`    | `asynctimeout.c`           | push subscription timeout via `On_Error`  |
| `connect`          | `connect.c`                | connect phases, retry on failed connect, connected/closed callbacks |

Demos need a server; JetStream/KV demos need one with JetStream enabled:

```sh
nats-server --js -p 4222
```

## Tests

AUnit, runners built by `tests/nats-ada-tests.gpr`:

| Binary                              | Suite                                        |
|-------------------------------------|----------------------------------------------|
| `nats-tests-main`                   | core thick layer (7 tests)                   |
| `nats-options-tests-main`           | options (53 tests)                           |
| `nats-jetstream-tests-main`         | JetStream vs a live `nats-server --js` (13 tests) |
| `nats-test_harness-suits-all_test_cases-main` | combined run (60 tests)         |

The JetStream tests require the server above. All suites currently pass
(60/60) on Windows with nats-server v2.15.3.

## Continuous integration

`.github/workflows/ci.yml` builds the C library, the Ada library, the
examples and the tests, then runs the **full 60-test suite** against a live
`nats-server --js` on every commit (`push`) and on every pull request. It
uses the GNAT community toolchain via Alire and resolves AUnit and
GNATCOLL.Core from Alire crates.

## Current status

- Core thick layer, options, JetStream and KV: implemented and tested.
- Not yet ported / out of scope for now:
  - `NATS.Micro` (the C microservice framework; `micro-*.c` examples),
  - STAN (nats-streaming: the current nats.c build is `STREAMING=OFF`),
  - libuv / libevent event-loop adapters,
  - `docs/*.c` documentation samples.
- See `examples/TODO.md` for the example port map and known deviations from
  the C examples.

## Notes

- Ada/C sources are kept in Latin-1 (ISO-8859-1); the binding generator and
  the thick layer both assume that.
- On Windows the sources build with MSYS/MinGW tooling from GNAT Pro; the
  test/example projects expect AUnit on `GPR_PROJECT_PATH`.
