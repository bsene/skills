# Soong (Android.bp) and aconfig flags

Sources: [Android.bp reference](https://source.android.com/docs/setup/reference/androidbp),
[feature launch flags](https://source.android.com/docs/setup/build/feature-flagging). The full
list of module types and properties for your tree: `m soong_docs` →
`out/soong/docs/soong_build.html`.

## Android.bp

```blueprint
cc_defaults {
    name: "libfoo_defaults",
    cflags: ["-Wall", "-Werror"],
    shared_libs: ["liblog"],
}

cc_library {
    name: "libfoo",
    defaults: ["libfoo_defaults"],
    srcs: ["src/**/*.cpp"],          // globs are allowed
    export_include_dirs: ["include"],
    arch: {
        arm64: { srcs: ["arm64/fast.cpp"] },
        x86_64: { srcs: ["x86/fast.cpp"] },
    },
}

java_library {
    name: "foo-java",
    srcs: ["java/**/*.java"],
}
```

- Declarative only: no `if`, no variables computed at build time. Variation goes through
  `arch:`, `target:` (`android:`, `host:`), `multilib:`, `product_variables:` or a Go module
  type in Soong.
- `name` is global: two modules with the same name break the build, except in different
  `soong_namespace`s or prebuilts.
- Share settings with `*_defaults`, not copy-paste.
- Namespaces: `soong_namespace { imports: [...] }` in the directory; the product must list it
  in `PRODUCT_SOONG_NAMESPACES` while Make and Soong coexist.
- Format: `bpfmt -w .`. Check: `m nothing`.
- Common types: `cc_binary`, `cc_library(_shared|_static)`, `cc_test`, `java_library`,
  `android_app`, `android_test`, `rust_library`, `aidl_interface`, `prebuilt_etc`,
  `filegroup`, `genrule`.

## aconfig feature launch flags

Trunk Stable snaps every release from one main branch, so unfinished work ships disabled
behind a flag. Flow: declare → wrap → set the value per release config → test both states.

Declare (`flags.aconfig`):

```text
package: "com.example.android.foo.flags"
container: "system"

flag {
    name: "new_layout"
    namespace: "foo"
    description: "Use the new layout engine"
    bug: "123456789"
}
```

Build glue (`Android.bp`):

```blueprint
aconfig_declarations {
    name: "foo_flags",
    package: "com.example.android.foo.flags",
    container: "system",
    srcs: ["flags.aconfig"],
}

java_aconfig_library {
    name: "foo_flags_java_lib",
    aconfig_declarations: "foo_flags",
}

cc_aconfig_library {
    name: "foo_flags_c_lib",
    aconfig_declarations: "foo_flags",
}
```

Use (add the library to the consumer's `static_libs` / `shared_libs`):

```java
import com.example.android.foo.flags.Flags;

if (Flags.newLayout()) {
    renderNew();
} else {
    renderOld();
}
```

```cpp
#include <com_example_android_foo_flags.h>

if (com::example::android::foo::flags::new_layout()) { /* ... */ }
```

Rules:

- One flag per behaviour change; keep the old path intact until the flag is removed.
- Values are set by release configs (`aosp_current` for development). Google doesn't take
  changes to its release configs' values.
- Test both states. In Java tests use `SetFlagsRule` (`@EnableFlags` / `@DisableFlags`)
  rather than flipping global state.
- At runtime on a `userdebug` build: `adb shell aflags list`, then override read-write flags
  with `aflags enable|disable <package>.<flag>` (older builds: `device_config put <namespace>
<package>.<flag> true`) and reboot.
- Once launched, remove the flag and the dead branch in a follow-up change.
