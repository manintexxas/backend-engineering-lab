package http

import (
	"encoding/json"
	"errors"
	"io"
	"net/http"
	"path/filepath"
	"strings"
	"time"

	"01-NameCardGenerator/internal/service"
)

type NameCardHandler struct {
	service  *service.NameCardService
	photoDir string
}

func NewNameCardHandler(svc *service.NameCardService) *NameCardHandler {
	return &NameCardHandler{
		service:  svc,
		photoDir: filepath.Join("storage", "photos"),
	}
}

type nameCardRequest struct {
	Name        string   `json:"name"`
	DateOfBirth string   `json:"date_of_birth"`
	Address     *string  `json:"address"`
	Gender      string   `json:"gender"`
	HeightCM    *int16   `json:"height_cm"`
	WeightKG    *float64 `json:"weight_kg"`
	Race        string   `json:"race"`
	Quote       string   `json:"quote"`
	PhotoPath   string   `json:"photo_path"`
}

type errorResponse struct {
	Error string `json:"error"`
}

func writeJSON(w http.ResponseWriter, status int, data any) {
	w.Header().Set("Content-Type", "application/json")
	w.WriteHeader(status)
	_ = json.NewEncoder(w).Encode(data)
}

func writeError(w http.ResponseWriter, status int, message string) {
	writeJSON(w, status, errorResponse{Error: message})
}

func decodeJSON(w http.ResponseWriter, r *http.Request, dst any) error {
	r.Body = http.MaxBytesReader(w, r.Body, 1<<20)
	decoder := json.NewDecoder(r.Body)
	decoder.DisallowUnknownFields()

	if err := decoder.Decode(dst); err != nil {
		return err
	}
	var extra any
	if err := decoder.Decode(&extra); err != io.EOF {
		if err == nil {
			return errors.New("request body must contain only one JSON value")
		}
		return err
	}
	return nil
}

func (req *nameCardRequest) toNameCard() (*service.NameCard, error) {
	birth, err := time.Parse("2006-01-02", req.DateOfBirth)
	if err != nil {
		return nil, err
	}

	var address *service.Address
	if req.Address != nil {
		value := service.Address(*req.Address)
		address = &value
	}

	return &service.NameCard{
		Name:        service.Name(strings.TrimSpace(req.Name)),
		DateOfBirth: &birth,
		Address:     address,
		Gender:      service.Gender(req.Gender),
		HeightCM:    req.HeightCM,
		WeightKG:    req.WeightKG,
		Race:        service.Race(req.Race),
		Quote:       service.Quote(req.Quote),
		PhotoPath:   req.PhotoPath,
	}, nil
}

func (h *NameCardHandler) Create(w http.ResponseWriter, r *http.Request) {
	var req nameCardRequest
	if err := decodeJSON(w, r, &req); err != nil {
		writeError(w, http.StatusBadRequest, "invalid request body")
		return
	}

	card, err := req.toNameCard()
	if err != nil {
		writeError(w, http.StatusBadRequest, "invalid date_of_birth; use YYYY-MM-DD")
		return
	}

	created, err := h.service.Create(r.Context(), card)
	if err != nil {
		if errors.Is(err, service.ErrNameLength) ||
			errors.Is(err, service.ErrDateOfBirthRequired) ||
			errors.Is(err, service.ErrDateOfBirthInvalid) {
			writeError(w, http.StatusBadRequest, "invalid name card details")
			return
		}
		writeError(w, http.StatusInternalServerError, "failed to create name card")
		return
	}
	writeJSON(w, http.StatusCreated, created)
}

func (h *NameCardHandler) GetByProgramID(w http.ResponseWriter, r *http.Request) {
	id := service.ProgramID(r.PathValue("program_id"))
	card, err := h.service.GetByProgramID(r.Context(), id)
	if err != nil {
		writeError(w, http.StatusNotFound, "name card not found")
		return
	}
	writeJSON(w, http.StatusOK, card)
}

func (h *NameCardHandler) List(w http.ResponseWriter, r *http.Request) {
	cards, err := h.service.List(r.Context())
	if err != nil {
		writeError(w, http.StatusInternalServerError, "failed to list name cards")
		return
	}
	writeJSON(w, http.StatusOK, cards)
}

func (h *NameCardHandler) ListArchive(w http.ResponseWriter, r *http.Request) {
	cards, err := h.service.ListArchive(r.Context())
	if err != nil {
		writeError(w, http.StatusInternalServerError, "failed to list archived name cards")
		return
	}
	writeJSON(w, http.StatusOK, cards)
}

func (h *NameCardHandler) Update(w http.ResponseWriter, r *http.Request) {
	id := service.ProgramID(r.PathValue("program_id"))

	var req nameCardRequest
	if err := decodeJSON(w, r, &req); err != nil {
		writeError(w, http.StatusBadRequest, "invalid request body")
		return
	}

	card, err := req.toNameCard()
	if err != nil {
		writeError(w, http.StatusBadRequest, "invalid date_of_birth; use YYYY-MM-DD")
		return
	}
	card.ProgramID = id

	updated, err := h.service.Update(r.Context(), card)
	if err != nil {
		if errors.Is(err, service.ErrNameLength) ||
			errors.Is(err, service.ErrDateOfBirthRequired) ||
			errors.Is(err, service.ErrDateOfBirthInvalid) {
			writeError(w, http.StatusBadRequest, "invalid name card details")
			return
		}
		writeError(w, http.StatusConflict, "name card cannot be changed in its current state")
		return
	}
	writeJSON(w, http.StatusOK, updated)
}

func (h *NameCardHandler) Renew(w http.ResponseWriter, r *http.Request) {
	id := service.ProgramID(r.PathValue("program_id"))
	card, err := h.service.Renew(r.Context(), id)
	if err != nil {
		writeError(w, http.StatusConflict, "name card is outside its renewal period")
		return
	}
	writeJSON(w, http.StatusOK, card)
}

func (h *NameCardHandler) Archive(w http.ResponseWriter, r *http.Request) {
	id := service.ProgramID(r.PathValue("program_id"))
	card, err := h.service.Archive(r.Context(), id)
	if err != nil {
		writeError(w, http.StatusConflict, "name card cannot be archived in its current state")
		return
	}
	writeJSON(w, http.StatusOK, card)
}

func (h *NameCardHandler) Recover(w http.ResponseWriter, r *http.Request) {
	id := service.ProgramID(r.PathValue("program_id"))
	card, err := h.service.Recover(r.Context(), id)
	if err != nil {
		writeError(w, http.StatusConflict, "name card is outside its recovery period")
		return
	}
	writeJSON(w, http.StatusOK, card)
}

// ServePhoto serves only a filename from the local, git-ignored storage directory.
func (h *NameCardHandler) ServePhoto(w http.ResponseWriter, r *http.Request) {
	filename := r.PathValue("filename")
	if filename == "" ||
		filename == "." ||
		filename == ".." ||
		filepath.Base(filename) != filename {
		http.NotFound(w, r)
		return
	}

	ext := strings.ToLower(filepath.Ext(filename))
	switch ext {
	case ".webp", ".png", ".jpg", ".jpeg":
		// Supported image formats.
	default:
		http.NotFound(w, r)
		return
	}

	http.ServeFile(w, r, filepath.Join(h.photoDir, filename))
}
