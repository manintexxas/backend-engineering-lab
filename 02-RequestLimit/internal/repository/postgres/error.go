package gatekeeper

import "errors"

var (
	ErrConfigNotFound          = errors.New("gatekeeper configuration not found")
	ErrDBConNil                = errors.New("database connection is nil")
	ErrEmptConfigurationUpdate = errors.New("configuration update contains no fields")
)

var (
	ErrDevelopmentOnly         = errors.New("configuration update is only available in development environment")
	ErrInvalidIPLimit          = errors.New("IP limit must be greater than zero")
	ErrInvalidAccountLimit     = errors.New("account limit must be greater than zero")
	ErrInvalidWindowDuration   = errors.New("window duration must be greater than zero")
	ErrInvalidRejectionMessage = errors.New("rejection message cannot be empty")
	ErrRepoIsNil               = errors.New("gatekeeper repository is nil")
)
