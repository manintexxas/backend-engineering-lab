ALTER TABLE name_cards
DROP CONSTRAINT IF EXISTS name_cards_lifecycle_state_check;

ALTER TABLE name_cards
DROP COLUMN IF EXISTS lifecycle_state;
