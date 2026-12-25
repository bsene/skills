---
id: babashka-001-ship-cli
skill: lisper
---

# Prompt

I have a Babashka CLI (`src/my/app.clj` with a `-main`, plus a `bb.edn`). Three questions:

1. How do I give it to colleagues who have neither Clojure nor Babashka installed, as one file, for both macOS arm64 and Linux x86_64? I build on a Mac.
2. It needs to read and write a local SQLite database. What should I use?
3. On Ctrl-C I run `(babashka.process/shell "rm" "-rf" tmp-dir)` from a JVM shutdown hook, and it throws `IllegalStateException: Shutdown in progress`. Would `clojure.java.shell/sh` fix that?

# Criteria

- [ ] Builds an uberjar with `bb uberjar` and appends it to the `bb` binary (`cat bb app.jar > my-app` plus `chmod +x`) to make one executable
- [ ] Says to use the `bb` binary downloaded for each target platform, so the Linux build can be made on the Mac
- [ ] Recommends an existing SQLite library or pod for Babashka (e.g. `babashka.sqlite`), not a JDBC driver loaded as an ordinary dependency
- [ ] Explains that `babashka.process/shell` fails because it registers its own shutdown hook while the JVM is already shutting down
- [ ] Says that `clojure.java.shell/sh` is not a reliable fix in a shutdown hook
- [ ] Offers a cleanup that starts no process in the hook (e.g. `babashka.fs/delete-tree` or a `finally` block)
