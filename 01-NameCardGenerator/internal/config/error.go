// Centralizes configuration errors so callers do not need to depend on error-message text.
package config

import "errors"

var (
	ErrPortOutOfRange = errors.New("APP_PORT must be between 1 and 65535")
	ErrDatabaseUrlEmpty = errors.New("DATABASE_URL is required")
	ErrMaxOpenBelZero = errors.New("DB_MAX_OPEN_CONNS must be greater than 0")
	ErrMaxIdleOutOgfRange = errors.New("DB_MAX_IDLE_CONNS must be between 0 and DB_MAX_OPEN_CONNS")
	ErrMaxLifeTimeZero = errors.New("DB_CONN_MAX_LIFETIME must be greater than 0")
	ErrMaxIdleZero = errors.New("DB_CONN_MAX_IDLE_TIME cannot be negative")
 
)
