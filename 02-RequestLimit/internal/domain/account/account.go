// Package account contains account identity models used by the application.
package account

import "time"

// Account represents a pre-seeded account that can send API requests.
type Account struct {
	ID        string
	Username  string
	IsActive  bool
	CreatedAt time.Time
}
