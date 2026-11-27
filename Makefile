.PHONY: install lint format format-check test

install:
	uv sync --locked

lint:
	uv run pylint app tests

format:
	uv run black .

format-check:
	uv run black --check .

test:
	uv run pytest --cov=app tests
