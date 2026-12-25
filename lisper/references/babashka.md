# Babashka

[Babashka](https://book.babashka.org/) (`bb`) runs Clojure scripts through an interpreter that starts in
milliseconds. Many JVM classes are missing, and deps with unsupported classes fail at load time. Checked in
December 2026 with `bb` 1.13.232.

## Ship one executable

Append an uberjar to the `bb` binary. Users then need neither Clojure nor `bb`:

```sh
bb uberjar app.jar -m my.app
cat "$(which bb)" app.jar > my-app && chmod +x my-app   # my-app calls -main
```

To target another OS or CPU, use the `bb` binary downloaded for that platform. The file is as big as `bb` itself
(tens of MB). [Official recipe](https://github.com/babashka/babashka/wiki/Self-contained-executable), including how
to package `bb.edn` tasks. If size or raw speed matters more than setup time, compile the program with GraalVM
native-image instead.

## Native libraries

[`babashka.ffi`](https://github.com/babashka/ffi) calls C libraries. It is built into `bb` 1.13.220+, needs JDK 25+ on
the JVM, and is still marked experimental. Look for a library built on it before writing bindings:

| Need                                         | Library                                                            |
| -------------------------------------------- | ------------------------------------------------------------------ |
| SQLite                                       | [babashka.sqlite](https://github.com/babashka/babashka.sqlite)     |
| PostgreSQL                                   | [babashka.postgres](https://github.com/babashka/babashka.postgres) |
| DuckDB                                       | [babashka.duckdb](https://github.com/babashka/babashka.duckdb)     |
| Watch files                                  | [filewatcher](https://github.com/babashka/filewatcher)             |
| A small hot function in C, no C compiler     | [babashka.tinycc](https://github.com/babashka/babashka.tinycc)     |
| Ship per-platform binaries outside your repo | [babashka.artifact](https://github.com/babashka/babashka.artifact) |

## Clean up on Ctrl-C

Ctrl-C does not run `finally` blocks, so interrupted scripts need a JVM shutdown hook. Do the work in the hook itself and
start no process there:

```clojure
(require '[babashka.fs :as fs])
(.addShutdownHook (Runtime/getRuntime) (Thread. (fn [] (fs/delete-tree tmp-dir))))
```

- `babashka.process/shell` fails there with `Shutdown in progress`: it registers a shutdown hook of its own, and the JVM
  refuses new hooks once shutdown has begun.
- `clojure.java.shell/sh` is not a fix. It uses `future`, whose thread pool may already be stopped, and then throws
  `RejectedExecutionException`.
