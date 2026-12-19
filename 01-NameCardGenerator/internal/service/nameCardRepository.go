// NameCardRepository is the persistence contract required by the service layer, independent of the PostgreSQL implementation.
package service

import "context"

type NameCardRepository interface {
	Create(ctx context.Context, card *NameCard) (*NameCard, error)
	GetByProgramID(ctx context.Context, id ProgramID) (*NameCard, error)
	List(ctx context.Context) ([]NameCard, error)
	ListArchive(ctx context.Context) ([]NameCard, error)
	Update(ctx context.Context, card *NameCard) (*NameCard, error)
	Renew(ctx context.Context, id ProgramID) (*NameCard, error)
	Archive(ctx context.Context, id ProgramID) (*NameCard, error)
	Recover(ctx context.Context, id ProgramID) (*NameCard, error)
}
