// Package gatekeeper declares domain-level configuration errors.
package gatekeeper

import "errors"

var (
	ErrConfigurationNotFound = errors.New("gatekeeper configuration not found")
	ErrEmptyConfigurationUpdate = errors.New("configuration update contains no fields")
	ErrInvalidIPLimit = errors.New("IP limit must be greater than zero")
	ErrInvalidAccountLimit = errors.New("account limit must be greater than zero")
	ErrInvalidWindowDuration = errors.New("window duration must be greater than zero")
	ErrInvalidRejectionMessage = errors.New("rejection message cannot be empty")
)
