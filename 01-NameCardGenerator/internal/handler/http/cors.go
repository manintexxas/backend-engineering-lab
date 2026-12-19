package http

import (
	"net"
	"net/http"
	"net/url"
	"strings"
)

// DevelopmentCORS allows browser requests from local development origins.
// It is development-only and is not a substitute for authentication or authorization.
func DevelopmentCORS(next http.Handler) http.Handler {
	return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		// Validate the supplied Origin before reflecting it in CORS response headers.
		origin := strings.TrimSpace(r.Header.Get("Origin"))
		allowed := isLocalDevelopmentOrigin(origin)

		// A permitted preflight request is answered here without invoking the next handler.
		if r.Method == http.MethodOptions {
			if !allowed {
				http.Error(w, "CORS origin not allowed", http.StatusForbidden)
				return
			}

			w.Header().Set("Access-Control-Allow-Origin", origin)
			w.Header().Add("Vary", "Origin")
			w.Header().Set("Access-Control-Allow-Methods", "GET, POST, PUT, OPTIONS")
			w.Header().Set("Access-Control-Allow-Headers", "Accept, Content-Type")
			w.Header().Set("Access-Control-Max-Age", "600")
			w.WriteHeader(http.StatusNoContent)
			return
		}

		if allowed {
			w.Header().Set("Access-Control-Allow-Origin", origin)
			w.Header().Add("Vary", "Origin")
		}

		next.ServeHTTP(w, r)
	})
}

// isLocalDevelopmentOrigin accepts HTTP origins on localhost or a loopback IP address.
func isLocalDevelopmentOrigin(origin string) bool {
	if origin == "" {
		return false
	}

	parsed, err := url.Parse(origin)
	if err != nil || parsed.Scheme != "http" || parsed.Host == "" {
		return false
	}

	host := strings.Trim(parsed.Hostname(), "[]")
	if host == "localhost" {
		return true
	}

	ip := net.ParseIP(host)
	return ip != nil && ip.IsLoopback()
}
