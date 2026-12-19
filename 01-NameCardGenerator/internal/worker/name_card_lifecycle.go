package worker

import (
	"context"
	"errors"
	"log"
	"time"
)

const (
	lifecycleRefreshInterval = 24 * time.Hour
	lifecycleRefreshTimeout  = 30 * time.Second
)

type LifecycleRepository interface {
	RefreshLifecycleStates(ctx context.Context) (int64, error)
}

type NameCardLifecycleWorker struct {
	repository LifecycleRepository
	interval   time.Duration
}

func NewNameCardLifecycleWorker(repository LifecycleRepository) *NameCardLifecycleWorker {
	return &NameCardLifecycleWorker{
		repository: repository,
		interval:   lifecycleRefreshInterval,
	}
}

func (w *NameCardLifecycleWorker) Run(ctx context.Context) {
	if w == nil || w.repository == nil {
		return
	}

	interval := w.interval
	if interval <= 0 {
		interval = lifecycleRefreshInterval
	}

	// Reconcile on startup so downtime does not leave card states stale.
	w.refresh(ctx)

	ticker := time.NewTicker(interval)
	defer ticker.Stop()

	for {
		select {
		case <-ctx.Done():
			return
		case <-ticker.C:
			w.refresh(ctx)
		}
	}
}

func (w *NameCardLifecycleWorker) refresh(parent context.Context) {
	ctx, cancel := context.WithTimeout(parent, lifecycleRefreshTimeout)
	defer cancel()

	updated, err := w.repository.RefreshLifecycleStates(ctx)
	if err != nil {
		if !errors.Is(err, context.Canceled) {
			log.Printf("name-card lifecycle worker failed: %v", err)
		}
		return
	}

	log.Printf("name-card lifecycle worker completed: %d card(s) updated", updated)
}
