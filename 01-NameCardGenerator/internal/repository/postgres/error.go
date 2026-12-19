// Defines persistence-layer errors used to wrap database failures and report missing records or invalid repository inputs.
package postgres

import "errors"

var (
	ErrDatabaseNil       = errors.New("database connection is nil")
	ErrNameCardNil       = errors.New("name card is nil")
	ErrCreateNameCard    = errors.New("failed to create name card")
	ErrGetNameCard       = errors.New("failed to get name card")
	ErrListNameCards     = errors.New("failed to list name cards")
	ErrArchiveNameCard   = errors.New("failed to archive name card")
	ErrScanNameCard      = errors.New("failed to scan name card")
	ErrUpdateNameCard    = errors.New("failed to update name card")
	ErrRenewNameCard     = errors.New("failed to renew name card")
	ErrRecoverNameCard   = errors.New("failed to recover name card")
	ErrNameCardNotFound  = errors.New("name card not found")
)
