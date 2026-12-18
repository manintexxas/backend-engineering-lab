package service

import "context"

type NameCardRepository interface {
	// Create saves a new name card.
	Create(
		ctx context.Context,
		card *NameCard,
	) (*NameCard, error)

	// GetByProgramID retrieves a name card by its public ID.
	GetByProgramID(
		ctx context.Context,
		id ProgramID,
	) (*NameCard, error)

	// List retrieves all name cards.
	List(
		ctx context.Context,
	) ([]NameCard, error)

	// Update changes editable name card information.
	Update(
		ctx context.Context,
		card *NameCard,
	) (*NameCard, error)

	// Renew extends an eligible name card.
	Renew(
		ctx context.Context,
		id ProgramID,
	) (*NameCard, error)

	// Recover restores a soft-deleted name card.
	Recover(
		ctx context.Context,
		id ProgramID,
	) (*NameCard, error)
}
