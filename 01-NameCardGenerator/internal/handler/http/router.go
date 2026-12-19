package http

import stdhttp "net/http"

// NewRouter registers the HTTP endpoints handled by the Name Card API.
func NewRouter(handler *NameCardHandler) *stdhttp.ServeMux {
	mux := stdhttp.NewServeMux()
	// Collection routes create and list active name cards.
	// Item routes operate on a card identified by its program ID.
	mux.HandleFunc("POST /name-cards", handler.Create)
	mux.HandleFunc("GET /name-cards", handler.List)
	mux.HandleFunc("GET /name-cards/archive", handler.ListArchive)
	mux.HandleFunc("GET /name-cards/{program_id}", handler.GetByProgramID)
	mux.HandleFunc("PUT /name-cards/{program_id}", handler.Update)
	mux.HandleFunc("POST /name-cards/{program_id}/renew", handler.Renew)
	mux.HandleFunc("POST /name-cards/{program_id}/archive", handler.Archive)
	mux.HandleFunc("POST /name-cards/{program_id}/recover", handler.Recover)
	mux.HandleFunc("POST /storage/photos", handler.UploadPhoto)
	mux.HandleFunc("GET /storage/photos/{filename}", handler.ServePhoto)
	return mux
}
