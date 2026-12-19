// Defines domain and service errors for invalid card data or missing service dependencies.
package service

import "errors"

var (
	ErrNameLength          = errors.New("name must be between 2 - 50 character")
	ErrDateOfBirthRequired = errors.New("date or birth cannot be empty")
	ErrDateOfBirthInvalid  = errors.New("date of birth is invalid")
	ErrNameCardNil         = errors.New("name card is nil")
	ErrRepositoryNil       = errors.New("name card repository is nil")
)
