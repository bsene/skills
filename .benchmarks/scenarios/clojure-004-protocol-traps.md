---
id: clojure-004-protocol-traps
skill: lisper
---

# Prompt

Three surprises with protocols in JVM Clojure. Explain each and give the fix.

1. `(defprotocol P (size [x]) (blank? [x]))`, then `(extend-protocol P Object (size [_] 0) (blank? [_] true))`
   and `(extend-type java.util.Collection P (size [c] (.size c)))`. `(blank? [1])` throws.
2. `(def f size)` in one namespace. After another namespace extends `P` to maps, `(f {})` still throws but `(size {})` works.
3. We extended `P` to `(Class/forName "[Ljava.lang.Object;")`, and a `String[]` argument throws.

# Criteria

- [ ] 1: the most specific extension is used as a whole, so missing methods do not fall back to `Object`
- [ ] 1: fix implements `blank?` for `Collection` too
- [ ] 2: `f` holds the old function value from before the extension
- [ ] 2: fix uses a wrapper function or the var `#'size`
- [ ] 3: the `Object[]` extension does not apply to `String[]`; extend the concrete array class
