.PHONY: server-install server-migrate server-seed server-test server-dev mobile-get mobile-test mobile-analyze web-dev web-build

server-install:
	cd server && uv sync

server-migrate:
	cd server && uv run alembic upgrade head

server-seed:
	cd server && uv run python -m app.seed

server-test:
	cd server && uv run pytest

server-dev:
	cd server && uv run fastapi dev app/main.py

mobile-get:
	cd mobile && flutter pub get

mobile-test:
	cd mobile && flutter test

mobile-analyze:
	cd mobile && flutter analyze

web-dev:
	cd web && npm run dev

web-build:
	cd web && npm run build
