// Contains helpers for generating public-facing identifiers that are separate from the database UUID.
package service


import (
	"crypto/rand"
	"fmt"
	"math/big"
)

func newProgramID() (ProgramID) {
	const (
		minID = 1000
		rangeID = 9000
	)

	n, err := rand.Int(
		rand.Reader,
		big.NewInt(rangeID),
	)
	if err != nil {
		return ""
	}

	id := minID + int(n.Int64())

	return ProgramID(fmt.Sprintf("UTP-%04d", id))
}
