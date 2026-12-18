package service

import (
	"context"
	"strings"
)

type NameCardService struct {
	repo NameCardRepository
}

type nameCardSearchRepository interface {
	Search(ctx context.Context, query string) ([]NameCard, error)
}

func NewNameCardService(repo NameCardRepository) (*NameCardService, error) {
	if repo == nil {
		return nil, ErrRepositoryNil
	}
	return &NameCardService{repo: repo}, nil
}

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

func (s *NameCardService) GetByProgramID(ctx context.Context, id ProgramID) (*NameCard, error) {
	return s.repo.GetByProgramID(ctx, id)
}

func (s *NameCardService) List(ctx context.Context) ([]NameCard, error) {
	return s.repo.List(ctx)
}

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

func (s *NameCardService) ListArchive(ctx context.Context) ([]NameCard, error) {
	return s.repo.ListArchive(ctx)
}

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

func (s *NameCardService) Renew(ctx context.Context, id ProgramID) (*NameCard, error) {
	return s.repo.Renew(ctx, id)
}

func (s *NameCardService) Archive(ctx context.Context, id ProgramID) (*NameCard, error) {
	return s.repo.Archive(ctx, id)
}

func (s *NameCardService) Recover(ctx context.Context, id ProgramID) (*NameCard, error) {
	return s.repo.Recover(ctx, id)
}
