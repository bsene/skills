# Build, run, test and contribute

Source: [source.android.com/docs/setup](https://source.android.com/docs/setup).

## Host

- 64-bit x86 Linux, glibc ≥ 2.17. Ubuntu LTS is the tested distro.
- ≥ 400 GB disk (≈ 250 GB checkout + 150 GB build), ≥ 64 GB RAM.
- Ubuntu packages:

```sh
sudo apt-get install git-core gnupg flex bison build-essential zip curl zlib1g-dev \
  libc6-dev-i386 x11proto-core-dev libx11-dev lib32z1-dev libgl1-mesa-dev \
  libxml2-utils xsltproc unzip fontconfig
sudo apt-get install repo && repo version   # needs 2.4+
```

## Sync

External contributors work on `android-latest-release`, a read-only copy of Google's
release branch. Accepted changes are cherry-picked internally.

```sh
mkdir aosp && cd aosp
repo init --partial-clone --no-use-superproject -b android-latest-release \
  -u https://android.googlesource.com/platform/manifest
repo sync -c -j8          # first sync: over an hour
repo sync .               # later: just the current project
```

Pixel hardware needs vendor binaries. Cuttlefish runs AOSP as is.

## Build

```sh
source build/envsetup.sh          # every new shell; `hmm` lists helpers
lunch aosp_cf_x86_64_only_phone-aosp_current-userdebug
m                                  # full build into $OUT_DIR (default out/)
m <module>                         # one module and its deps
mm                                 # modules in the current directory
m nothing                          # parse build files only
m help                             # list build goals
```

Variants: `user` (production, limited access), `userdebug` (production-like plus root and
debugging), `eng` (fastest build, extra dev tools).

## Run on Cuttlefish

One-time host setup:

```sh
sudo apt install -y git devscripts equivs config-package-dev debhelper-compat golang curl
git clone https://github.com/google/android-cuttlefish && cd android-cuttlefish
tools/buildutils/build_packages.sh
sudo apt install -y ./cuttlefish-base_*.deb ./cuttlefish-user_*.deb
sudo usermod -aG kvm,cvdnetwork,render $USER && sudo reboot
```

Launch after building a `aosp_cf_*` target:

```sh
launch_cvd --daemon        # web UI at https://localhost:8443, reachable through adb
stop_cvd || true
```

## Flash a device

```sh
adb reboot bootloader
fastboot flashall -w       # -w wipes userdata
```

Iterating on one module with a `userdebug` build: `adb root && adb remount`, then
`adb sync` and `adb reboot` (or restart the process).

## Test with atest

```sh
atest FrameworksServicesTests                       # module
atest CtsVideoTestCases:VideoEncoderDecoderTest     # class
atest FrameworksServicesTests:ScreenDecorWindowTests#testFlagChange
atest -d MyTest  # first run, keep setup; then:
atest -t MyTest  # test-only rerun, skips build/install
atest MyTest --iterations 5          # or --rerun-until-failure
atest --test-mapping path/to/project:postsubmit
atest --host MyHostTest
atest --dry-run MyTest               # print the commands
```

Steps: `-b` build, `-i` install, `-t` test (combine, e.g. `-it`). `-s <serial>` picks a
device. `-m` refreshes module-info after adding a module.

Declare tests in the project's `TEST_MAPPING`:

```json
{
  "presubmit": [{ "name": "MyModuleTests" }],
  "postsubmit": [{ "name": "MyModuleSlowTests" }]
}
```

CTS (compatibility) and VTS (vendor interface) suites run through TradeFed. Run single
modules with atest, e.g. `atest CtsVideoTestCases`.

## Contribute

1. Sign the CLA (individual or corporate) and set up Gerrit at
   [android-review.googlesource.com](https://android-review.googlesource.com/).
2. Work on a topic branch, then commit and upload:

```sh
repo start my-fix .
# edit, build, atest
git add -A && git commit -s
repo upload .
```

3. Commit message: subject ≤ 50 chars, blank line, body wrapped at 72, then trailers:

```text
Fix NPE when display is removed during rotation

Explain why the change is needed and what it does.

Bug: 123456789
Test: atest WmTests:DisplayRotationTests
```

4. Address review: `git add -A && git commit --amend && repo upload .` (the `Change-Id`
   trailer keeps it the same Gerrit change).
5. Conflicts: `repo sync .` then `repo rebase .`, fix, `git rebase --continue`.
6. Ask reviewers via Gerrit "Suggest owners" (from `OWNERS`). Only Google employees can
   give Code-Review +2.
