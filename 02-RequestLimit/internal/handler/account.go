// Package handler maps account HTTP requests to service calls and JSON responses.
package handler

import (
	"context"
	"net/http"

	domain "02-RequestLimit/internal/domain/account"
	"02-RequestLimit/internal/handler/dto"
)

// ActiveAccountService defines the account use case required by this handler.
type ActiveAccountService interface {
	ListActiveAccounts(ctx context.Context) ([]domain.Account, error)
}

// AccountHandler handles requests related to pre-seeded accounts.
type AccountHandler struct {
	service ActiveAccountService
}

// NewAccountHandler creates an account handler.
func NewAccountHandler(service ActiveAccountService) *AccountHandler {
	return &AccountHandler{service: service}
}

// ListActiveAccounts returns accounts that can be selected by the frontend.
func (h *AccountHandler) ListActiveAccounts(w http.ResponseWriter, r *http.Request) {
	accounts, err := h.service.ListActiveAccounts(r.Context())
	if err != nil {
		writeError(w, http.StatusInternalServerError, "could not retrieve accounts")
		return
	}
	writeJSON(w, http.StatusOK, dto.NewAccountResponses(accounts))
}
