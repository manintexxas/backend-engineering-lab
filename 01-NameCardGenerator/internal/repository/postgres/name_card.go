
package postgres

import (
	"context"
	"database/sql"
	"errors"
	"fmt"

	"01-NameCardGenerator/internal/service"
)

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

func scanNameCard(row rowScanner) (*service.NameCard, error) {
	var card service.NameCard
	var photoPath sql.NullString

	err := row.Scan(
		&card.UUID,
		&card.ProgramID,
		&card.Name,
		&card.DateOfBirth,
		&card.Address,
		&card.Gender,
		&card.HeightCM,
		&card.WeightKG,
		&card.Race,
		&card.Quote,
		&photoPath,
		&card.CreatedAt,
		&card.ExpiresAt,
		&card.RenewalCount,
		&card.LastRenewedAt,
		&card.DeletedAt,
	)
	if err != nil {
		return nil, err
	}

	card.PhotoPath = photoPath.String

	return &card, nil
}

func wrapRepositoryError(operationErr error, err error) error {
	if errors.Is(err, sql.ErrNoRows) {
		return fmt.Errorf("%w: %w", ErrNameCardNotFound, err)
	}

	return fmt.Errorf("%w: %w", operationErr, err)
}

// Create inserts a new NameCard.
func (r *Repository) Create(
	ctx context.Context,
	card *service.NameCard,
) (*service.NameCard, error) {
	if card == nil {
		return nil, ErrNameCardNil
	}

	query := `
		INSERT INTO name_cards (
			program_id,
			name,
			date_of_birth,
			address,
			gender,
			height_cm,
			weight_kg,
			race,
			quote,
			photo_path
		)
		VALUES (
			$1, $2, $3, $4, $5,
			$6, $7, $8, $9, $10
		)
		RETURNING ` + nameCardColumns

	row := r.db.QueryRowContext(
		ctx,
		query,
		card.ProgramID,
		card.Name,
		card.DateOfBirth,
		card.Address,
		card.Gender,
		card.HeightCM,
		card.WeightKG,
		card.Race,
		card.Quote,
		card.PhotoPath,
	)

	created, err := scanNameCard(row)
	if err != nil {
		return nil, wrapRepositoryError(ErrCreateNameCard, err)
	}

	return created, nil
}

// GetByProgramID retrieves one active NameCard.
func (r *Repository) GetByProgramID(
	ctx context.Context,
	id service.ProgramID,
) (*service.NameCard, error) {
	query := `
		SELECT ` + nameCardColumns + `
		FROM name_cards
		WHERE program_id = $1
		AND deleted_at IS NULL
	`

	row := r.db.QueryRowContext(ctx, query, id)

	card, err := scanNameCard(row)
	if err != nil {
		return nil, wrapRepositoryError(ErrGetNameCard, err)
	}

	return card, nil
}

// List retrieves all NameCards that are not soft-deleted.
func (r *Repository) List(
	ctx context.Context,
) ([]service.NameCard, error) {
	query := `
		SELECT ` + nameCardColumns + `
		FROM name_cards
		WHERE deleted_at IS NULL
		ORDER BY created_at DESC
	`

	rows, err := r.db.QueryContext(ctx, query)
	if err != nil {
		return nil, wrapRepositoryError(ErrListNameCards, err)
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
		return nil, wrapRepositoryError(ErrListNameCards, err)
	}

	return cards, nil
}

// Update modifies editable NameCard fields.
func (r *Repository) Update(
	ctx context.Context,
	card *service.NameCard,
) (*service.NameCard, error) {
	if card == nil {
		return nil, ErrNameCardNil
	}

	query := `
		UPDATE name_cards
		SET
			name = $1,
			address = $2,
			gender = $3,
			height_cm = $4,
			weight_kg = $5,
			race = $6,
			quote = $7,
			photo_path = $8
		WHERE program_id = $9
		AND deleted_at IS NULL
		RETURNING ` + nameCardColumns

	row := r.db.QueryRowContext(
		ctx,
		query,
		card.Name,
		card.Address,
		card.Gender,
		card.HeightCM,
		card.WeightKG,
		card.Race,
		card.Quote,
		card.PhotoPath,
		card.ProgramID,
	)

	updated, err := scanNameCard(row)
	if err != nil {
		return nil, wrapRepositoryError(ErrUpdateNameCard, err)
	}

	return updated, nil
}

// Renew extends an expired NameCard during its 7-day grace period.
func (r *Repository) Renew(
	ctx context.Context,
	id service.ProgramID,
) (*service.NameCard, error) {
	query := `
		UPDATE name_cards
		SET
			expires_at = CURRENT_TIMESTAMP + INTERVAL '7 days',
			renewal_count = renewal_count + 1,
			last_renewed_at = CURRENT_TIMESTAMP
		WHERE program_id = $1
		AND deleted_at IS NULL
		AND expires_at <= CURRENT_TIMESTAMP
		AND CURRENT_TIMESTAMP < expires_at + INTERVAL '7 days'
		RETURNING ` + nameCardColumns

	row := r.db.QueryRowContext(ctx, query, id)

	renewed, err := scanNameCard(row)
	if err != nil {
		return nil, wrapRepositoryError(ErrRenewNameCard, err)
	}

	return renewed, nil
}

// Recover restores a soft-deleted NameCard during its 7-day recovery period.
func (r *Repository) Recover(
	ctx context.Context,
	id service.ProgramID,
) (*service.NameCard, error) {
	query := `
		UPDATE name_cards
		SET deleted_at = NULL
		WHERE program_id = $1
		AND deleted_at IS NOT NULL
		AND CURRENT_TIMESTAMP < deleted_at + INTERVAL '7 days'
		RETURNING ` + nameCardColumns

	row := r.db.QueryRowContext(ctx, query, id)

	recovered, err := scanNameCard(row)
	if err != nil {
		return nil, wrapRepositoryError(ErrRecoverNameCard, err)
	}

	return recovered, nil
}
