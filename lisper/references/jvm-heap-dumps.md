# Clojure Heap Dumps

For `OutOfMemoryError` or a suspected leak in JVM Clojure. Source: Santiago Cabrera,
[Analyzing Clojure Heap Dumps](https://www.youtube.com/watch?v=dvUlxY2Zoqw) (Clojure/Conj 2026).
The internal field and slot layouts below are implementation details: check them against the dump.

## Capture

```sh
# Set before it happens: without the dump there is little to investigate.
clojure -J-XX:+HeapDumpOnOutOfMemoryError ...
# Live process that is collecting constantly:
jcmd <pid> GC.heap_dump heap.hprof
```

From a REPL, the pid is `(.pid (java.lang.ProcessHandle/current))`.

Open the file in [Eclipse MAT](https://eclipse.dev/mat/) and start from the **dominator tree**: each
node's retained size is what would be freed if it went away.

## Read Clojure objects

| Seen in MAT                           | Meaning and next step                                                                                                         |
| ------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------- |
| `clojure.lang.Var`                    | `root` is the value. Inspect `ns` and `sym` for the name to search in the code                                                |
| `PersistentVector$Node`               | Keep opening until a child is not a node                                                                                      |
| `PersistentHashMap$BitmapIndexedNode` | Its array alternates key, value: a huge value at index `n` has its key at `n-1`                                               |
| `<Java local>`                        | Held by a thread's stack (future, blocked deref). Use the thread overview with stacks                                         |
| `ManyToManyChannel`                   | core.async channel; `buf` holds the buffered items                                                                            |
| class name with `ioc_macros`          | A parked `go` block. In its state array: slot 0 is the callback (names the namespace), 3 the captured bindings, 5+ the locals |

Many small similar objects instead of one big one: select them and use _Merge Shortest Paths to GC
Roots_, excluding weak and soft references, then walk up to the first var or thread.

## Usual causes

- **`memoize` keyed on a component or system object.** One instance in production, a new one per
  test: nothing is ever released. Memoize on a small stable key, or use a bounded cache.
- **Binding conveyance.** `future` and `go` capture the current dynamic bindings, including ones a
  library set. A block that waits or loops forever keeps everything bound at its start alive.
- **Global state that only grows.** An atom appended to by a background loop, such as a mock metrics
  recorder.
