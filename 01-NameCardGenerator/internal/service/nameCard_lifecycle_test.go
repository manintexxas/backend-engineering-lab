// Verifies time-based card lifecycle transitions, including expiry, recovery deadlines, and renewed-card state.
package service

import (
	"testing"
	"time"
)

func TestNameCardLifecycleWindows(t *testing.T) {
	createdAt := time.Date(2026, time.January, 1, 0, 0, 0, 0, time.UTC)
	card := &NameCard{ExpiresAt: createdAt.Add(7 * 24 * time.Hour)}

	tests := []struct {
		name string
		now  time.Time
		want State
	}{
		{name: "new card before expiration", now: createdAt.Add(6 * 24 * time.Hour), want: StateNewCard},
		{name: "expired card enters renewal window", now: card.ExpiresAt, want: StateExpired},
		{name: "expired card becomes terminal after seven days", now: card.ExpiresAt.Add(7 * 24 * time.Hour), want: StateDeleted},
	}

	for _, test := range tests {
		t.Run(test.name, func(t *testing.T) {
			if got := card.StateAtTime(test.now); got != test.want {
				t.Fatalf("StateAtTime() = %q, want %q", got, test.want)
			}
		})
	}
}

func TestNameCardRecoveryWindow(t *testing.T) {
	now := time.Date(2026, time.January, 20, 0, 0, 0, 0, time.UTC)
	deletedAt := now
	card := &NameCard{
		ExpiresAt: now.Add(24 * time.Hour),
		DeletedAt: &deletedAt,
	}

	if got := card.StateAtTime(now.Add(6 * 24 * time.Hour)); got != StateRecovery {
		t.Fatalf("state during recovery = %q, want %q", got, StateRecovery)
	}
	if got := card.StateAtTime(now.Add(7 * 24 * time.Hour)); got != StateDeleted {
		t.Fatalf("state after recovery deadline = %q, want %q", got, StateDeleted)
	}
	if !card.CanRecoverAt(now.Add(6 * 24 * time.Hour)) {
		t.Fatal("card should still be recoverable before the deadline")
	}
	if card.CanRecoverAt(now.Add(7 * 24 * time.Hour)) {
		t.Fatal("card must not be recoverable at or after the deadline")
	}
}

func TestRestoredCardIsRenewed(t *testing.T) {
	now := time.Date(2026, time.January, 20, 0, 0, 0, 0, time.UTC)
	card := &NameCard{
		ExpiresAt:    now.Add(7 * 24 * time.Hour),
		RenewalCount: 1,
	}

	if got := card.StateAtTime(now); got != StateRenewed {
		t.Fatalf("restored card state = %q, want %q", got, StateRenewed)
	}
}
