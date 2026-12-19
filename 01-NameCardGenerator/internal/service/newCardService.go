package service

import (
	"context"
	"strings"
)

// NameCardService contains the application rules for name-card operations.
type NameCardService struct {
	repo NameCardRepository
}

type nameCardSearchRepository interface {
	Search(ctx context.Context, query string) ([]NameCard, error)
}

// NewNameCardService constructs the service with its required repository dependency.
func NewNameCardService(repo NameCardRepository) (*NameCardService, error) {
	if repo == nil {
		return nil, ErrRepositoryNil
	}
	return &NameCardService{repo: repo}, nil
}

// Create validates the input, assigns an ID, and persists a new name card.
func (s *NameCardService) Create(ctx context.Context, input *NameCard) (*NameCard, error) {
	if input == nil {
		return nil, ErrNameCardNil
	}
	card, err := newNameCard(
		input.Name, input.DateOfBirth, input.Address, input.Gender,
		input.HeightCM, input.WeightKG, input.Race, input.Quote, input.PhotoPath,
	)
	if err != nil {
		return nil, err
	}
	card.ProgramID = newProgramID()
	return s.repo.Create(ctx, card)
}

// GetByProgramID retrieves one name card by its stable program ID.
func (s *NameCardService) GetByProgramID(ctx context.Context, id ProgramID) (*NameCard, error) {
	return s.repo.GetByProgramID(ctx, id)
}

// List retrieves the currently active name cards.
func (s *NameCardService) List(ctx context.Context) ([]NameCard, error) {
	return s.repo.List(ctx)
}

// Search filters active cards by name or program ID.
// It uses repository-level search when available and otherwise filters the list in memory.
func (s *NameCardService) Search(ctx context.Context, query string) ([]NameCard, error) {
	query = strings.TrimSpace(query)
	if query == "" {
		return s.List(ctx)
	}
	if searchable, ok := s.repo.(nameCardSearchRepository); ok {
		return searchable.Search(ctx, query)
	}

	cards, err := s.repo.List(ctx)
	if err != nil {
		return nil, err
	}
	needle := strings.ToLower(query)
	filtered := make([]NameCard, 0, len(cards))
	for _, card := range cards {
		if strings.Contains(strings.ToLower(string(card.Name)), needle) ||
			strings.Contains(strings.ToLower(string(card.ProgramID)), needle) {
			filtered = append(filtered, card)
		}
	}
	return filtered, nil
}

// ListArchive retrieves name cards that belong in the archive view.
func (s *NameCardService) ListArchive(ctx context.Context) ([]NameCard, error) {
	return s.repo.ListArchive(ctx)
}

// Update validates the replacement values before persisting the card change.
func (s *NameCardService) Update(ctx context.Context, input *NameCard) (*NameCard, error) {
	if input == nil {
		return nil, ErrNameCardNil
	}
	card, err := newNameCard(
		input.Name, input.DateOfBirth, input.Address, input.Gender,
		input.HeightCM, input.WeightKG, input.Race, input.Quote, input.PhotoPath,
	)
	if err != nil {
		return nil, err
	}
	card.ProgramID = input.ProgramID
	return s.repo.Update(ctx, card)
}

// Renew delegates renewal eligibility and persistence to the repository.
func (s *NameCardService) Renew(ctx context.Context, id ProgramID) (*NameCard, error) {
	return s.repo.Renew(ctx, id)
}

// Archive delegates the archive transition to the repository.
func (s *NameCardService) Archive(ctx context.Context, id ProgramID) (*NameCard, error) {
	return s.repo.Archive(ctx, id)
}

// Recover delegates recovery eligibility and persistence to the repository.
func (s *NameCardService) Recover(ctx context.Context, id ProgramID) (*NameCard, error) {
	return s.repo.Recover(ctx, id)
}
