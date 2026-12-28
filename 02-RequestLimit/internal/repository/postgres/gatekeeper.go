package gatekeeper

import (
	"context"
	"database/sql"
	"errors"
	"fmt"
	"time"
)

type Repository struct {
	db *sql.DB
}

func NewRepository(db *sql.DB) (*Repository, error) {
	if db == nil {
		return nil, ErrDBConNil
	}

	return &Repository{
		db: db,
	}, nil
}

func (r *Repository) GetConfiguration(ctx context.Context) (*Configuration, error) {
	const query = `
		SELECT
			id,
			ip_limit,
			account_limit,
			EXTRACT(EPOCH FROM window_duration)::DOUBLE PRECISION,
			ip_limit_enabled,
			account_limiter_enabled,
			rejection_message,
			retry_after_enabled,
			created_at,
			updated_at
		FROM gatekeeper.configurations
		WHERE id = 1;
	`

	var cfg Configuration
	var WindowSeconds float64

	err := r.db.QueryRowContext(ctx, query).Scan(
		&cfg.ID,
		&cfg.IPLimit,
		&cfg.AccountLimit,
		&WindowSeconds,
		&cfg.IPLimiterEnabled,
		&cfg.AccountLimiterEnabled,
		&cfg.RejectionMessage,
		&cfg.RetryAfterEnabled,
		&cfg.CreatedAt,
		&cfg.UpdatedAt,
	)

	if err != nil {
		if errors.Is(err, sql.ErrNoRows) {
			return nil, ErrConfigNotFound
		}

		return nil, fmt.Errorf("get gatekeeper configuration: %w", err)
	}

	cfg.WindowDuration = time.Duration(WindowSeconds * float64(time.Second))

	return &cfg, nil
}

func (r *Repository) UpdateConfiguration(ctx context.Context, update ConfigurationUpdate) (*Configuration, error) {
	if update.IsEmpty() {
		return nil, ErrEmptConfigurationUpdate
	}

	var (
		ipLimit               any
		accountLimit          any
		windowSeconds         any
		ipLimiterEnabled      any
		accountLimiterEnabled any
		rejectionMessage      any
		retryAfterEnabled     any
	)

	if update.IPLimit != nil {
		ipLimit = *update.IPLimit
	}

	if update.AccountLimit != nil {
		accountLimit = *update.AccountLimit
	}

	if update.WindowDuration != nil {
		windowSeconds = update.WindowDuration.Seconds()
	}

	if update.IPLimiterEnabled != nil {
		ipLimiterEnabled = *update.IPLimiterEnabled
	}

	if update.AccountLimiterEnabled != nil {
		accountLimiterEnabled = *update.AccountLimiterEnabled
	}

	if update.RejectionMessage != nil {
		rejectionMessage = *update.RejectionMessage
	}

	if update.RetryAfterEnabled != nil {
		retryAfterEnabled = *update.RetryAfterEnabled
	}

	const query = `
		UPDATE gatekeeper.configurations
		SET
			ip_limit = COALESCE($1, ip_limit),
			account_limit = COALESCE($2, account_limit),
			window_duration = COALESCE(
				make_interval(secs => $3),
				window_duration
			),
			ip_limit_enabled = COALESCE(
				$4,
				ip_limit_enabled
			),
			account_limiter_enabled = COALESCE(
				$5,
				account_limiter_enabled
			),
			rejection_message = COALESCE(
				$6,
				rejection_message
			),
			retry_after_enabled = COALESCE(
				$7,
				retry_after_enabled
			),
			updated_at = NOW()
		WHERE id = 1
		RETURNING
			id,
			ip_limit,
			account_limit,
			EXTRACT(EPOCH FROM window_duration)::DOUBLE PRECISION,
			ip_limit_enabled,
			account_limiter_enabled,
			rejection_message,
			retry_after_enabled,
			created_at,
			updated_at;
	`

	var (
		cfg                 Configuration
		windowSecondsResult float64
	)

	err := r.db.QueryRowContext(
		ctx,
		query,
		ipLimit,
		accountLimit,
		windowSeconds,
		ipLimiterEnabled,
		accountLimiterEnabled,
		rejectionMessage,
		retryAfterEnabled,
	).Scan(
		&cfg.ID,
		&cfg.IPLimit,
		&cfg.AccountLimit,
		&windowSecondsResult,
		&cfg.IPLimiterEnabled,
		&cfg.AccountLimiterEnabled,
		&cfg.RejectionMessage,
		&cfg.RetryAfterEnabled,
		&cfg.CreatedAt,
		&cfg.UpdatedAt,
	)

	if err != nil {
		if errors.Is(err, sql.ErrNoRows) {
			return nil, ErrConfigNotFound
		}

		return nil, fmt.Errorf(
			"update gatekeeper configuration: %w",
			err,
		)
	}

	cfg.WindowDuration = time.Duration(
		windowSecondsResult * float64(time.Second),
	)

	return &cfg, nil
}
