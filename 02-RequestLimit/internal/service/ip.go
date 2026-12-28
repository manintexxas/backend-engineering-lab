// Package service coordinates client IP identity use cases.
package service

import (
	"context"
	"fmt"
	"net"
	"net/netip"
	"strings"

	domain "02-RequestLimit/internal/domain/ip"
)

// IPRepository defines the IP persistence required by this service.
type IPRepository interface {
	FindOrCreate(ctx context.Context, address string) (*domain.Address, error)
}

// IPService resolves the network peer address and persists its identity.
type IPService struct {
	repository IPRepository
}

// NewIPService creates an IP service.
func NewIPService(repository IPRepository) (*IPService, error) {
	if repository == nil {
		return nil, ErrIPRepositoryNil
	}
	return &IPService{repository: repository}, nil
}

// ResolveClientAddress parses the HTTP connection's RemoteAddr and finds or creates it in PostgreSQL.
// Forwarded headers are intentionally not used because no trusted proxy is configured.
func (s *IPService) ResolveClientAddress(ctx context.Context, remoteAddr string) (*domain.Address, error) {
	host, _, err := net.SplitHostPort(strings.TrimSpace(remoteAddr))
	if err != nil {
		host = strings.TrimSpace(remoteAddr)
	}

	address, err := netip.ParseAddr(host)
	if err != nil {
		return nil, domain.ErrInvalidRemoteAddress
	}
	address = address.WithZone("").Unmap()

	result, err := s.repository.FindOrCreate(ctx, address.String())
	if err != nil {
		return nil, fmt.Errorf("resolve client IP address: %w", err)
	}
	return result, nil
}
