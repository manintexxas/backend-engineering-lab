package worker

import (
	"context"
	"testing"
	"time"
)

type fakeLifecycleRepository struct {
	calls chan struct{}
}

func (f *fakeLifecycleRepository) RefreshLifecycleStates(ctx context.Context) (int64, error) {
	select {
	case f.calls <- struct{}{}:
		return 1, nil
	case <-ctx.Done():
		return 0, ctx.Err()
	}
}

func TestNameCardLifecycleWorkerRunsOnStartAndOnInterval(t *testing.T) {
	repository := &fakeLifecycleRepository{calls: make(chan struct{}, 4)}
	worker := &NameCardLifecycleWorker{
		repository: repository,
		interval:   10 * time.Millisecond,
	}

	ctx, cancel := context.WithCancel(context.Background())
	done := make(chan struct{})
	go func() {
		worker.Run(ctx)
		close(done)
	}()

	for call := 0; call < 2; call++ {
		select {
		case <-repository.calls:
		case <-time.After(time.Second):
			cancel()
			t.Fatal("worker did not run on schedule")
		}
	}

	cancel()
	select {
	case <-done:
	case <-time.After(time.Second):
		t.Fatal("worker did not stop after context cancellation")
	}
}
