// Package main wires dependencies, starts the HTTP API, and handles graceful shutdown.
package main

import (
	"context"
	"errors"
	"fmt"
	"log"
	"net/http"
	"os"
	"os/signal"
	"strings"
	"syscall"
	"time"

	"02-RequestLimit/internal/config"
	"02-RequestLimit/internal/database"
	"02-RequestLimit/internal/handler"
	"02-RequestLimit/internal/repository/postgres"
	"02-RequestLimit/internal/router"
	"02-RequestLimit/internal/service"
)

func main() {
	if err := run(); err != nil { log.Fatal(err) }
}

func run() error {
	cfg, err := config.Load()
	if err != nil { return fmt.Errorf("load application config: %w", err) }

	db, err := database.NewPostgres(cfg)
	if err != nil { return fmt.Errorf("initialize database: %w", err) }
	defer db.Close()

	repository, err := postgres.NewGatekeeperRepository(db)
	if err != nil { return fmt.Errorf("initialize Gatekeeper repository: %w", err) }
	gatekeeperService, err := service.NewGatekeeperService(repository, cfg.AppEnv)
	if err != nil { return fmt.Errorf("initialize Gatekeeper service: %w", err) }

	api := router.New(router.Dependencies{
		GatekeeperHandler: handler.NewGatekeeperHandler(gatekeeperService),
		AllowedOrigins: splitOrigins(os.Getenv("CORS_ALLOWED_ORIGINS")),
	})
	server := &http.Server{
		Addr: fmt.Sprintf("%s:%d", cfg.AppHost, cfg.AppPort),
		Handler: api,
		ReadHeaderTimeout: 5*time.Second,
	}

	serverErrors := make(chan error, 1)
	go func() {
		log.Printf("API listening on %s", server.Addr)
		serverErrors <- server.ListenAndServe()
	}()

	ctx, stop := signal.NotifyContext(context.Background(), os.Interrupt, syscall.SIGTERM)
	defer stop()
	select {
	case err := <-serverErrors:
		if !errors.Is(err, http.ErrServerClosed) { return fmt.Errorf("run HTTP server: %w", err) }
	case <-ctx.Done():
		shutdownCtx, cancel := context.WithTimeout(context.Background(), 10*time.Second)
		defer cancel()
		if err := server.Shutdown(shutdownCtx); err != nil { return fmt.Errorf("shutdown HTTP server: %w", err) }
	}
	return nil
}

func splitOrigins(value string) []string {
	if strings.TrimSpace(value) == "" { return nil }
	parts := strings.Split(value, ",")
	origins := make([]string, 0, len(parts))
	for _, part := range parts {
		if origin := strings.TrimSpace(part); origin != "" { origins = append(origins, origin) }
	}
	return origins
}
