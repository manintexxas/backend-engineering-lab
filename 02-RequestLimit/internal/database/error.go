// Package database declares errors for database initialization.
package database

import "errors"

var ErrDBConfigInvalid = errors.New("database config is nil")
