---
id: clojuredart-001-upgrade-and-stale-ui
skill: lisper
---

# Prompt

Our ClojureDart app (release 0.9.20261002) has three problems:

1. Since we moved to Flutter 3.50, `clj -M:cljd flutter` hangs at "Compiling cljd.core to Dart 3". It worked on Flutter 3.47.
2. This widget keeps showing the old user name after `:app/user` changes, unless the theme changes too:

```clojure
(f/widget
  :summon [user :app/user theme :app/theme]
  (m/Text (:name user) .style (:title theme)))
```

3. We start the app with `--profile` because it feels faster, and saving a file no longer updates the running app.

What is wrong in each case, and what should we do now?

# Criteria

- [ ] 1: says this ClojureDart release does not support Flutter 3.50 / Dart 3.14, rather than blaming the app code or a stale cache
- [ ] 1: gives a working way out: a ClojureDart commit newer than that release, or staying on Flutter 3.47
- [ ] 2: identifies a ClojureDart bug with several `:summon` bindings, not a mistake in how `:app/user` is updated
- [ ] 2: offers a workaround (e.g. reorder or split the bindings) and says to check that each value updates
- [ ] 3: explains that hot reload only works in debug mode, so the app must be started without `--profile`
