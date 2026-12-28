// Defines errors for invalid database setup dependencies.
package database

import "fmt"

var (
	ErrDBConfigInvalid = fmt.Errorf("database config is nil")
)
