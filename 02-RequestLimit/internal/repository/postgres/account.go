// Package postgres implements account identity queries in PostgreSQL.
package postgres

import (
	"context"
	"database/sql"
	"fmt"

	domain "02-RequestLimit/internal/domain/account"
)

// AccountRepository reads the accounts pre-seeded in PostgreSQL.
type AccountRepository struct {
	db *sql.DB
}

// NewAccountRepository creates an account repository using the shared database connection.
func NewAccountRepository(db *sql.DB) (*AccountRepository, error) {
	if db == nil {
		return nil, ErrDBNil
	}
	return &AccountRepository{db: db}, nil
}

// ListActiveAccounts returns active accounts ordered by username.
func (r *AccountRepository) ListActiveAccounts(ctx context.Context) ([]domain.Account, error) {
	const query = `
		SELECT id::text, username, is_active, created_at
		FROM account.accounts
		WHERE is_active = TRUE
		ORDER BY username ASC;
	`

	rows, err := r.db.QueryContext(ctx, query)
	if err != nil {
		return nil, fmt.Errorf("query active accounts: %w", err)
	}
	defer rows.Close()

	accounts := make([]domain.Account, 0)
	for rows.Next() {
		var account domain.Account
		if err := rows.Scan(&account.ID, &account.Username, &account.IsActive, &account.CreatedAt); err != nil {
			return nil, fmt.Errorf("scan active account: %w", err)
		}
		accounts = append(accounts, account)
	}
	if err := rows.Err(); err != nil {
		return nil, fmt.Errorf("iterate active accounts: %w", err)
	}
	return accounts, nil
}
