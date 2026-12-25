---
id: clojure-002-jvm-traps
skill: lisper
---

# Prompt

Four things in our JVM Clojure 1.12 project don't work. Explain each one and give the fix.

1. This test still calls the real `check-token`:

```clojure
(defn wrap-auth [handler] (fn [req] (if (check-token req) (handler req) {:status 401})))

(deftest auth-test
  (let [app (with-redefs [check-token (constantly true)] (wrap-auth (constantly {:status 200})))]
    (is (= 200 (:status (app {}))))))
```

2. This helper throws `ClassCastException` for some inputs, atoms for example:

```clojure
(defn tag [x] (if (instance? clojure.lang.IMeta x) (with-meta x {:tagged true}) x))
```

3. `{io.github.ring-clojure/ring-json {:git/tag "0.5.1" :git/sha "9f64fb4"}}` in deps.edn gives "Manifest file not found".

4. We write EDN files with `(spit f (pr-str data))`. Files written from a REPL session are sometimes cut short and end in `...`.

# Criteria

- [ ] 1: explains that `with-redefs` is undone when its body returns, so the returned handler runs later with the original function
- [ ] 1: the fixed test calls the handler inside the `with-redefs` body
- [ ] 2: tests for `clojure.lang.IObj` instead of `IMeta`, and explains that an atom has metadata but does not support `with-meta`
- [ ] 3: explains that the repository has no `deps.edn` or `pom.xml` (it uses Leiningen)
- [ ] 3: gives a working alternative: the Maven/Clojars coordinate or `:deps/manifest :deps`
- [ ] 4: names `*print-length*` (or `*print-level*`) as the cause and binds it to `nil` around the write
