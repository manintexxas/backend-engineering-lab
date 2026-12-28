// Package config loads and validates environment-backed application settings.
package config

import (
	"errors"
	"fmt"
	"os"
	"strconv"
	"strings"
	"time"

	"github.com/joho/godotenv"
)

type Config struct {
	AppEnv string
	AppHost string
	AppPort int
	DatabaseURL string
	DBMaxOpenConns int
	DBMaxIdleConns int
	DBConnMaxLifetime time.Duration
	DBConnMaxIdleTime time.Duration
}

func getEnv(key, fallback string) string {
	value := strings.TrimSpace(os.Getenv(key))
	if value == "" { return fallback }
	return value
}

func getEnvInt(key string, fallback int) (int, error) {
	value := strings.TrimSpace(os.Getenv(key))
	if value == "" { return fallback, nil }
	result, err := strconv.Atoi(value)
	if err != nil { return 0, fmt.Errorf("%s must be an integer: %w", key, err) }
	return result, nil
}

func getEnvDuration(key string, fallback time.Duration) (time.Duration, error) {
	value := strings.TrimSpace(os.Getenv(key))
	if value == "" { return fallback, nil }
	result, err := time.ParseDuration(value)
	if err != nil { return 0, fmt.Errorf("%s has an invalid duration: %w", key, err) }
	return result, nil
}

// Load reads .env when present, then validates all application and database settings.
func Load() (*Config, error) {
	if err := godotenv.Load(); err != nil && !errors.Is(err, os.ErrNotExist) {
		return nil, fmt.Errorf("load environment: %w", err)
	}
	port, err := getEnvInt("APP_PORT", 8080)
	if err != nil { return nil, err }
	if port < 1 || port > 65535 { return nil, ErrPortOutOfRange }

	databaseURL := getEnv("DATABASE_URL", "")
	if databaseURL == "" { return nil, ErrDatabaseURLEmpty }

	maxOpen, err := getEnvInt("DB_MAX_OPEN_CONNS", 10)
	if err != nil { return nil, err }
	maxIdle, err := getEnvInt("DB_MAX_IDLE_CONNS", 5)
	if err != nil { return nil, err }
	maxLifetime, err := getEnvDuration("DB_CONN_MAX_LIFETIME", 30*time.Minute)
	if err != nil { return nil, err }
	maxIdleTime, err := getEnvDuration("DB_CONN_MAX_IDLE_TIME", 5*time.Minute)
	if err != nil { return nil, err }

	if maxOpen <= 0 { return nil, ErrMaxOpenConnsInvalid }
	if maxIdle < 0 || maxIdle > maxOpen { return nil, ErrMaxIdleConnsInvalid }
	if maxLifetime <= 0 { return nil, ErrConnMaxLifetimeInvalid }
	if maxIdleTime < 0 { return nil, ErrConnMaxIdleTimeInvalid }

	return &Config{
		AppEnv: getEnv("APP_ENV", "development"),
		AppHost: getEnv("APP_HOST", "127.0.0.1"),
		AppPort: port,
		DatabaseURL: databaseURL,
		DBMaxOpenConns: maxOpen,
		DBMaxIdleConns: maxIdle,
		DBConnMaxLifetime: maxLifetime,
		DBConnMaxIdleTime: maxIdleTime,
	}, nil
}
