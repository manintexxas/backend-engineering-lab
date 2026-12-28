// Package dto defines the JSON contracts exchanged by the configuration HTTP endpoints.
package dto

import (
	"time"

	domain "02-RequestLimit/internal/domain/gatekeeper"
)

type ConfigurationUpdateRequest struct {
	IPLimit *int `json:"ip_limit"`
	AccountLimit *int `json:"account_limit"`
	WindowDurationSeconds *int64 `json:"window_duration_seconds"`
	IPLimiterEnabled *bool `json:"ip_limiter_enabled"`
	AccountLimiterEnabled *bool `json:"account_limiter_enabled"`
	RejectionMessage *string `json:"rejection_message"`
	RetryAfterEnabled *bool `json:"retry_after_enabled"`
}

type ConfigurationResponse struct {
	ID int16 `json:"id"`
	IPLimit int `json:"ip_limit"`
	AccountLimit int `json:"account_limit"`
	WindowDurationSeconds float64 `json:"window_duration_seconds"`
	IPLimiterEnabled bool `json:"ip_limiter_enabled"`
	AccountLimiterEnabled bool `json:"account_limiter_enabled"`
	RejectionMessage string `json:"rejection_message"`
	RetryAfterEnabled bool `json:"retry_after_enabled"`
	CreatedAt time.Time `json:"created_at"`
	UpdatedAt time.Time `json:"updated_at"`
}

func (r ConfigurationUpdateRequest) ToDomain() domain.ConfigurationUpdate {
	update := domain.ConfigurationUpdate{
		IPLimit: r.IPLimit, AccountLimit: r.AccountLimit,
		IPLimiterEnabled: r.IPLimiterEnabled,
		AccountLimiterEnabled: r.AccountLimiterEnabled,
		RejectionMessage: r.RejectionMessage,
		RetryAfterEnabled: r.RetryAfterEnabled,
	}
	if r.WindowDurationSeconds != nil {
		duration := time.Duration(*r.WindowDurationSeconds) * time.Second
		update.WindowDuration = &duration
	}
	return update
}

func NewConfigurationResponse(c *domain.Configuration) ConfigurationResponse {
	return ConfigurationResponse{
		ID: c.ID, IPLimit: c.IPLimit, AccountLimit: c.AccountLimit,
		WindowDurationSeconds: c.WindowDuration.Seconds(),
		IPLimiterEnabled: c.IPLimiterEnabled,
		AccountLimiterEnabled: c.AccountLimiterEnabled,
		RejectionMessage: c.RejectionMessage,
		RetryAfterEnabled: c.RetryAfterEnabled,
		CreatedAt: c.CreatedAt, UpdatedAt: c.UpdatedAt,
	}
}
