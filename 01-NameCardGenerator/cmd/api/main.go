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

func main() {
	if err := run(); err != nil {
		log.Fatalf("application error: %v", err)
	}
}

func run() error {
	// Load application configuration.
	cfg, err := config.Load()
	if err != nil {
		return fmt.Errorf("load config: %w", err)
	}

	// Establish database connection.
	db, err := database.NewPostgres(cfg)
	if err != nil {
		return fmt.Errorf("connect database: %w", err)
	}
	defer db.Close()

	// Initialize repository.
	repo, err := postgres.NewRepository(db)
	if err != nil {
		return fmt.Errorf("initialize repository: %w", err)
	}

	// Initialize service.
	nameCardService, err := service.NewNameCardService(repo)
	if err != nil {
		return fmt.Errorf("initialize service: %w", err)
	}

	// Initialize HTTP handler and router.
	handler := httpHandler.NewNameCardHandler(nameCardService)
	router := httpHandler.NewRouter(handler)

	// Enable localhost CORS only during development.
	var apiHandler http.Handler = router
	if cfg.AppEnv == "development" {
		apiHandler = httpHandler.DevelopmentCORS(router)
	}

	// Configure HTTP server.
	server := &http.Server{
		Addr:              fmt.Sprintf("%s:%d", cfg.AppHost, cfg.AppPort),
		Handler:           apiHandler,
		ReadHeaderTimeout: 5 * time.Second,
	}

	// Listen for termination signals.
	ctx, stop := signal.NotifyContext(
		context.Background(),
		os.Interrupt,
		syscall.SIGTERM,
	)
	defer stop()

	serverErr := make(chan error, 1)

	go func() {
		log.Printf("HTTP server listening on %s", server.Addr)

		if err := server.ListenAndServe(); err != nil &&
			!errors.Is(err, http.ErrServerClosed) {
			serverErr <- err
		}
	}()

	select {
	case err := <-serverErr:
		return fmt.Errorf("HTTP server: %w", err)

	case <-ctx.Done():
		log.Println("shutdown signal received")
	}

	// Gracefully shut down HTTP server.
	shutdownCtx, cancel := context.WithTimeout(
		context.Background(),
		10*time.Second,
	)
	defer cancel()

	if err := server.Shutdown(shutdownCtx); err != nil {
		_ = server.Close()
		return fmt.Errorf("shutdown HTTP server: %w", err)
	}

	log.Println("HTTP server stopped")

	return nil
}
