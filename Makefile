all: build up

up:
	cd src/ && docker-compose -f docker_compose.yml up -d

build:
	cd src/ && docker-compose -f docker_compose.yml build

down:
	cd src/ && docker-compose -f docker_compose.yml down

kill: down
	cd src/ && docker system prune -af --volumes ; docker volume prune -af

ps:
	cd src/ && docker ps -a

images:
	cd src/ && docker images -a

megakill: down kill
	cd /home/mbiagi/data/mysql/ && sudo rm -rf * && cd ../wordpress/ && sudo rm -rf *

re: kill all

.PHONY: build up down kill re ps images