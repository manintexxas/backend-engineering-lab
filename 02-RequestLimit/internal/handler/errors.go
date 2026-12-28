// Package handler declares errors for malformed HTTP request payloads.
package handler

import "errors"

var ErrInvalidRequestBody = errors.New("invalid request body")
