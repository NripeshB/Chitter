#Local development. The api reads DATABASE_URL from the env.
DATABASE_URL ?= postgres://chitter:chitter@localhost:5432/chitter?sslmode=disable&connect_timeout=5
export DATABASE_URL

.PHONY: up down run test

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
