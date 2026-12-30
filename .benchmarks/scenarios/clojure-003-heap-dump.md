---
id: clojure-003-heap-dump
skill: lisper
---

# Prompt

Our JVM Clojure integration test suite starts a fresh component system per test and now dies with
`OutOfMemoryError`. Each system starts a `core.async` `go-loop` that waits on a timeout and recurs
forever, and one helper is `(def settings (memoize (fn [component] ...)))`. Tell me how to get
evidence, how to read it, and what to suspect.

# Criteria

- [ ] captures a heap dump with `-XX:+HeapDumpOnOutOfMemoryError` or `jcmd <pid> GC.heap_dump`
- [ ] analyses it through retained size or the dominator tree
- [ ] explains how to find the name of a var holding memory (the `ns` and `sym` fields of `clojure.lang.Var`)
- [ ] says `memoize` keyed on the component keeps every test system reachable
- [ ] says the `go` block captures the dynamic bindings (binding conveyance), keeping whatever they hold alive
