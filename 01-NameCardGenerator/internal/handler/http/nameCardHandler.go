package http

import (
	"bytes"
	"crypto/rand"
	"encoding/hex"
	"encoding/json"
	"errors"
	"io"
	"net/http"
	"os"
	"path/filepath"
	"strings"
	"time"

	"01-NameCardGenerator/internal/service"
)

const maxPhotoSize int64 = 5 << 20

// NameCardHandler adapts HTTP requests and responses to NameCardService operations.
type NameCardHandler struct {
	service  *service.NameCardService
	photoDir string
}

// NewNameCardHandler creates the HTTP adapter and configures its photo storage directory.
func NewNameCardHandler(svc *service.NameCardService, photoDirectories ...string) *NameCardHandler {
	photoDir := filepath.Join("storage", "photos")
	if len(photoDirectories) > 0 && strings.TrimSpace(photoDirectories[0]) != "" {
		photoDir = photoDirectories[0]
	}
	return &NameCardHandler{service: svc, photoDir: photoDir}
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

// decodeJSON limits request size, rejects unknown fields, and requires a single JSON value.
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

// toNameCard converts the transport request into the application's domain model.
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

// Create validates and maps an incoming request before asking the service to create a card.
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

// GetByProgramID returns the card associated with the program ID in the URL.
func (h *NameCardHandler) GetByProgramID(w http.ResponseWriter, r *http.Request) {
	id := service.ProgramID(r.PathValue("program_id"))
	card, err := h.service.GetByProgramID(r.Context(), id)
	if err != nil {
		writeError(w, http.StatusNotFound, "name card not found")
		return
	}
	writeJSON(w, http.StatusOK, card)
}

// List returns active cards and optionally filters them using the q query parameter.
func (h *NameCardHandler) List(w http.ResponseWriter, r *http.Request) {
	query := strings.TrimSpace(r.URL.Query().Get("q"))
	queryRunes := []rune(query)
	if len(queryRunes) > 80 {
		query = string(queryRunes[:80])
	}
	var cards []service.NameCard
	var err error
	if query == "" {
		cards, err = h.service.List(r.Context())
	} else {
		cards, err = h.service.Search(r.Context(), query)
	}
	if err != nil {
		writeError(w, http.StatusInternalServerError, "failed to list name cards")
		return
	}
	writeJSON(w, http.StatusOK, cards)
}

// ListArchive returns cards that are in the archive view.
func (h *NameCardHandler) ListArchive(w http.ResponseWriter, r *http.Request) {
	cards, err := h.service.ListArchive(r.Context())
	if err != nil {
		writeError(w, http.StatusInternalServerError, "failed to list archived name cards")
		return
	}
	writeJSON(w, http.StatusOK, cards)
}

// Update maps the request and delegates the change rules to the service.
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

// Renew delegates the renewal eligibility and state change to the service.
func (h *NameCardHandler) Renew(w http.ResponseWriter, r *http.Request) {
	id := service.ProgramID(r.PathValue("program_id"))
	card, err := h.service.Renew(r.Context(), id)
	if err != nil {
		writeError(w, http.StatusConflict, "name card is outside its renewal period")
		return
	}
	writeJSON(w, http.StatusOK, card)
}

// Archive delegates the archive transition to the service.
func (h *NameCardHandler) Archive(w http.ResponseWriter, r *http.Request) {
	id := service.ProgramID(r.PathValue("program_id"))
	card, err := h.service.Archive(r.Context(), id)
	if err != nil {
		writeError(w, http.StatusConflict, "name card cannot be archived in its current state")
		return
	}
	writeJSON(w, http.StatusOK, card)
}

// Recover delegates recovery eligibility and state change to the service.
func (h *NameCardHandler) Recover(w http.ResponseWriter, r *http.Request) {
	id := service.ProgramID(r.PathValue("program_id"))
	card, err := h.service.Recover(r.Context(), id)
	if err != nil {
		writeError(w, http.StatusConflict, "name card is outside its recovery period")
		return
	}
	writeJSON(w, http.StatusOK, card)
}

// photoExtension checks image file signatures instead of trusting a client-provided filename.
func photoExtension(data []byte) (string, bool) {
	if len(data) >= 3 && data[0] == 0xFF && data[1] == 0xD8 && data[2] == 0xFF {
		return ".jpg", true
	}
	if len(data) >= 8 && bytes.Equal(data[:8], []byte{0x89, 'P', 'N', 'G', 0x0D, 0x0A, 0x1A, 0x0A}) {
		return ".png", true
	}
	if len(data) >= 12 && string(data[:4]) == "RIFF" && string(data[8:12]) == "WEBP" {
		return ".webp", true
	}
	return "", false
}

// UploadPhoto validates and stores a supported image before returning its storage path.
func (h *NameCardHandler) UploadPhoto(w http.ResponseWriter, r *http.Request) {
	r.Body = http.MaxBytesReader(w, r.Body, maxPhotoSize+(1<<20))
	file, _, err := r.FormFile("photo")
	if err != nil {
		writeError(w, http.StatusBadRequest, "select an image before uploading")
		return
	}
	defer file.Close()

	data, err := io.ReadAll(io.LimitReader(file, maxPhotoSize+1))
	if err != nil {
		writeError(w, http.StatusBadRequest, "could not read the uploaded image")
		return
	}
	if len(data) == 0 {
		writeError(w, http.StatusBadRequest, "the selected image is empty")
		return
	}
	if int64(len(data)) > maxPhotoSize {
		writeError(w, http.StatusRequestEntityTooLarge, "image must be 5 MB or smaller")
		return
	}
	extension, validImage := photoExtension(data)
	if !validImage {
		writeError(w, http.StatusUnsupportedMediaType, "use a valid JPG, PNG, or WebP image")
		return
	}
	if err := os.MkdirAll(h.photoDir, 0o750); err != nil {
		writeError(w, http.StatusInternalServerError, "photo storage is unavailable")
		return
	}

	var randomName [16]byte
	if _, err := rand.Read(randomName[:]); err != nil {
		writeError(w, http.StatusInternalServerError, "could not generate a photo name")
		return
	}
	filename := hex.EncodeToString(randomName[:]) + extension
	if err := os.WriteFile(filepath.Join(h.photoDir, filename), data, 0o640); err != nil {
		writeError(w, http.StatusInternalServerError, "could not save the uploaded image")
		return
	}
	writeJSON(w, http.StatusCreated, map[string]string{
		"photo_path": filepath.ToSlash(filepath.Join("storage", "photos", filename)),
	})
}

// ServePhoto serves a previously uploaded image from the configured photo directory.
func (h *NameCardHandler) ServePhoto(w http.ResponseWriter, r *http.Request) {
	filename := r.PathValue("filename")
	if filename == "" || filename == "." || filename == ".." || filepath.Base(filename) != filename {
		http.NotFound(w, r)
		return
	}
	ext := strings.ToLower(filepath.Ext(filename))
	switch ext {
	case ".webp", ".png", ".jpg", ".jpeg":
	default:
		http.NotFound(w, r)
		return
	}
	http.ServeFile(w, r, filepath.Join(h.photoDir, filename))
}
