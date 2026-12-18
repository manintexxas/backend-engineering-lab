package service

import "context"

type NameCardService struct {
	repo NameCardRepository
}

func NewNameCardService(
	repo NameCardRepository,
) (*NameCardService, error) {
	if repo == nil {
		return nil, ErrRepositoryNil
	}

	return &NameCardService{
		repo: repo,
	}, nil
}

// Create validates input, generates a Program ID,
// and persists a new NameCard.
func (s *NameCardService) Create(
	ctx context.Context,
	input *NameCard,
) (*NameCard, error) {
	if input == nil {
		return nil, ErrNameCardNil
	}

	card, err := newNameCard(
		input.Name,
		input.DateOfBirth,
		input.Address,
		input.Gender,
		input.HeightCM,
		input.WeightKG,
		input.Race,
		input.Quote,
		input.PhotoPath,
	)
	if err != nil {
		return nil, err
	}

	programID := newProgramID()

	card.ProgramID = programID

	return s.repo.Create(ctx, card)
}

// GetByProgramID retrieves one NameCard.
func (s *NameCardService) GetByProgramID(
	ctx context.Context,
	id ProgramID,
) (*NameCard, error) {
	return s.repo.GetByProgramID(ctx, id)
}

// List retrieves all active NameCards.
func (s *NameCardService) List(
	ctx context.Context,
) ([]NameCard, error) {
	return s.repo.List(ctx)
}

// Update validates and updates editable NameCard fields.
func (s *NameCardService) Update(
	ctx context.Context,
	input *NameCard,
) (*NameCard, error) {
	if input == nil {
		return nil, ErrNameCardNil
	}

	card, err := newNameCard(
		input.Name,
		input.DateOfBirth,
		input.Address,
		input.Gender,
		input.HeightCM,
		input.WeightKG,
		input.Race,
		input.Quote,
		input.PhotoPath,
	)
	if err != nil {
		return nil, err
	}

	card.ProgramID = input.ProgramID

	return s.repo.Update(ctx, card)
}

// Renew extends an expired NameCard.
func (s *NameCardService) Renew(
	ctx context.Context,
	id ProgramID,
) (*NameCard, error) {
	return s.repo.Renew(ctx, id)
}

// Recover restores a soft-deleted NameCard.
func (s *NameCardService) Recover(
	ctx context.Context,
	id ProgramID,
) (*NameCard, error) {
	return s.repo.Recover(ctx, id)
}
