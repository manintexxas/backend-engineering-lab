// Loads environment-backed application settings and validates values before the API server and database pool are initialized.
package config

import (
	"errors"
	"fmt"
	"os"
	"path/filepath"
	"strconv"
	"strings"
	"time"

	"github.com/joho/godotenv"
)

type Config struct {
	AppEnv  string
	AppHost string
	AppPort int

	DatabaseURL       string
	DBMaxOpenConns    int
	DBMaxIdleConns    int
	DBConnMaxLifetime time.Duration
	DBConnMaxIdleTime time.Duration

	PhotoStorageDir string
}

func getEnv(key, fallback string) string {
	value := strings.TrimSpace(os.Getenv(key))
	if value == "" {
		return fallback
	}
	return value
}

func getEnvInt(key string, fallback int) (int, error) {
	value := strings.TrimSpace(os.Getenv(key))
	if value == "" {
		return fallback, nil
	}
	result, err := strconv.Atoi(value)
	if err != nil {
		return 0, fmt.Errorf("%s must be an integer: %w", key, err)
	}
	return result, nil
}

func getEnvDuration(key string, fallback time.Duration) (time.Duration, error) {
	value := strings.TrimSpace(os.Getenv(key))
	if value == "" {
		return fallback, nil
	}
	result, err := time.ParseDuration(value)
	if err != nil {
		return 0, fmt.Errorf("%s has an invalid duration: %w", key, err)
	}
	return result, nil
}

func Load() (*Config, error) {
	if err := godotenv.Load(); err != nil &&
		!errors.Is(err, os.ErrNotExist) {
		return nil, fmt.Errorf("load environment: %w", err)
	}

	appEnv := getEnv("APP_ENV", "development")
	appHost := getEnv("APP_HOST", "127.0.0.1")
	appPort, err := getEnvInt("APP_PORT", 8080)
	if err != nil {
		return nil, err
	}
	if appPort < 1 || appPort > 65535 {
		return nil, ErrPortOutOfRange
	}

	databaseURL := getEnv("DATABASE_URL", "")
	if databaseURL == "" {
		return nil, ErrDatabaseUrlEmpty
	}

	maxOpen, err := getEnvInt("DB_MAX_OPEN_CONNS", 10)
	if err != nil {
		return nil, err
	}
	maxIdle, err := getEnvInt("DB_MAX_IDLE_CONNS", 5)
	if err != nil {
		return nil, err
	}
	maxLifeTime, err := getEnvDuration("DB_CONN_MAX_LIFETIME", 30*time.Minute)
	if err != nil {
		return nil, err
	}
	maxIdleTime, err := getEnvDuration("DB_CONN_MAX_IDLE_TIME", 5*time.Minute)
	if err != nil {
		return nil, err
	}

	photoStorageDir, err := filepath.Abs(
		getEnv("PHOTO_STORAGE_DIR", filepath.Join("storage", "photos")),
	)
	if err != nil {
		return nil, fmt.Errorf("resolve photo storage directory: %w", err)
	}

	return &Config{
		AppEnv:            appEnv,
		AppHost:           appHost,
		AppPort:           appPort,
		DatabaseURL:       databaseURL,
		DBMaxOpenConns:    maxOpen,
		DBMaxIdleConns:    maxIdle,
		DBConnMaxLifetime: maxLifeTime,
		DBConnMaxIdleTime: maxIdleTime,
		PhotoStorageDir:   photoStorageDir,
	}, nil
}
