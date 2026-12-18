package postgres 

import (
	"database/sql"
)

type Repository struct {
	db *sql.DB
}

func NewRepository(db *sql.DB) (*Repository, error) {
	if db == nil {
		return nil, ErrDatabaseNil
	}

	return &Repository{
		db : db,
	}, nil
}