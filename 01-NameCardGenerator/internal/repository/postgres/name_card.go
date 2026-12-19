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
	deleted_at,
	lifecycle_state
`

type rowScanner interface {
	Scan(dest ...any) error
}

func scanNameCard(row rowScanner) (*service.NameCard, error) {
	var card service.NameCard
	var photoPath sql.NullString
	err := row.Scan(
		&card.UUID, &card.ProgramID, &card.Name, &card.DateOfBirth, &card.Address,
		&card.Gender, &card.HeightCM, &card.WeightKG, &card.Race, &card.Quote,
		&photoPath, &card.CreatedAt, &card.ExpiresAt, &card.RenewalCount,
		&card.LastRenewedAt, &card.DeletedAt, &card.LifecycleState,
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

func (r *Repository) GetByProgramID(ctx context.Context, id service.ProgramID) (*service.NameCard, error) {
	query := `SELECT ` + nameCardColumns + ` FROM name_cards WHERE program_id = $1`
	card, err := scanNameCard(r.db.QueryRowContext(ctx, query, id))
	if err != nil {
		return nil, wrapRepositoryError(ErrGetNameCard, err)
	}
	return card, nil
}

func (r *Repository) List(ctx context.Context) ([]service.NameCard, error) {
	query := `SELECT ` + nameCardColumns + ` FROM name_cards
		WHERE deleted_at IS NULL AND CURRENT_TIMESTAMP < expires_at + INTERVAL '7 days'
		ORDER BY created_at DESC`
	return r.queryCards(ctx, query, ErrListNameCards)
}

func (r *Repository) Search(ctx context.Context, term string) ([]service.NameCard, error) {
	query := `SELECT ` + nameCardColumns + ` FROM name_cards
		WHERE deleted_at IS NULL AND CURRENT_TIMESTAMP < expires_at + INTERVAL '7 days'
		AND (name ILIKE '%' || $1 || '%' OR program_id ILIKE '%' || $1 || '%')
		ORDER BY created_at DESC`
	return r.queryCardsWithArgs(ctx, query, ErrListNameCards, term)
}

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

func (r *Repository) Renew(ctx context.Context, id service.ProgramID) (*service.NameCard, error) {
	query := `UPDATE name_cards SET expires_at = CURRENT_TIMESTAMP + INTERVAL '7 days',
		renewal_count = renewal_count + 1, last_renewed_at = CURRENT_TIMESTAMP,
		lifecycle_state = 'RENEWED'
		WHERE program_id = $1 AND deleted_at IS NULL AND expires_at <= CURRENT_TIMESTAMP
		AND CURRENT_TIMESTAMP < expires_at + INTERVAL '7 days'
		RETURNING ` + nameCardColumns
	renewed, err := scanNameCard(r.db.QueryRowContext(ctx, query, id))
	if err != nil {
		return nil, wrapRepositoryError(ErrRenewNameCard, err)
	}
	return renewed, nil
}

func (r *Repository) Archive(ctx context.Context, id service.ProgramID) (*service.NameCard, error) {
	query := `UPDATE name_cards SET deleted_at = CURRENT_TIMESTAMP,
		lifecycle_state = 'RECOVERY'
		WHERE program_id = $1 AND deleted_at IS NULL
		AND CURRENT_TIMESTAMP < expires_at + INTERVAL '7 days'
		RETURNING ` + nameCardColumns
	archived, err := scanNameCard(r.db.QueryRowContext(ctx, query, id))
	if err != nil {
		return nil, wrapRepositoryError(ErrArchiveNameCard, err)
	}
	return archived, nil
}

func (r *Repository) Recover(ctx context.Context, id service.ProgramID) (*service.NameCard, error) {
	query := `UPDATE name_cards SET
		deleted_at = NULL,
		expires_at = CURRENT_TIMESTAMP + INTERVAL '7 days',
		renewal_count = renewal_count + 1,
		last_renewed_at = CURRENT_TIMESTAMP,
		lifecycle_state = 'RENEWED'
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


// RefreshLifecycleStates synchronizes persisted card states with lifecycle timestamps.
func (r *Repository) RefreshLifecycleStates(ctx context.Context) (int64, error) {
	const query = `
		WITH calculated AS (
			SELECT
				card.uuid,
				CASE
					WHEN card.deleted_at IS NOT NULL THEN
						CASE
							WHEN CURRENT_TIMESTAMP >= card.deleted_at + INTERVAL '7 days'
								OR CURRENT_TIMESTAMP >= card.expires_at + INTERVAL '7 days'
							THEN 'DELETED'
							ELSE 'RECOVERY'
						END
					WHEN CURRENT_TIMESTAMP >= card.expires_at + INTERVAL '7 days'
					THEN 'DELETED'
					WHEN CURRENT_TIMESTAMP >= card.expires_at
					THEN 'EXPIRED'
					WHEN card.renewal_count > 0
					THEN 'RENEWED'
					ELSE 'NEW CARD'
				END AS next_state
			FROM name_cards AS card
		)
		UPDATE name_cards AS card
		SET lifecycle_state = calculated.next_state
		FROM calculated
		WHERE card.uuid = calculated.uuid
			AND card.lifecycle_state IS DISTINCT FROM calculated.next_state
	`

	result, err := r.db.ExecContext(ctx, query)
	if err != nil {
		return 0, fmt.Errorf("refresh name-card lifecycle states: %w", err)
	}
	updated, err := result.RowsAffected()
	if err != nil {
		return 0, fmt.Errorf("read refreshed name-card count: %w", err)
	}
	return updated, nil
}
