// Package service applies Gatekeeper rules and coordinates repository operations.
package service

import (
	"context"
	"fmt"
	"strings"

	domain "02-RequestLimit/internal/domain/gatekeeper"
)

type GatekeeperConfigurationRepository interface {
	GetConfiguration(ctx context.Context) (*domain.Configuration, error)
	UpdateConfiguration(ctx context.Context, update domain.ConfigurationUpdate) (*domain.Configuration, error)
}

type GatekeeperService struct {
	repository GatekeeperConfigurationRepository
	appEnv string
}

func NewGatekeeperService(repository GatekeeperConfigurationRepository, appEnv string) (*GatekeeperService, error) {
	if repository == nil { return nil, ErrGatekeeperRepositoryNil }
	return &GatekeeperService{repository: repository, appEnv: strings.TrimSpace(appEnv)}, nil
}

func (s *GatekeeperService) GetConfiguration(ctx context.Context) (*domain.Configuration, error) {
	configuration, err := s.repository.GetConfiguration(ctx)
	if err != nil { return nil, fmt.Errorf("get Gatekeeper configuration: %w", err) }
	return configuration, nil
}

func (s *GatekeeperService) UpdateConfiguration(ctx context.Context, update domain.ConfigurationUpdate) (*domain.Configuration, error) {
	if s.appEnv != "development" { return nil, ErrConfigurationUpdateDevelopmentOnly }
	if update.IsEmpty() { return nil, domain.ErrEmptyConfigurationUpdate }
	if update.IPLimit != nil && *update.IPLimit <= 0 { return nil, domain.ErrInvalidIPLimit }
	if update.AccountLimit != nil && *update.AccountLimit <= 0 { return nil, domain.ErrInvalidAccountLimit }
	if update.WindowDuration != nil && *update.WindowDuration <= 0 { return nil, domain.ErrInvalidWindowDuration }
	if update.RejectionMessage != nil && strings.TrimSpace(*update.RejectionMessage) == "" {
		return nil, domain.ErrInvalidRejectionMessage
	}
	configuration, err := s.repository.UpdateConfiguration(ctx, update)
	if err != nil { return nil, fmt.Errorf("update Gatekeeper configuration: %w", err) }
	return configuration, nil
}
