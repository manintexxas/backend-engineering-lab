CREATE TABLE name_cards (
    -- Identitas internal database
    uuid UUID PRIMARY KEY DEFAULT gen_random_uuid(),

-- Identitas publik pada kartu
program_id TEXT NOT NULL UNIQUE,

-- Informasi pribadi
name VARCHAR(50) NOT NULL,
address TEXT,
gender VARCHAR(17) NOT NULL DEFAULT 'PREFER NOT TO SAY' CHECK (
    gender IN (
        'MALE',
        'FEMALE',
        'PREFER NOT TO SAY'
    )
),
height_cm SMALLINT,
weight_kg NUMERIC(5, 2),
race VARCHAR(17) NOT NULL DEFAULT 'PREFER NOT TO SAY' CHECK (
    race IN (
        'HUMAN',
        'DWARF',
        'ORC',
        'DRAGON',
        'WITCH',
        'PREFER NOT TO SAY'
    )
),
quote TEXT NOT NULL DEFAULT 'UTOPIA adalah tempat yang menyenangkan untuk saya',
photo_path TEXT,

-- Lifecycle kartu
created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
expires_at TIMESTAMPTZ NOT NULL DEFAULT (
    CURRENT_TIMESTAMP + INTERVAL '7 days'
),
renewal_count INTEGER NOT NULL DEFAULT 0,
last_renewed_at TIMESTAMPTZ,

-- Soft delete dan recovery
deleted_at TIMESTAMPTZ DEFAULT NULL,

-- Validasi data
CONSTRAINT name_card_length
        CHECK (
            CHAR_LENGTH(BTRIM(name)) BETWEEN 2 AND 50
        ),

    CONSTRAINT name_cards_address_check
        CHECK (
            address IS NULL OR address IN (
                'UTOPIA CITY, CENTRAL',
                'UTOPIA CITY, NORTH',
                'UTOPIA CITY, EAST',
                'UTOPIA CITY, WEST'
            )
        ),

    CONSTRAINT name_cards_height_check
        CHECK (
            height_cm IS NULL OR height_cm BETWEEN 70 AND 300
        ),

    CONSTRAINT name_cards_weight_check
        CHECK (
            weight_kg IS NULL OR weight_kg BETWEEN 30 AND 500
        ),

    CONSTRAINT name_cards_renewal_count_check
        CHECK (renewal_count >= 0),

    CONSTRAINT name_cards_expiration_check
        CHECK (expires_at > created_at)
);