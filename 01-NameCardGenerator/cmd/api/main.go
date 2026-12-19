package main

import (
	"context"
	"errors"
	"fmt"
	"log"
	"net/http"
	"os"
	"os/signal"
	"syscall"
	"time"

	"01-NameCardGenerator/internal/config"
	"01-NameCardGenerator/internal/database"
	httpHandler "01-NameCardGenerator/internal/handler/http"
	"01-NameCardGenerator/internal/repository/postgres"
	"01-NameCardGenerator/internal/service"
)

// main starts the API process and reports startup or shutdown failures.
func main() {
	if err := run(); err != nil {
		log.Fatalf("application error: %v", err)
	}
}

// run wires application dependencies, starts the HTTP server, and handles graceful shutdown.
func run() error {
	cfg, err := config.Load()
	if err != nil {
		return fmt.Errorf("load config: %w", err)
	}
	db, err := database.NewPostgres(cfg)
	if err != nil {
		return fmt.Errorf("connect database: %w", err)
	}
	defer db.Close()

	// The repository is the persistence boundary between application logic and PostgreSQL.
	repo, err := postgres.NewRepository(db)
	if err != nil {
		return fmt.Errorf("initialize repository: %w", err)
	}
	// The service applies the application's name-card rules before persistence operations.
	nameCardService, err := service.NewNameCardService(repo)
	if err != nil {
		return fmt.Errorf("initialize service: %w", err)
	}

	// The HTTP handler translates between the transport format and application service calls.
	handler := httpHandler.NewNameCardHandler(nameCardService, cfg.PhotoStorageDir)
	router := httpHandler.NewRouter(handler)
	// Development CORS wraps the router only in development; other environments use the router directly.
	var apiHandler http.Handler = router
	if cfg.AppEnv == "development" {
		apiHandler = httpHandler.DevelopmentCORS(router)
	}

	// Keep server configuration explicit so transport limits and lifecycle are visible.
	server := &http.Server{
		Addr:              fmt.Sprintf("%s:%d", cfg.AppHost, cfg.AppPort),
		Handler:           apiHandler,
		ReadHeaderTimeout: 5 * time.Second,
	}
	// Convert OS termination signals into a context cancellation for graceful shutdown.
	ctx, stop := signal.NotifyContext(context.Background(), os.Interrupt, syscall.SIGTERM)
	defer stop()

	serverErr := make(chan error, 1)
	go func() {
		log.Printf("HTTP server listening on %s", server.Addr)
		if err := server.ListenAndServe(); err != nil && !errors.Is(err, http.ErrServerClosed) {
			serverErr <- err
		}
	}()

	select {
	case err := <-serverErr:
		return fmt.Errorf("HTTP server: %w", err)
	case <-ctx.Done():
		log.Println("shutdown signal received")
	}

	shutdownCtx, cancel := context.WithTimeout(context.Background(), 10*time.Second)
	defer cancel()
	if err := server.Shutdown(shutdownCtx); err != nil {
		_ = server.Close()
		return fmt.Errorf("shutdown HTTP server: %w", err)
	}
	log.Println("HTTP server stopped")
	return nil
}
