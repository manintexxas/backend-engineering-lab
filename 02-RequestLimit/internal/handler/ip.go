// Package handler maps client IP HTTP requests to service calls and JSON responses.
package handler

import (
	"context"
	"errors"
	"net/http"

	domain "02-RequestLimit/internal/domain/ip"
	"02-RequestLimit/internal/handler/dto"
)

// ClientIPService defines the IP use case required by this handler.
type ClientIPService interface {
	ResolveClientAddress(ctx context.Context, remoteAddr string) (*domain.Address, error)
}

// IPHandler handles requests that identify the HTTP connection's client IP.
type IPHandler struct {
	service ClientIPService
}

// NewIPHandler creates an IP handler.
func NewIPHandler(service ClientIPService) *IPHandler {
	return &IPHandler{service: service}
}

// GetClientIP resolves the peer IP from the HTTP connection, never from a frontend field.
func (h *IPHandler) GetClientIP(w http.ResponseWriter, r *http.Request) {
	address, err := h.service.ResolveClientAddress(r.Context(), r.RemoteAddr)
	if err != nil {
		if errors.Is(err, domain.ErrInvalidRemoteAddress) {
			writeError(w, http.StatusBadRequest, "could not determine client IP address")
			return
		}
		writeError(w, http.StatusInternalServerError, "could not resolve client IP address")
		return
	}
	writeJSON(w, http.StatusOK, dto.NewIPAddressResponse(address))
}
