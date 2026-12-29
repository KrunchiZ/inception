LOGIN   := kchiang
DATA    := /home/$(LOGIN)/data
COMPOSE := docker compose -f srcs/docker-compose.yml

all: up

up:
	mkdir -p $(DATA)/mariadb $(DATA)/wordpress $(DATA)/backups
	$(COMPOSE) up --build -d

down:
	$(COMPOSE) down

logs:
	$(COMPOSE) logs -f

ps:
	$(COMPOSE) ps

clean:
	$(COMPOSE) down --rmi all

fclean:
	$(COMPOSE) down -v --rmi all
	sudo rm -rf $(DATA)/mariadb $(DATA)/wordpress $(DATA)/backups

re: fclean all

prune:
	docker builder prune -af

.PHONY: all up down logs ps clean fclean re prune
