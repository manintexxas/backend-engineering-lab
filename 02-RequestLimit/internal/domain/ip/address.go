// Package ip contains client IP identity models and validation errors.
package ip

import (
	"errors"
	"time"
)

var ErrInvalidRemoteAddress = errors.New("invalid client remote address")

// Address represents an IP address persisted by the backend.
type Address struct {
	ID        int64
	Value     string
	CreatedAt time.Time
}
