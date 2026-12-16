---
name: aosp
description: >
  Android platform (AOSP) development: syncing and building the source, lunch targets and
  release configs, Soong/Android.bp, aconfig feature launch flags (Trunk Stable), atest,
  Cuttlefish, flashing, and contributing through Gerrit.

  TRIGGER when: AOSP, Android Open Source Project, source.android.com, Android platform or
  framework developer; repo init/sync/upload/start, android-latest-release, manifest branch;
  build/envsetup.sh, lunch, m, mm, user/userdebug/eng, aosp_current, $OUT, out/; Android.bp,
  Soong, cc_binary, cc_library, java_library, android_app, cc_defaults, bpfmt, Android.mk,
  PRODUCT_SOONG_NAMESPACES; aconfig, .aconfig, feature launch flags, aflags, device_config;
  atest, TEST_MAPPING, TradeFed, CTS, VTS; Cuttlefish, launch_cvd, stop_cvd, acloud;
  fastboot flashall, adb remount, system services, frameworks/base, HAL, AIDL, SELinux policy.

  DO NOT USE for Android app development with the public SDK (developer.android.com,
  Gradle app modules, Jetpack Compose); use `java` for Java language idioms and `flutter`
  for Flutter apps.
metadata:
  user-invocable: "false"
---

# AOSP (Android platform)

Primary reference: [source.android.com](https://source.android.com/) (docs reflect Android 16
QPR2 and the `android-latest-release` manifest branch). Code search:
[cs.android.com](https://cs.android.com/). When a rule here and the docs disagree, the docs win
and the rule should be updated.

## Follow the tree

Work in the checkout's own conventions: the branch it was synced from (`repo info`), the lunch
target already in use (`echo "$TARGET_PRODUCT-$TARGET_BUILD_VARIANT"`), the module's existing
language (Kotlin only where the area already uses it) and `OWNERS` / `TEST_MAPPING` files.
Before adding a module or API, search cs.android.com for an existing one.

## Route to references

→ **Host, sync, build, run, flash, test** (requirements, `repo`, `lunch`, `m`, Cuttlefish,
fastboot, atest, TEST_MAPPING) → [references/build-and-test.md](references/build-and-test.md)
→ **Soong and feature flags** (Android.bp rules, defaults, arch variants, namespaces, aconfig
declarations, flagged code, runtime overrides) → [references/soong-and-flags.md](references/soong-and-flags.md)
→ **Contributing** (CLA, `repo start`/`upload`, Gerrit, commit message, rebasing) → same file
as build: [references/build-and-test.md#contribute](references/build-and-test.md#contribute)

## Non-negotiables

1. **Linux x86-64 host.** AOSP doesn't build on macOS or Windows: use a Linux machine or VM
   with ≥ 64 GB RAM and ≥ 400 GB free disk. Say so before running build commands elsewhere.
2. **Every shell: `source build/envsetup.sh` then `lunch`.** Target format is
   `product-release_config-variant`, e.g. `lunch aosp_cf_x86_64_only_phone-aosp_current-userdebug`.
   Use `userdebug` for development, `eng` for fastest iteration, `user` only for production.
3. **Build the smallest thing.** `m <module>` (or `mm` in the module dir) instead of a full `m`;
   `m nothing` to check that build files parse.
4. **New build files are `Android.bp`.** No conditionals in Blueprint: put logic in Go
   (Soong) or `arch:`/`target:` properties. Module `name` must be unique tree-wide. Run
   `bpfmt -w .`. Don't convert or extend `Android.mk` unless the module already uses it.
5. **Flag new behaviour.** Under Trunk Stable, releases are snapped from one main branch, so
   a feature change goes behind an aconfig flag that defaults off; both paths must build and
   be tested.
6. **Prove it with atest.** `atest <Module>` (or `Module:Class#method`) on Cuttlefish or a
   device; add the test to the module's `TEST_MAPPING` `presubmit`. Put a `Test:` line in the
   commit message.
7. **Public API changes need Metalava.** Changing `@SystemApi`/public API means updating the
   API files (`m <module>-update-current-api` or `m update-api`); never hand-edit them.
8. **One concern per change.** `repo start` a topic branch, `git commit -s`, `repo upload .`
   for the current project only.
