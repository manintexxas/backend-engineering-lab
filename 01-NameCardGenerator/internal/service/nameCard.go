package service

import (
	"path/filepath"
	"strings"
	"time"
	"unicode/utf8"
)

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

func (n *NameCard) TAge() (int, error) {
	now := time.Now()

	if n.DateOfBirth.After(now) {
		return 0, ErrDateOfBirthInvalid
	}

	age := now.Year() - n.DateOfBirth.Year()

	if now.Month() < n.DateOfBirth.Month() || (now.Month() == n.DateOfBirth.Month() && now.Day() < n.DateOfBirth.Day()) {
		age--
	}

	return age, nil
}

func (n *NameCard) StateAt() State {
	now := time.Now()

	if n.DeletedAt != nil {
		return StateRecovery
	}

	if !now.Before(n.ExpiresAt) {
		return StateExpired
	}

	if n.RenewalCount > 0 {
		return StateRenewed
	}

	return StateNewCard
}
