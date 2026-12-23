// Package postgres opens the pool and runs migrations
package postgres

import (
	"context"
	"errors"
	"strings"

	db "github.com/NripeshB/Chitter/db"
	"github.com/golang-migrate/migrate/v4"
	_ "github.com/golang-migrate/migrate/v4/database/pgx/v5"
	"github.com/golang-migrate/migrate/v4/source/iofs"

	"github.com/jackc/pgx/v5/pgxpool"
)

// Connect opens a pool and checks that the database answers

func Connect(ctx context.Context, url string) (*pgxpool.Pool, error) {
	pool, err := pgxpool.New(ctx, url)
	if err != nil {
		return nil, err
	}
	// pgxpool.New only reads the url so we need to check if Pool is open
	if err = pool.Ping(ctx); err != nil {
		pool.Close()
		return nil, err
	}

	return pool, nil
}

// Migrate applies migrations
func Migrate(url string) error {
	src, err := iofs.New(db.Migrations, "migrations")
	if err != nil {
		return err
	}

	target := strings.Replace(url, "postgres://", "pgx5://", 1)
	m, err := migrate.NewWithSourceInstance("iofs", src, target)
	if err != nil {
		return err
	}
	defer m.Close()
	if err := m.Up(); err != nil && !errors.Is(err, migrate.ErrNoChange) {
		return err
	}
	return nil

}
