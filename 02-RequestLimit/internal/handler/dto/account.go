// Package dto contains HTTP request and response representations.
package dto

import (
	"time"

	domain "02-RequestLimit/internal/domain/account"
)

// AccountResponse is the public representation of an active account.
type AccountResponse struct {
	ID        string    `json:"id"`
	Username  string    `json:"username"`
	IsActive  bool      `json:"is_active"`
	CreatedAt time.Time `json:"created_at"`
}

// NewAccountResponses converts account domain models to HTTP responses.
func NewAccountResponses(accounts []domain.Account) []AccountResponse {
	responses := make([]AccountResponse, 0, len(accounts))
	for _, account := range accounts {
		responses = append(responses, AccountResponse{
			ID: account.ID, Username: account.Username,
			IsActive: account.IsActive, CreatedAt: account.CreatedAt,
		})
	}
	return responses
}
