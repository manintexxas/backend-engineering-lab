// Package postgres implements Gatekeeper configuration persistence in PostgreSQL.
package postgres

import (
	"context"
	"database/sql"
	"errors"
	"fmt"
	"time"

	domain "02-RequestLimit/internal/domain/gatekeeper"
)

type GatekeeperRepository struct { db *sql.DB }

func NewGatekeeperRepository(db *sql.DB) (*GatekeeperRepository, error) {
	if db == nil { return nil, ErrDBNil }
	return &GatekeeperRepository{db: db}, nil
}

func (r *GatekeeperRepository) GetConfiguration(ctx context.Context) (*domain.Configuration, error) {
	const query = `
		SELECT id, ip_limit, account_limit,
			EXTRACT(EPOCH FROM window_duration)::DOUBLE PRECISION,
			ip_limit_enabled, account_limiter_enabled, rejection_message,
			retry_after_enabled, created_at, updated_at
		FROM gatekeeper.configurations
		WHERE id = 1;
	`
	var cfg domain.Configuration
	var seconds float64
	err := r.db.QueryRowContext(ctx, query).Scan(
		&cfg.ID, &cfg.IPLimit, &cfg.AccountLimit, &seconds,
		&cfg.IPLimiterEnabled, &cfg.AccountLimiterEnabled,
		&cfg.RejectionMessage, &cfg.RetryAfterEnabled,
		&cfg.CreatedAt, &cfg.UpdatedAt,
	)
	if err != nil {
		if errors.Is(err, sql.ErrNoRows) { return nil, domain.ErrConfigurationNotFound }
		return nil, fmt.Errorf("get Gatekeeper configuration: %w", err)
	}
	cfg.WindowDuration = time.Duration(seconds * float64(time.Second))
	return &cfg, nil
}

func (r *GatekeeperRepository) UpdateConfiguration(ctx context.Context, update domain.ConfigurationUpdate) (*domain.Configuration, error) {
	if update.IsEmpty() { return nil, domain.ErrEmptyConfigurationUpdate }

	var ipLimit, accountLimit, windowSeconds, ipEnabled, accountEnabled, message, retryEnabled any
	if update.IPLimit != nil { ipLimit = *update.IPLimit }
	if update.AccountLimit != nil { accountLimit = *update.AccountLimit }
	if update.WindowDuration != nil { windowSeconds = update.WindowDuration.Seconds() }
	if update.IPLimiterEnabled != nil { ipEnabled = *update.IPLimiterEnabled }
	if update.AccountLimiterEnabled != nil { accountEnabled = *update.AccountLimiterEnabled }
	if update.RejectionMessage != nil { message = *update.RejectionMessage }
	if update.RetryAfterEnabled != nil { retryEnabled = *update.RetryAfterEnabled }

	const query = `
		UPDATE gatekeeper.configurations
		SET ip_limit = COALESCE($1, ip_limit),
			account_limit = COALESCE($2, account_limit),
			window_duration = COALESCE(make_interval(secs => $3::double precision), window_duration),
			ip_limit_enabled = COALESCE($4, ip_limit_enabled),
			account_limiter_enabled = COALESCE($5, account_limiter_enabled),
			rejection_message = COALESCE($6, rejection_message),
			retry_after_enabled = COALESCE($7, retry_after_enabled),
			updated_at = NOW()
		WHERE id = 1
		RETURNING id, ip_limit, account_limit,
			EXTRACT(EPOCH FROM window_duration)::DOUBLE PRECISION,
			ip_limit_enabled, account_limiter_enabled, rejection_message,
			retry_after_enabled, created_at, updated_at;
	`
	var cfg domain.Configuration
	var seconds float64
	err := r.db.QueryRowContext(ctx, query,
		ipLimit, accountLimit, windowSeconds, ipEnabled,
		accountEnabled, message, retryEnabled,
	).Scan(
		&cfg.ID, &cfg.IPLimit, &cfg.AccountLimit, &seconds,
		&cfg.IPLimiterEnabled, &cfg.AccountLimiterEnabled,
		&cfg.RejectionMessage, &cfg.RetryAfterEnabled,
		&cfg.CreatedAt, &cfg.UpdatedAt,
	)
	if err != nil {
		if errors.Is(err, sql.ErrNoRows) { return nil, domain.ErrConfigurationNotFound }
		return nil, fmt.Errorf("update Gatekeeper configuration: %w", err)
	}
	cfg.WindowDuration = time.Duration(seconds * float64(time.Second))
	return &cfg, nil
}
