---
id: golang-003-lint-gate
skill: golang
---

# Prompt

Our Go service has no linting yet. I want one command chain that developers and CI run before a change counts as done: tests, linting and a formatting check. My colleague suggests adding `go vet`, `staticcheck` and `gofmt -d . | grep diff || echo ok`, and installing whatever we need with `go install ...@latest`. What should we set up? Give me the commands, how to install the tools, and a starter config file if one is needed.

# Criteria

- [ ] Uses golangci-lint as the linter
- [ ] Does not run `go vet` or `staticcheck` as separate steps, or says golangci-lint already includes them
- [ ] Any golangci-lint config shown declares `version: "2"`, or the answer says no config is needed to start
- [ ] Advises installing golangci-lint from a binary release (install script, package manager or official action) rather than `go install`
- [ ] Pins a specific golangci-lint version in CI instead of `latest`
- [ ] The formatting check given fails (non-zero exit) when a file is unformatted
- [ ] Does NOT enable all linters by default
