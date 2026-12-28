CREATE TABLE ip.ip_addresses (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    address INET NOT NULL UNIQUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE account.accounts (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid (),
    username VARCHAR(50) NOT NULL UNIQUE,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE ip.request_logs (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    ip_id BIGINT NOT NULL,
    requested_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT fk_ip_request_logs_ip FOREIGN KEY (ip_id) REFERENCES ip.ip_addresses (id) ON DELETE CASCADE
);

CREATE TABLE account.request_logs (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    account_id UUID NOT NULL,
    requested_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT fn_account_request_logs_account FOREIGN KEY (account_id) REFERENCES account.accounts (id) ON DELETE CASCADE
);

CREATE INDEX idx_ip_request_logs_window ON ip.request_logs (ip_id, requested_at);

CREATE INDEX idx_account_request_logs_window ON account.request_logs (account_id, requested_at);