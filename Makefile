.PHONY: up dev local sources pull build watch assets logs ps down backup smoke

up:
	./scripts/dev up

# Sincroniza os repositórios, compila e sobe a stack.
dev local:
	HOTEL_MODE=local ./scripts/dev up

sources pull:
	./scripts/sources update --with-gamedata

build:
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
