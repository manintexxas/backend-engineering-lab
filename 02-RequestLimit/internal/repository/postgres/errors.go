// Package postgres declares errors raised by PostgreSQL repository constructors.
package postgres

import "errors"

var ErrDBNil = errors.New("database connection is nil")
