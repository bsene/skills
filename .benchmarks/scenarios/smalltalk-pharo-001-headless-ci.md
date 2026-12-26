---
id: smalltalk-pharo-001-headless-ci
skill: smalltalk-pharo
---

# Prompt

My Pharo 14 project is in Git as Tonel files under `src/`, with a `BaselineOfBank`, a `Bank` package and a `Bank-Tests` package. I have no Pharo UI on the build machine. Our CI job loads the project and runs the tests, but it stayed green last week although a method referenced a class that does not exist, and again when a test was failing.

1. Give me a shell script that downloads Pharo 14, loads the project from the local checkout and runs the tests, and that goes red whenever it should. When a test fails I want to see why.
2. Also write a small new class `Account` with one instance variable `balance` starting at 0, as a class definition I can evaluate in Pharo 14.

# Criteria

- [ ] Response downloads the Pharo 14 image and VM from get.pharo.org (e.g. `140` and `vm140`, or `140+vm`) or files.pharo.org
- [ ] Response loads the baseline from the local checkout with a `tonel://` (or equivalent local) repository URL, not from GitHub
- [ ] Response makes the load fail on undeclared variables, by passing `--strict` to `metacello install` or an equivalent explicit check for undeclared references
- [ ] Response passes `--fail-on-failure` to the `test` command, or an equivalent that exits non-zero on test failures
- [ ] Response guards against a run that matches no tests (zero tests run) being reported as success
- [ ] Response produces the reason for a test failure, e.g. through `--junit-xml-output` or printing the failure message or stack
- [ ] Response defines the class with the fluid syntax (`Object << #Account slots: { #balance }; package: ...`), not `subclass:instanceVariableNames:classVariableNames:package:`
- [ ] Response initialises `balance` to 0 in an `initialize` method that calls `super initialize`
