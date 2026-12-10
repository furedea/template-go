//go:build stateful

package main

import (
	"os/exec"
	"testing"

	"github.com/stretchr/testify/require"
)

func TestBinaryPrintsGreetingForGivenName(t *testing.T) {
	t.Parallel()

	out, err := exec.CommandContext(t.Context(), "go", "run", ".", "Gopher").Output()

	require.NoError(t, err)
	require.Equal(t, "Hello, Gopher!\n", string(out))
}
