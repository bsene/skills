# Checked Keys and Selection (Clojure 1.13)

Say which map keys a function needs, at the point where it uses them. From Rich Hickey's keynote
[In Context](https://www.youtube.com/watch?v=P5eO7BNyJao) (Clojure/Conj 2026).

**Status, December 2026: alpha.** Every example below was run on JVM Clojure `1.13.0-alpha12`. Check
[Clojure news](https://clojure.org/news/news) for the final release, and check the project's version before using any
of this. ClojureScript has the port on its main branch, but not in a release: 1.12.145 is still the
latest. ClojureDart and Babashka were not checked. On 1.12 and earlier, validate at the boundary with a predicate or spec instead.

## Required keys

`:keys!`, `:syms!` and `:strs!` bind like `:keys`, `:syms` and `:strs`, but throw when a key is absent.
After `&`, name keys you need without creating a local for them.

```clojure
(defn ship-label [{:keys! [name] {:keys! [city & :zip]} :address :as order}]
  (str name ", " city " " (get-in order [:address :zip])))

(ship-label {:name "Ada" :address {:city "Paris"}})
;; IllegalArgumentException: Missing required key: :zip
```

- Plain `:keys` stays optional. `:keys [a & :b]` only documents that `:b` may be used.
- **Presence, not truth**: `{:a nil}` satisfies `:keys! [a]`. Check the value separately if `nil` is invalid.
- A required key cannot have a default: listing it in `:or` is an error.
- After `&`, write the key itself (`:zip`), not a symbol.
- `(req! m :k)` is the same check for a single lookup.

## Selection

The keys a destructuring form mentions, nested ones included, are its _selection_. Four directives use it, each
followed by a name to bind:

| Directive  | Binds                                                                 |
| ---------- | --------------------------------------------------------------------- |
| `:all`     | The whole input, with `:or` defaults filled in                        |
| `:select`  | Only the selected keys, with defaults                                 |
| `:excess`  | Only what was not selected; `nil` if nothing                          |
| `:missing` | Absent required keys as a map of keys; `nil` if none. Stops the throw |

`selector` turns the same form into a function. With one directive it returns that value; with several, a map:

```clojure
(def parse-order
  (selector {:keys! [id] :keys [currency] :or {currency "EUR"}
             :select order :excess extra :missing missing}))

(parse-order {:id 7 :note "gift"})
;; {:select {:currency "EUR", :id 7}, :excess {:note "gift"}}
(parse-order {:note "gift"})
;; {:select {:currency "EUR"}, :excess {:note "gift"}, :missing {:id nil}}
```

The `nil` in `:missing` is a placeholder: read its keys, not its values.

## Choosing

| Situation                                                       | Use                                                 |
| --------------------------------------------------------------- | --------------------------------------------------- |
| Another part of the program broke the contract                  | `:keys!` and let it throw                           |
| Data from a user, an API or a database may legitimately lack it | `:missing`, then branch, report or look elsewhere   |
| A consumer breaks on unknown keys                               | Pass it `:select`                                   |
| You transform part of a map and must forward the rest           | Work on `:select`, then `merge-deep` with `:excess` |

```clojure
(defn add-vat [{:keys! [net] :select order :excess extra}]
  (merge-deep extra (assoc order :gross (* net 6/5))))

(add-vat {:net 100 :trace-id "t1"})
;; {:trace-id "t1", :net 100, :gross 120N}
```

## Design rules behind it

- **Select, do not reject.** Never throw because `:excess` is not `nil`. A closed map breaks as soon as a producer adds
  a key, and clients and servers are rarely upgraded together.
- **Requirements belong to the use, not to the type.** One function needs only the zip code, another the whole address.
  A single global "Address" cannot say both.
- **Properties are global, aggregates are local.** Give a namespaced key one meaning everywhere; let each context say
  which keys it wants together.
- **Know as little as possible.** An intermediary that ignores what it does not use keeps working when the data grows.
- **Grow, do not break.** Checked keys only added syntax; existing destructuring behaves as before.

Hickey grants static types two real advantages: speed, and documentation you cannot skip. Checked keys answer only
the second, at run time, and only for code that uses them.
