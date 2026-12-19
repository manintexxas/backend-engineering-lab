-- Expands the allowed address values to include UTOPIA CITY, SOUTH.
ALTER TABLE name_cards DROP CONSTRAINT name_cards_address_check;

ALTER TABLE name_cards
ADD CONSTRAINT name_cards_address_check CHECK (
    address IS NULL
    OR address IN (
        'UTOPIA CITY, CENTRAL',
        'UTOPIA CITY, NORTH',
        'UTOPIA CITY, EAST',
        'UTOPIA CITY, WEST',
        'UTOPIA CITY, SOUTH'
    )
);