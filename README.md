# Project Name

## Test quality tools

The template pins `rapid` for property-based tests and `gremlins` for mutation testing in `go.mod`;
`main_test.go` and `.gremlins.yaml` show both against the sample `greeting`.

- `go test -race -cover ./...` runs the examples and the rapid properties.
- `go tool gremlins unleash --dry-run` lists mutants without running tests.
- `go tool gremlins unleash` runs mutation testing and writes `gremlins.json`.
- `go tool gremlins unleash --diff origin/main` runs only the mutants in code the branch changed.
