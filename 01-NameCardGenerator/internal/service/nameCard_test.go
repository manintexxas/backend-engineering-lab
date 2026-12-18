package service

import (
	"errors"
	"path/filepath"
	"strings"
	"testing"
	"time"
)

// Test successful NameCard construction.
func TestNewNameCard(t *testing.T) {
	birth := time.Date(2000, 12, 18, 0, 0, 0, 0, time.UTC)
	address := Address("UTOPIA CITY, CENTRAL")
	gender := Gender("MALE")
	height := int16(175)
	weight := 68.5
	race := Race("HUMAN")
	quote := Quote("UTOPIA is a wonderful place.")

	card, err := newNameCard(
		Name("  Endruw Sang  "),
		&birth,
		&address,
		gender,
		&height,
		&weight,
		race,
		quote,
		"",
	)

	if err != nil {
		t.Fatalf("expected no error, got %v", err)
	}

	if card == nil {
		t.Fatal("expected NameCard, got nil")
	}

	if card.Name != Name("Endruw Sang") {
		t.Errorf("expected trimmed name, got %q", card.Name)
	}

	if card.DateOfBirth == nil || !card.DateOfBirth.Equal(birth) {
		t.Errorf("unexpected DateOfBirth: %v", card.DateOfBirth)
	}

	if card.Address == nil || *card.Address != address {
		t.Errorf("unexpected Address: %v", card.Address)
	}

	if card.Gender != gender {
		t.Errorf("expected gender %q, got %q", gender, card.Gender)
	}

	if card.HeightCM == nil || *card.HeightCM != height {
		t.Errorf("unexpected HeightCM: %v", card.HeightCM)
	}

	if card.WeightKG == nil || *card.WeightKG != weight {
		t.Errorf("unexpected WeightKG: %v", card.WeightKG)
	}

	if card.Race != race {
		t.Errorf("expected race %q, got %q", race, card.Race)
	}

	if card.Quote != quote {
		t.Errorf("expected quote %q, got %q", quote, card.Quote)
	}

	expectedPhoto := filepath.ToSlash(
		filepath.Join("storage", "photos", "noFilter.webp"),
	)

	if card.PhotoPath != expectedPhoto {
		t.Errorf("expected photo %q, got %q", expectedPhoto, card.PhotoPath)
	}

	// Lifecycle fields must remain empty before database insertion.
	if !card.CreatedAt.IsZero() {
		t.Error("expected CreatedAt to be zero")
	}

	if !card.ExpiresAt.IsZero() {
		t.Error("expected ExpiresAt to be zero")
	}

	if card.RenewalCount != 0 {
		t.Errorf("expected RenewalCount 0, got %d", card.RenewalCount)
	}

	if card.LastRenewedAt != nil {
		t.Error("expected LastRenewedAt to be nil")
	}

	if card.DeletedAt != nil {
		t.Error("expected DeletedAt to be nil")
	}
}

// Test invalid NameCard input.
func TestNewNameCardValidation(t *testing.T) {
	validBirth := time.Date(2000, 12, 18, 0, 0, 0, 0, time.UTC)
	zeroBirth := time.Time{}

	tests := []struct {
		name    string
		birth   *time.Time
		wantErr error
	}{
		{
			name:    "name too short",
			birth:   &validBirth,
			wantErr: ErrNameLength,
		},
		{
			name:    "name too long",
			birth:   &validBirth,
			wantErr: ErrNameLength,
		},
		{
			name:    "birth date is nil",
			birth:   nil,
			wantErr: ErrDateOfBirthRequired,
		},
		{
			name:    "birth date is zero",
			birth:   &zeroBirth,
			wantErr: ErrDateOfBirthRequired,
		},
	}

	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			name := Name("Endruw")

			switch tt.name {
			case "name too short":
				name = Name("A")
			case "name too long":
				name = Name(strings.Repeat("A", 51))
			}

			_, err := newNameCard(
				name,
				tt.birth,
				nil,
				Gender("MALE"),
				nil,
				nil,
				Race("HUMAN"),
				Quote("Test quote"),
				"",
			)

			if !errors.Is(err, tt.wantErr) {
				t.Errorf("expected error %v, got %v", tt.wantErr, err)
			}
		})
	}
}

// Test StateAt lifecycle calculation.
func TestNameCardStateAt(t *testing.T) {
	now := time.Now()
	
	deletedAt := now.Add(-time.Hour)

	tests := []struct {
		name         string
		expiresAt    time.Time
		renewalCount int32
		deletedAt    *time.Time
		want         State
	}{
		{
			name:      "new card",
			expiresAt: now.Add(24 * time.Hour),
			want:      StateNewCard,
		},
		{
			name:         "renewed card",
			expiresAt:    now.Add(24 * time.Hour),
			renewalCount: 1,
			want:         StateRenewed,
		},
		{
			name:      "expired card",
			expiresAt: now.Add(-time.Hour),
			want:      StateExpired,
		},
		{
			name:      "expired exactly at expiration time",
			expiresAt: now,
			want:      StateExpired,
		},
		{
			name:         "recovery card",
			expiresAt:    now.Add(24 * time.Hour),
			renewalCount: 1,
			deletedAt:    &deletedAt,
			want:         StateRecovery,
		},
		{
			name:      "recovery takes priority over expiration",
			expiresAt: now.Add(-time.Hour),
			deletedAt: &deletedAt,
			want:      StateRecovery,
		},
	}

	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			card := NameCard{
				ExpiresAt:    tt.expiresAt,
				RenewalCount: tt.renewalCount,
				DeletedAt:    tt.deletedAt,
			}

			got := card.StateAt()

			if got != tt.want {
				t.Errorf("expected state %q, got %q", tt.want, got)
			}
		})
	}
}
