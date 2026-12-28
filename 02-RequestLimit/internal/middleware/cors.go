// Package middleware contains shared HTTP middleware, including Cross-Origin Resource Sharing.
package middleware

import "net/http"

type CORSConfig struct {
	AllowedOrigins []string
	AllowedMethods []string
	AllowedHeaders []string
}

func CORS(cfg CORSConfig) func(http.Handler) http.Handler {
	origins := make(map[string]struct{}, len(cfg.AllowedOrigins))
	for _, origin := range cfg.AllowedOrigins { origins[origin] = struct{}{} }
	methods, headers := "GET, PATCH, POST, OPTIONS", "Content-Type, Authorization"
	if len(cfg.AllowedMethods) > 0 { methods = join(cfg.AllowedMethods) }
	if len(cfg.AllowedHeaders) > 0 { headers = join(cfg.AllowedHeaders) }

	return func(next http.Handler) http.Handler {
		return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
			origin := r.Header.Get("Origin")
			if _, ok := origins[origin]; ok {
				w.Header().Set("Access-Control-Allow-Origin", origin)
				w.Header().Add("Vary", "Origin")
				w.Header().Set("Access-Control-Allow-Methods", methods)
				w.Header().Set("Access-Control-Allow-Headers", headers)
			}
			if r.Method == http.MethodOptions { w.WriteHeader(http.StatusNoContent); return }
			next.ServeHTTP(w, r)
		})
	}
}

func join(values []string) string {
	result := ""
	for i, value := range values {
		if i > 0 { result += ", " }
		result += value
	}
	return result
}
