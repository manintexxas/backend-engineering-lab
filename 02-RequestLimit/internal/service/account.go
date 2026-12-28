// Package service coordinates account identity use cases.
package service

import (
	"context"
	"fmt"

	domain "02-RequestLimit/internal/domain/account"
)

// AccountRepository defines the account data required by this service.
type AccountRepository interface {
	ListActiveAccounts(ctx context.Context) ([]domain.Account, error)
}

// AccountService exposes active pre-seeded accounts to the API.
type AccountService struct {
	repository AccountRepository
}

// NewAccountService creates an account service.
func NewAccountService(repository AccountRepository) (*AccountService, error) {
	if repository == nil {
		return nil, ErrAccountRepositoryNil
	}
	return &AccountService{repository: repository}, nil
}

// ListActiveAccounts returns accounts that are allowed to send requests.
func (s *AccountService) ListActiveAccounts(ctx context.Context) ([]domain.Account, error) {
	accounts, err := s.repository.ListActiveAccounts(ctx)
	if err != nil {
		return nil, fmt.Errorf("list active accounts: %w", err)
	}
	return accounts, nil
}
