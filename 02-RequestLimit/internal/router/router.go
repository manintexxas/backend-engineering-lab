// Package router registers API routes and wraps them with shared middleware.
package router

import (
	"net/http"

	"02-RequestLimit/internal/handler"
	"02-RequestLimit/internal/middleware"
)

type Dependencies struct {
	GatekeeperHandler *handler.GatekeeperHandler
	AllowedOrigins []string
}

func New(deps Dependencies) http.Handler {
	mux := http.NewServeMux()
	mux.HandleFunc("GET /api/v1/configurations", deps.GatekeeperHandler.GetConfiguration)
	mux.HandleFunc("PATCH /api/v1/configurations", deps.GatekeeperHandler.UpdateConfiguration)
	mux.HandleFunc("GET /health", func(w http.ResponseWriter, r *http.Request) {
		w.WriteHeader(http.StatusOK)
		_, _ = w.Write([]byte("ok"))
	})
	return middleware.CORS(middleware.CORSConfig{AllowedOrigins: deps.AllowedOrigins})(mux)
}
