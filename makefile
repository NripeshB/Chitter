#Local development. The api reads DATABASE_URL from the env.
DATABASE_URL ?= postgres://chitter:chitter@localhost:5432/chitter?sslmode=disable&connect_timeout=5
export DATABASE_URL

.PHONY: up down run test seed load explain


# start postgres and wait until its healthy
up:
	docker compose up -d --wait

#stop postgres (the data stays in its volume )
down:
	docker compose down

# build the api in bin and run it 
run:
	go build -o bin/api ./cmd/api
	./bin/api

test:
	go test -race ./...

#fill the database with a graph of a 100,000 users (it empties it first)
seed:
	go run ./cmd/seed --users 100000 --seed 1

# run k6 script from load/, in docker: make load S=feed
load:
	docker compose run --rm -e VUS k6 run /load/$(S).js

# what postgres does to build one user feed: make explain U=42
explain:
	@docker compose exec -T postgres psql -U chitter -v user=$(U) < db/explain/feed.sql \
	| grep -E "Scan|Execution"
