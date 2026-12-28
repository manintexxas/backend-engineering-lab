// Package handler maps HTTP requests to Gatekeeper service calls and JSON responses.
package handler

import (
	"context"
	"encoding/json"
	"errors"
	"io"
	"net/http"

	domain "02-RequestLimit/internal/domain/gatekeeper"
	"02-RequestLimit/internal/handler/dto"
	"02-RequestLimit/internal/service"
)

type GatekeeperConfigurationService interface {
	GetConfiguration(ctx context.Context) (*domain.Configuration, error)
	UpdateConfiguration(ctx context.Context, update domain.ConfigurationUpdate) (*domain.Configuration, error)
}

type GatekeeperHandler struct { service GatekeeperConfigurationService }

func NewGatekeeperHandler(s GatekeeperConfigurationService) *GatekeeperHandler {
	return &GatekeeperHandler{service: s}
}

func (h *GatekeeperHandler) GetConfiguration(w http.ResponseWriter, r *http.Request) {
	configuration, err := h.service.GetConfiguration(r.Context())
	if err != nil { writeError(w, http.StatusInternalServerError, "could not retrieve configuration"); return }
	writeJSON(w, http.StatusOK, dto.NewConfigurationResponse(configuration))
}

func (h *GatekeeperHandler) UpdateConfiguration(w http.ResponseWriter, r *http.Request) {
	r.Body = http.MaxBytesReader(w, r.Body, 1<<20)
	defer r.Body.Close()

	var request dto.ConfigurationUpdateRequest
	decoder := json.NewDecoder(r.Body)
	decoder.DisallowUnknownFields()
	if err := decoder.Decode(&request); err != nil {
		writeError(w, http.StatusBadRequest, ErrInvalidRequestBody.Error())
		return
	}
	if err := decoder.Decode(&struct{}{}); !errors.Is(err, io.EOF) {
		writeError(w, http.StatusBadRequest, ErrInvalidRequestBody.Error())
		return
	}

	configuration, err := h.service.UpdateConfiguration(r.Context(), request.ToDomain())
	if err != nil {
		switch {
		case errors.Is(err, service.ErrConfigurationUpdateDevelopmentOnly):
			writeError(w, http.StatusForbidden, err.Error())
		case errors.Is(err, domain.ErrEmptyConfigurationUpdate),
			errors.Is(err, domain.ErrInvalidIPLimit),
			errors.Is(err, domain.ErrInvalidAccountLimit),
			errors.Is(err, domain.ErrInvalidWindowDuration),
			errors.Is(err, domain.ErrInvalidRejectionMessage):
			writeError(w, http.StatusBadRequest, err.Error())
		default:
			writeError(w, http.StatusInternalServerError, "could not update configuration")
		}
		return
	}
	writeJSON(w, http.StatusOK, dto.NewConfigurationResponse(configuration))
}

func writeJSON(w http.ResponseWriter, status int, value any) {
	w.Header().Set("Content-Type", "application/json; charset=utf-8")
	w.WriteHeader(status)
	_ = json.NewEncoder(w).Encode(value)
}

func writeError(w http.ResponseWriter, status int, message string) {
	writeJSON(w, status, map[string]string{"error": message})
}
