// Package config declares errors for invalid environment and connection-pool settings.
package config

import "errors"

var (
	ErrPortOutOfRange = errors.New("APP_PORT must be between 1 and 65535")
	ErrDatabaseURLEmpty = errors.New("DATABASE_URL is required")
	ErrMaxOpenConnsInvalid = errors.New("DB_MAX_OPEN_CONNS must be greater than 0")
	ErrMaxIdleConnsInvalid = errors.New("DB_MAX_IDLE_CONNS must be between 0 and DB_MAX_OPEN_CONNS")
	ErrConnMaxLifetimeInvalid = errors.New("DB_CONN_MAX_LIFETIME must be greater than 0")
	ErrConnMaxIdleTimeInvalid = errors.New("DB_CONN_MAX_IDLE_TIME cannot be negative")
)
