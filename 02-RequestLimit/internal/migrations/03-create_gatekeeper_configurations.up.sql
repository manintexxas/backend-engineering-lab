CREATE TABLE gatekeeper.configurations (
    id SMALLINT PRIMARY KEY DEFAULT 1,
    ip_limit INTEGER NOT NULL DEFAULT 20,
    account_limit INTEGER NOT NULL DEFAULT 5,
    window_duration INTERVAL NOT NULL DEFAULT INTERVAL '1 second',
    ip_limit_enabled BOOLEAN NOT NULL DEFAULT TRUE,
    account_limiter_enabled BOOLEAN NOT NULL DEFAULT TRUE,
    rejection_message TEXT NOT NULL DEFAULT 'Too many attempt, please try again after {retry_after}.',
    retry_after_enabled BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT chk_configuration_singleton CHECK (id = 1),
    CONSTRAINT chk_ip_limit_positive CHECK (ip_limit > 0),
    CONSTRAINT chk_account_limit_positive CHECK (account_limit > 0),
    CONSTRAINT chk_window_duration_positive CHECK (
        window_duration > INTERVAL '0 seconds'
    )
);

INSERT INTO
    gatekeeper.configurations (
        id,
        ip_limit,
        account_limit,
        window_duration,
        ip_limit_enabled,
        account_limiter_enabled,
        rejection_message,
        retry_after_enabled
    )
VALUES (
        1,
        20,
        5,
        INTERVAL '1 second',
        TRUE,
        TRUE,
        'Too many attempt, please try again after {retry_after}.',
        TRUE
    );