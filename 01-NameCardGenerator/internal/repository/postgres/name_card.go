package postgres

import (
	"context"
	"database/sql"
	"errors"
	"fmt"

	"01-NameCardGenerator/internal/service"
)

// nameCardColumns keeps SELECT and RETURNING statements aligned with scanNameCard.
const nameCardColumns = `
const nameCardColumns = `
	uuid,
	program_id,
	name,
	date_of_birth,
	address,
	gender,
	height_cm,
	weight_kg,
	race,
	quote,
	photo_path,
	created_at,
	expires_at,
	renewal_count,
	last_renewed_at,
	deleted_at
`

type rowScanner interface {
	Scan(dest ...any) error
}

// scanNameCard maps one SQL row into the service's NameCard model.
func scanNameCard(row rowScanner) (*service.NameCard, error) {
	var card service.NameCard
	var photoPath sql.NullString
	err := row.Scan(
		&card.UUID, &card.ProgramID, &card.Name, &card.DateOfBirth, &card.Address,
		&card.Gender, &card.HeightCM, &card.WeightKG, &card.Race, &card.Quote,
		&photoPath, &card.CreatedAt, &card.ExpiresAt, &card.RenewalCount,
		&card.LastRenewedAt, &card.DeletedAt,
	)
	if err != nil {
		return nil, err
	}
	card.PhotoPath = photoPath.String
	return &card, nil
}

// wrapRepositoryError preserves the operation context and identifies missing rows.
func wrapRepositoryError(operationErr error, err error) error {
	if errors.Is(err, sql.ErrNoRows) {
		return fmt.Errorf("%w: %w", ErrNameCardNotFound, err)
	}
	return fmt.Errorf("%w: %w", operationErr, err)
}

// Create inserts a name card and returns the database-generated fields.
func (r *Repository) Create(ctx context.Context, card *service.NameCard) (*service.NameCard, error) {
	if card == nil {
		return nil, ErrNameCardNil
	}
	query := `INSERT INTO name_cards (
		program_id, name, date_of_birth, address, gender, height_cm, weight_kg, race, quote, photo_path
	) VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10) RETURNING ` + nameCardColumns
	row := r.db.QueryRowContext(
		ctx, query, card.ProgramID, card.Name, card.DateOfBirth, card.Address,
		card.Gender, card.HeightCM, card.WeightKG, card.Race, card.Quote, card.PhotoPath,
	)
	created, err := scanNameCard(row)
	if err != nil {
		return nil, wrapRepositoryError(ErrCreateNameCard, err)
	}
	return created, nil
}

// GetByProgramID loads a single card using its program ID.
func (r *Repository) GetByProgramID(ctx context.Context, id service.ProgramID) (*service.NameCard, error) {
	query := `SELECT ` + nameCardColumns + ` FROM name_cards WHERE program_id = $1`
	card, err := scanNameCard(r.db.QueryRowContext(ctx, query, id))
	if err != nil {
		return nil, wrapRepositoryError(ErrGetNameCard, err)
	}
	return card, nil
}

// List returns active cards that remain inside the configured lifecycle window.
func (r *Repository) List(ctx context.Context) ([]service.NameCard, error) {
	query := `SELECT ` + nameCardColumns + ` FROM name_cards
		WHERE deleted_at IS NULL AND CURRENT_TIMESTAMP < expires_at + INTERVAL '7 days'
		ORDER BY created_at DESC`
	return r.queryCards(ctx, query, ErrListNameCards)
}

// Search performs a parameterized case-insensitive match on name and program ID.
func (r *Repository) Search(ctx context.Context, term string) ([]service.NameCard, error) {
	query := `SELECT ` + nameCardColumns + ` FROM name_cards
		WHERE deleted_at IS NULL AND CURRENT_TIMESTAMP < expires_at + INTERVAL '7 days'
		AND (name ILIKE '%' || $1 || '%' OR program_id ILIKE '%' || $1 || '%')
		ORDER BY created_at DESC`
	return r.queryCardsWithArgs(ctx, query, ErrListNameCards, term)
}

// ListArchive returns cards that have been archived or passed the active lifecycle window.
func (r *Repository) ListArchive(ctx context.Context) ([]service.NameCard, error) {
	query := `SELECT ` + nameCardColumns + ` FROM name_cards
		WHERE deleted_at IS NOT NULL OR CURRENT_TIMESTAMP >= expires_at + INTERVAL '7 days'
		ORDER BY COALESCE(deleted_at, expires_at) DESC, created_at DESC`
	return r.queryCards(ctx, query, ErrListNameCards)
}

func (r *Repository) queryCards(ctx context.Context, query string, operationErr error) ([]service.NameCard, error) {
	return r.queryCardsWithArgs(ctx, query, operationErr)
}

func (r *Repository) queryCardsWithArgs(ctx context.Context, query string, operationErr error, args ...any) ([]service.NameCard, error) {
	rows, err := r.db.QueryContext(ctx, query, args...)
	if err != nil {
		return nil, wrapRepositoryError(operationErr, err)
	}
	defer rows.Close()

	cards := make([]service.NameCard, 0)
	for rows.Next() {
		card, err := scanNameCard(rows)
		if err != nil {
			return nil, wrapRepositoryError(ErrScanNameCard, err)
		}
		cards = append(cards, *card)
	}
	if err := rows.Err(); err != nil {
		return nil, wrapRepositoryError(operationErr, err)
	}
	return cards, nil
}

// Update persists editable card fields only while the card remains active.
func (r *Repository) Update(ctx context.Context, card *service.NameCard) (*service.NameCard, error) {
	if card == nil {
		return nil, ErrNameCardNil
	}
	query := `UPDATE name_cards SET
		name = $1, date_of_birth = $2, address = $3, gender = $4,
		height_cm = $5, weight_kg = $6, race = $7, quote = $8, photo_path = $9
		WHERE program_id = $10 AND deleted_at IS NULL
		AND CURRENT_TIMESTAMP < expires_at + INTERVAL '7 days'
		RETURNING ` + nameCardColumns
	row := r.db.QueryRowContext(
		ctx, query, card.Name, card.DateOfBirth, card.Address, card.Gender,
		card.HeightCM, card.WeightKG, card.Race, card.Quote, card.PhotoPath, card.ProgramID,
	)
	updated, err := scanNameCard(row)
	if err != nil {
		return nil, wrapRepositoryError(ErrUpdateNameCard, err)
	}
	return updated, nil
}

// Renew extends an eligible card and records its renewal metadata atomically in one statement.
func (r *Repository) Renew(ctx context.Context, id service.ProgramID) (*service.NameCard, error) {
	query := `UPDATE name_cards SET expires_at = CURRENT_TIMESTAMP + INTERVAL '7 days',
		renewal_count = renewal_count + 1, last_renewed_at = CURRENT_TIMESTAMP
		WHERE program_id = $1 AND deleted_at IS NULL AND expires_at <= CURRENT_TIMESTAMP
		AND CURRENT_TIMESTAMP < expires_at + INTERVAL '7 days'
		RETURNING ` + nameCardColumns
	renewed, err := scanNameCard(r.db.QueryRowContext(ctx, query, id))
	if err != nil {
		return nil, wrapRepositoryError(ErrRenewNameCard, err)
	}
	return renewed, nil
}

// Archive marks the card as deleted without physically removing its row.
func (r *Repository) Archive(ctx context.Context, id service.ProgramID) (*service.NameCard, error) {
	query := `UPDATE name_cards SET deleted_at = CURRENT_TIMESTAMP
		WHERE program_id = $1 AND deleted_at IS NULL
		AND CURRENT_TIMESTAMP < expires_at + INTERVAL '7 days'
		RETURNING ` + nameCardColumns
	archived, err := scanNameCard(r.db.QueryRowContext(ctx, query, id))
	if err != nil {
		return nil, wrapRepositoryError(ErrArchiveNameCard, err)
	}
	return archived, nil
}

// Recover restores an archived card while it remains within the recovery window.
func (r *Repository) Recover(ctx context.Context, id service.ProgramID) (*service.NameCard, error) {
	query := `UPDATE name_cards SET
		deleted_at = NULL,
		expires_at = CURRENT_TIMESTAMP + INTERVAL '7 days',
		renewal_count = renewal_count + 1,
		last_renewed_at = CURRENT_TIMESTAMP
		WHERE program_id = $1 AND deleted_at IS NOT NULL
		AND CURRENT_TIMESTAMP < deleted_at + INTERVAL '7 days'
		AND CURRENT_TIMESTAMP < expires_at + INTERVAL '7 days'
		RETURNING ` + nameCardColumns
	recovered, err := scanNameCard(r.db.QueryRowContext(ctx, query, id))
	if err != nil {
		return nil, wrapRepositoryError(ErrRecoverNameCard, err)
	}
	return recovered, nil
}
