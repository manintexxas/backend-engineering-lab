-- Rollback: remove the date-of-birth column added by migration 02.
ALTER TABLE name_cards DROP COLUMN IF EXISTS date_of_birth;