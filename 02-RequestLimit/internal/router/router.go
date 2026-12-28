// Package router registers API routes and wraps them with shared middleware.
package router

import (
	"net/http"

	"02-RequestLimit/internal/handler"
	"02-RequestLimit/internal/middleware"
)

// Dependencies contains the HTTP handlers and shared middleware configuration.
type Dependencies struct {
	GatekeeperHandler *handler.GatekeeperHandler
	AccountHandler    *handler.AccountHandler
	IPHandler         *handler.IPHandler
	AllowedOrigins    []string
}

// New registers API routes and applies shared middleware.
func New(deps Dependencies) http.Handler {
	mux := http.NewServeMux()
	mux.HandleFunc("GET /api/v1/configurations", deps.GatekeeperHandler.GetConfiguration)
	mux.HandleFunc("PATCH /api/v1/configurations", deps.GatekeeperHandler.UpdateConfiguration)
	mux.HandleFunc("GET /api/v1/accounts", deps.AccountHandler.ListActiveAccounts)
	mux.HandleFunc("GET /api/v1/ip", deps.IPHandler.GetClientIP)
	mux.HandleFunc("GET /health", func(w http.ResponseWriter, r *http.Request) {
		w.WriteHeader(http.StatusOK)
		_, _ = w.Write([]byte("ok"))
	})
	return middleware.CORS(middleware.CORSConfig{AllowedOrigins: deps.AllowedOrigins})(mux)
}
