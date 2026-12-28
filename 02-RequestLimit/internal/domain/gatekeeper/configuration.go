// Package gatekeeper contains domain models independent of HTTP and SQL details.
package gatekeeper

import "time"

type Configuration struct {
	ID int16
	IPLimit int
	AccountLimit int
	WindowDuration time.Duration
	IPLimiterEnabled bool
	AccountLimiterEnabled bool
	RejectionMessage string
	RetryAfterEnabled bool
	CreatedAt time.Time
	UpdatedAt time.Time
}
