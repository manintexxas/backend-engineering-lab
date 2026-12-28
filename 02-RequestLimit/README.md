# 02-RequestLimit

API baseline for the Gatekeeper / Request Limit learning project.

## Run locally

1. Create a local `.env` from `.env.example`.
2. Set `DATABASE_URL` to the PostgreSQL database where the existing migrations have been applied.
3. From this directory, download dependencies and start the API:

```sh
go mod tidy
go run ./cmd/api
```

The server listens on `APP_HOST:APP_PORT`. The health endpoint is `GET /health`.

## Configuration API

- `GET /api/v1/configurations`: reads the current singleton Gatekeeper configuration.
- `PATCH /api/v1/configurations`: partially updates configuration. Only fields included in the JSON body are changed. This operation is restricted to `APP_ENV=development`.

Example PATCH body:

```json
{
  "ip_limit": 20,
  "account_limit": 5,
  "window_duration_seconds": 1
}
```

The API currently provides the configuration and application bootstrap baseline. Request quota evaluation, usage logging, and development reset endpoints are separate implementation steps.
