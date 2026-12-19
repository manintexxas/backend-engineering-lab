// Covers the photo-upload HTTP boundary: accepted image content is stored under a generated filename, while unsupported content is rejected.
package http

import (
	"bytes"
	"encoding/json"
	"mime/multipart"
	"net/http"
	"net/http/httptest"
	"os"
	"path/filepath"
	"testing"
)

func TestUploadPhotoStoresGeneratedImage(t *testing.T) {
	photoDir := t.TempDir()
	handler := NewNameCardHandler(nil, photoDir)

	var body bytes.Buffer
	writer := multipart.NewWriter(&body)
	part, err := writer.CreateFormFile("photo", "member.png")
	if err != nil {
		t.Fatalf("create multipart file: %v", err)
	}

	pngHeader := []byte{0x89, 'P', 'N', 'G', 0x0D, 0x0A, 0x1A, 0x0A}
	if _, err := part.Write(pngHeader); err != nil {
		t.Fatalf("write image header: %v", err)
	}
	if err := writer.Close(); err != nil {
		t.Fatalf("close multipart writer: %v", err)
	}

	request := httptest.NewRequest(http.MethodPost, "/storage/photos", &body)
	request.Header.Set("Content-Type", writer.FormDataContentType())
	response := httptest.NewRecorder()
	handler.UploadPhoto(response, request)

	if response.Code != http.StatusCreated {
		t.Fatalf("expected status %d, got %d: %s", http.StatusCreated, response.Code, response.Body.String())
	}

	var result struct {
		PhotoPath string `json:"photo_path"`
	}
	if err := json.Unmarshal(response.Body.Bytes(), &result); err != nil {
		t.Fatalf("decode response: %v", err)
	}

	filename := filepath.Base(result.PhotoPath)
	if filename == "" || filename == "." || filepath.Ext(filename) != ".png" {
		t.Fatalf("unexpected photo path: %q", result.PhotoPath)
	}
	if _, err := os.Stat(filepath.Join(photoDir, filename)); err != nil {
		t.Fatalf("uploaded image was not stored: %v", err)
	}
}

func TestUploadPhotoRejectsUnsupportedContent(t *testing.T) {
	handler := NewNameCardHandler(nil, t.TempDir())

	var body bytes.Buffer
	writer := multipart.NewWriter(&body)
	part, err := writer.CreateFormFile("photo", "not-an-image.txt")
	if err != nil {
		t.Fatalf("create multipart file: %v", err)
	}
	if _, err := part.Write([]byte("this is not an image")); err != nil {
		t.Fatalf("write content: %v", err)
	}
	if err := writer.Close(); err != nil {
		t.Fatalf("close multipart writer: %v", err)
	}

	request := httptest.NewRequest(http.MethodPost, "/storage/photos", &body)
	request.Header.Set("Content-Type", writer.FormDataContentType())
	response := httptest.NewRecorder()
	handler.UploadPhoto(response, request)

	if response.Code != http.StatusUnsupportedMediaType {
		t.Fatalf("expected status %d, got %d", http.StatusUnsupportedMediaType, response.Code)
	}
}
