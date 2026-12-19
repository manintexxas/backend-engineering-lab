// Verifies that development CORS accepts local browser preflights and rejects origins outside the local allowlist.
package http

import (
	"net/http"
	"net/http/httptest"
	"testing"
)

func TestDevelopmentCORSAllowsLocalhostPreflight(t *testing.T) {
	handler := DevelopmentCORS(http.HandlerFunc(func(w http.ResponseWriter, _ *http.Request) {
		w.WriteHeader(http.StatusOK)
	}))

	req := httptest.NewRequest(http.MethodOptions, "/name-cards", nil)
	req.Header.Set("Origin", "http://localhost:7357")
	req.Header.Set("Access-Control-Request-Method", "POST")
	res := httptest.NewRecorder()

	handler.ServeHTTP(res, req)

	if res.Code != http.StatusNoContent {
		t.Fatalf("expected status %d, got %d", http.StatusNoContent, res.Code)
	}
	if got := res.Header().Get("Access-Control-Allow-Origin"); got != "http://localhost:7357" {
		t.Fatalf("unexpected allow-origin header: %q", got)
	}
}

func TestDevelopmentCORSRejectsExternalPreflight(t *testing.T) {
	handler := DevelopmentCORS(http.HandlerFunc(func(w http.ResponseWriter, _ *http.Request) {
		w.WriteHeader(http.StatusOK)
	}))

	req := httptest.NewRequest(http.MethodOptions, "/name-cards", nil)
	req.Header.Set("Origin", "https://example.com")
	res := httptest.NewRecorder()

	handler.ServeHTTP(res, req)

	if res.Code != http.StatusForbidden {
		t.Fatalf("expected status %d, got %d", http.StatusForbidden, res.Code)
	}
}
