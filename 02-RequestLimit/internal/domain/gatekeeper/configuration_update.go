// ConfigurationUpdate models a partial change; nil fields retain their current values.
package gatekeeper

import "time"

type ConfigurationUpdate struct {
	IPLimit *int
	AccountLimit *int
	WindowDuration *time.Duration
	IPLimiterEnabled *bool
	AccountLimiterEnabled *bool
	RejectionMessage *string
	RetryAfterEnabled *bool
}

func (u ConfigurationUpdate) IsEmpty() bool {
	return u.IPLimit == nil &&
		u.AccountLimit == nil &&
		u.WindowDuration == nil &&
		u.IPLimiterEnabled == nil &&
		u.AccountLimiterEnabled == nil &&
		u.RejectionMessage == nil &&
		u.RetryAfterEnabled == nil
}
