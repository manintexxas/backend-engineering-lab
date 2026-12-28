// Package postgres implements IP identity persistence in PostgreSQL.
package postgres

import (
	"context"
	"database/sql"
	"fmt"

	domain "02-RequestLimit/internal/domain/ip"
)

// IPRepository stores client IP addresses observed by the backend.
type IPRepository struct {
	db *sql.DB
}

// NewIPRepository creates an IP repository using the shared database connection.
func NewIPRepository(db *sql.DB) (*IPRepository, error) {
	if db == nil {
		return nil, ErrDBNil
	}
	return &IPRepository{db: db}, nil
}

// FindOrCreate returns the persisted row for an IP, inserting it when it does not exist.
func (r *IPRepository) FindOrCreate(ctx context.Context, address string) (*domain.Address, error) {
	const insertQuery = `
		INSERT INTO ip.ip_addresses (address)
		VALUES ($1::inet)
		ON CONFLICT (address) DO NOTHING;
	`
	if _, err := r.db.ExecContext(ctx, insertQuery, address); err != nil {
		return nil, fmt.Errorf("insert client IP address: %w", err)
	}

	const selectQuery = `
		SELECT id, host(address), created_at
		FROM ip.ip_addresses
		WHERE address = $1::inet;
	`
	var result domain.Address
	if err := r.db.QueryRowContext(ctx, selectQuery, address).Scan(
		&result.ID,
		&result.Value,
		&result.CreatedAt,
	); err != nil {
		return nil, fmt.Errorf("find client IP address: %w", err)
	}
	return &result, nil
}
