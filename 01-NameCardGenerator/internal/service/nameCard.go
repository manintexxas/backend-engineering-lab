package service

import (
	"path/filepath"
	"strings"
	"time"
	"unicode/utf8"
)

const lifecycleWindow = 7 * 24 * time.Hour

// NameCard is the domain model for a member's name card and its lifecycle metadata.
type NameCard struct {
	UUID      string
	ProgramID ProgramID

	Name        Name
	DateOfBirth *time.Time
	Address     *Address
	Gender      Gender

	HeightCM *int16
	WeightKG *float64

	Race      Race
	Quote     Quote
	PhotoPath string

	CreatedAt     time.Time
	ExpiresAt     time.Time
	RenewalCount  int32
	LastRenewedAt *time.Time
	DeletedAt     *time.Time
}

// newNameCard applies domain-level validation and fills the default photo path when needed.
func newNameCard(
	name Name,
	birth *time.Time,
	address *Address,
	gender Gender,
	height *int16,
	weight *float64,
	race Race,
	quote Quote,
	photo string,
) (*NameCard, error) {
	name = Name(strings.TrimSpace(string(name)))

	if utf8.RuneCountInString(string(name)) < 2 ||
		utf8.RuneCountInString(string(name)) > 50 {
		return nil, ErrNameLength
	}

	if photo == "" {
		photo = filepath.ToSlash(
			filepath.Join("storage", "photos", "noFilter.webp"),
		)
	}

	if birth == nil || birth.IsZero() {
		return nil, ErrDateOfBirthRequired
	}
	if birth.After(time.Now()) {
		return nil, ErrDateOfBirthInvalid
	}

	return &NameCard{
		Name:        name,
		DateOfBirth: birth,
		Address:     address,
		Gender:      gender,
		HeightCM:    height,
		WeightKG:    weight,
		Race:        race,
		Quote:       quote,
		PhotoPath:   photo,
	}, nil
}

// TAge calculates the card owner's age from the stored date of birth.
func (n *NameCard) TAge() (int, error) {
	if n.DateOfBirth == nil || n.DateOfBirth.After(time.Now()) {
		return 0, ErrDateOfBirthInvalid
	}

	now := time.Now()
	age := now.Year() - n.DateOfBirth.Year()

	if now.Month() < n.DateOfBirth.Month() ||
		(now.Month() == n.DateOfBirth.Month() && now.Day() < n.DateOfBirth.Day()) {
		age--
	}

	return age, nil
}

// StateAt returns the lifecycle state using the current time.
func (n *NameCard) StateAt() State {
	return n.StateAtTime(time.Now())
}

// StateAtTime makes lifecycle boundaries deterministic and independently testable.
func (n *NameCard) StateAtTime(now time.Time) State {
	expiryDeadline := n.ExpiresAt.Add(lifecycleWindow)

	if n.DeletedAt != nil {
		if !now.Before(n.DeletedAt.Add(lifecycleWindow)) ||
			!now.Before(expiryDeadline) {
			return StateDeleted
		}
		return StateRecovery
	}

	if !now.Before(n.ExpiresAt) {
		if !now.Before(expiryDeadline) {
			return StateDeleted
		}
		return StateExpired
	}

	if n.RenewalCount > 0 {
		return StateRenewed
	}

	return StateNewCard
}

// CanRecoverAt reports whether the card is still inside its recovery window.
func (n *NameCard) CanRecoverAt(now time.Time) bool {
	return n.DeletedAt != nil &&
		now.Before(n.DeletedAt.Add(lifecycleWindow)) &&
		now.Before(n.ExpiresAt.Add(lifecycleWindow))
}

// CanRenewAt reports whether the card is eligible for renewal at the supplied time.
func (n *NameCard) CanRenewAt(now time.Time) bool {
	return n.DeletedAt == nil &&
		!now.Before(n.ExpiresAt) &&
		now.Before(n.ExpiresAt.Add(lifecycleWindow))
}
