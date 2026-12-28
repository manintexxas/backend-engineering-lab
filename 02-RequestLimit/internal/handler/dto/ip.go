// Package dto contains HTTP request and response representations.
package dto

import (
	"time"

	domain "02-RequestLimit/internal/domain/ip"
)

// IPAddressResponse is the public representation of the IP observed by the backend.
type IPAddressResponse struct {
	ID        int64     `json:"id"`
	Address   string    `json:"address"`
	CreatedAt time.Time `json:"created_at"`
}

// NewIPAddressResponse converts an IP domain model to an HTTP response.
func NewIPAddressResponse(address *domain.Address) IPAddressResponse {
	return IPAddressResponse{
		ID: address.ID, Address: address.Value, CreatedAt: address.CreatedAt,
	}
}
