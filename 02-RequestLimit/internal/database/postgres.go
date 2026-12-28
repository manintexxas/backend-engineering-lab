// Package database creates and verifies the PostgreSQL connection pool.
package database

import (
	"context"
	"database/sql"
	"fmt"
	"time"

	_ "github.com/jackc/pgx/v5/stdlib"

	"02-RequestLimit/internal/config"
)

func NewPostgres(cfg *config.Config) (*sql.DB, error) {
	if cfg == nil { return nil, ErrDBConfigInvalid }
	db, err := sql.Open("pgx", cfg.DatabaseURL)
	if err != nil { return nil, fmt.Errorf("open database: %w", err) }

	db.SetMaxOpenConns(cfg.DBMaxOpenConns)
	db.SetMaxIdleConns(cfg.DBMaxIdleConns)
	db.SetConnMaxLifetime(cfg.DBConnMaxLifetime)
	db.SetConnMaxIdleTime(cfg.DBConnMaxIdleTime)

	ctx, cancel := context.WithTimeout(context.Background(), 5*time.Second)
	defer cancel()
	if err := db.PingContext(ctx); err != nil {
		_ = db.Close()
		return nil, fmt.Errorf("ping database: %w", err)
	}
	return db, nil
}
