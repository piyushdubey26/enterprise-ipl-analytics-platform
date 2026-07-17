.PHONY: install test format lint clean docker-up docker-down docker-build help

help:
	@echo "Available commands:"
	@echo "  install      : Install project dependencies using Poetry"
	@echo "  test         : Run tests using Pytest with coverage"
	@echo "  format       : Format codebase using Black and Isort"
	@echo "  lint         : Lint codebase using Flake8 and Black check"
	@echo "  clean        : Clean cache and temporary files"
	@echo "  docker-up    : Start local services (PostgreSQL, pgAdmin) using Docker Compose"
	@echo "  docker-down  : Stop local services using Docker Compose"
	@echo "  docker-build : Build docker containers"

install:
	poetry install

test:
	poetry run pytest --cov=src tests/ -v

format:
	poetry run black src tests
	poetry run isort src tests

lint:
	poetry run black --check src tests
	poetry run flake8 src tests

clean:
	find . -type d -name "__pycache__" -exec rm -rf {} +
	find . -type f -name "*.py[co]" -delete
	find . -type d -name ".pytest_cache" -exec rm -rf {} +
	find . -type d -name ".coverage" -delete
	find . -type d -name "htmlcov" -exec rm -rf {} +
	find . -type d -name "*.egg-info" -exec rm -rf {} +
	find . -type d -name "build" -exec rm -rf {} +
	find . -type d -name "dist" -exec rm -exec rm -rf {} +

docker-up:
	docker-compose up -d

docker-down:
	docker-compose down

docker-build:
	docker-compose build
