# Project Name

## Test quality tools

The template pins `rapid` for property-based tests and `gremlins` for mutation testing in `go.mod`;
`main_test.go` and `.gremlins.yaml` show both against the sample `greeting`.

- `go test -tags stateful -race -cover ./...` runs the examples and the rapid properties, plus the stateful tests.
- `go tool gremlins unleash --dry-run` lists mutants without running tests.
- `go tool gremlins unleash` runs mutation testing and writes `gremlins.json`.
- `go tool gremlins unleash --diff origin/main` runs only the mutants in code the branch changed.

CI runs the same tool through reusable workflows: `mutation-diff` in `ci.yml` comments the result for each pull
request (advisory, not in `all-green`), and `mutation.yml` runs weekly and files the surviving mutants in an Issue.

## Pure and stateful tests

A test file without a build tag is pure: its tests start no process, use no network, and write nothing outside a
temporary directory. A test that needs any of those goes in a file that starts with `//go:build stateful`
(`main_stateful_test.go` is the sample).

- `go test ./...` runs the pure tests only; pre-commit runs this.
- `go test -tags stateful ./...` runs all tests; CI runs this.

golangci-lint (`depguard`, rule `pure-tests`) rejects `os/exec`, `net`, `net/http` (and its subpackages), `net/rpc`, and
`net/smtp` in an untagged `_test.go` file; `net/url`, `net/netip`, and the other `net` subpackages stay allowed. Lint runs without the tag, so it does not load the stateful files. It reads imports only: a
pure test that reaches a process, the network, or a file through another package, or that mutates the environment
(`t.Setenv`), is not caught.
