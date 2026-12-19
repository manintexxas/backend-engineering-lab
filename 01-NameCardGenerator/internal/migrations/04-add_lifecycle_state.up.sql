ALTER TABLE name_cards
ADD COLUMN lifecycle_state VARCHAR(16) NOT NULL DEFAULT 'NEW CARD';

ALTER TABLE name_cards
ADD CONSTRAINT name_cards_lifecycle_state_check
CHECK (
    lifecycle_state IN (
        'NEW CARD',
        'RENEWED',
        'EXPIRED',
        'RECOVERY',
        'DELETED'
    )
);

WITH calculated AS (
    SELECT
        uuid,
        CASE
            WHEN deleted_at IS NOT NULL THEN
                CASE
                    WHEN CURRENT_TIMESTAMP >= deleted_at + INTERVAL '7 days'
                        OR CURRENT_TIMESTAMP >= expires_at + INTERVAL '7 days'
                    THEN 'DELETED'
                    ELSE 'RECOVERY'
                END
            WHEN CURRENT_TIMESTAMP >= expires_at + INTERVAL '7 days'
            THEN 'DELETED'
            WHEN CURRENT_TIMESTAMP >= expires_at
            THEN 'EXPIRED'
            WHEN renewal_count > 0
            THEN 'RENEWED'
            ELSE 'NEW CARD'
        END AS next_state
    FROM name_cards
)
UPDATE name_cards AS card
SET lifecycle_state = calculated.next_state
FROM calculated
WHERE card.uuid = calculated.uuid;
