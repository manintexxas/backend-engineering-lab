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
	lifecycleworker "01-NameCardGenerator/internal/worker"
)

func main() {
	if err := run(); err != nil {
		log.Fatalf("application error: %v", err)
	}
}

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

	repo, err := postgres.NewRepository(db)
	if err != nil {
		return fmt.Errorf("initialize repository: %w", err)
	}
	nameCardService, err := service.NewNameCardService(repo)
	if err != nil {
		return fmt.Errorf("initialize service: %w", err)
	}

	handler := httpHandler.NewNameCardHandler(nameCardService, cfg.PhotoStorageDir)
	router := httpHandler.NewRouter(handler)
	var apiHandler http.Handler = router
	if cfg.AppEnv == "development" {
		apiHandler = httpHandler.DevelopmentCORS(router)
	}

	server := &http.Server{
		Addr:              fmt.Sprintf("%s:%d", cfg.AppHost, cfg.AppPort),
		Handler:           apiHandler,
		ReadHeaderTimeout: 5 * time.Second,
	}
	ctx, stop := signal.NotifyContext(context.Background(), os.Interrupt, syscall.SIGTERM)
	defer stop()

	go lifecycleworker.NewNameCardLifecycleWorker(repo).Run(ctx)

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
