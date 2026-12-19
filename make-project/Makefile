IMAGE ?= ck-mk-project
PORT ?= 8000

.PHONY: help test run check docker-build up down clean

help: ## list the targets
	@grep -E '^[a-z-]+:.*## ' Makefile | awk -F ':.*## ' '{printf "  %-14s %s\n", $$1, $$2}'

test: ## run the tests
	python3 -m unittest

run: ## serve the app on PORT
	python3 -m http.server $(PORT)

check: ## clean, then test
	$(MAKE) --no-print-directory clean
	$(MAKE) --no-print-directory test

docker-build: test ## build the Docker image, tests first
	docker build -q -t $(IMAGE) .

up: docker-build ## start it with Compose
	docker compose up -d

down: ## stop it with Compose
	docker compose down

clean: ## delete Python's cache
	rm -rf __pycache__
