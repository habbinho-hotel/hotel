.PHONY: up dev local sources pull build watch assets logs ps down backup smoke

up:
	./scripts/dev up

# Um comando para desenvolver: clona o que faltar, compila e sobe tudo.
dev: sources
	HOTEL_MODE=local ./scripts/dev up

local: sources
	HOTEL_MODE=local ./scripts/dev up

sources:
	./scripts/sources

pull:
	./scripts/sources update

build: sources
	HOTEL_MODE=local ./scripts/dev build

watch: sources
	HOTEL_MODE=local ./scripts/dev compose watch --no-up emulator client

assets:
	HOTEL_MODE=local ./scripts/dev assets

logs:
	./scripts/dev compose logs -f

ps:
	./scripts/dev compose ps

down:
	./scripts/dev compose down

backup:
	./scripts/dev backup

smoke:
	./scripts/smoke
