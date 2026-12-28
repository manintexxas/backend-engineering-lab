// Package service declares application-layer dependency and environment errors.
package service

import "errors"

var (
	ErrConfigurationUpdateDevelopmentOnly = errors.New("configuration update is only available in development")
	ErrGatekeeperRepositoryNil             = errors.New("Gatekeeper configuration repository is nil")
	ErrAccountRepositoryNil                = errors.New("account repository is nil")
	ErrIPRepositoryNil                     = errors.New("IP repository is nil")
)
