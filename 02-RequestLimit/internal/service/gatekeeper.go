package gatekeeper

import (
	"context"
	"fmt"
	"strings"

	"02-RequestLimit/internal/repository/postgres"
)

type Service struct {
	repository *Repository
	appEnv     string
}

func NewService(repository *Repository, appEnv string) (*Service, error) {
	if repository == nil {
		return nil, ErrRepoIsNil
	}

	return &Service{
		repository: repository,
		appEnv:     strings.TrimSpace(appEnv),
	}, nil
}

func (s *Service) GetConfiguration(ctx context.Context) (*Configuration, error) {
	return s.repository.GetConfiguration(ctx)
}

func (s *Service) UpdateConfiguration(ctx context.Context, update ConfigurationUpdate) (*Configuration, error) {
	if s.appEnv != "development" {
		return nil, ErrDevelopmentOnly
	}

	if update.IsEmpty() {
		return nil, ErrEmptConfigurationUpdate
	}

	if update.IPLimit != nil && *update.IPLimit <= 0 {
		return nil, ErrInvalidIPLimit
	}

	if update.AccountLimit != nil && *update.AccountLimit <= 0 {
		return nil, ErrInvalidAccountLimit
	}

	if update.WindowDuration != nil &&
		*update.WindowDuration <= 0 {
		return nil, ErrInvalidWindowDuration
	}

	if update.RejectionMessage != nil && strings.TrimSpace(*update.RejectionMessage) == "" {
		return nil, ErrInvalidRejectionMessage
	}

	configuration, err := s.repository.UpdateConfiguration(ctx, update)

	if err != nil {
		return nil, fmt.Errorf("update gatekeeper configuration: %w",
			err,
		)
	}

	return configuration, nil

}
