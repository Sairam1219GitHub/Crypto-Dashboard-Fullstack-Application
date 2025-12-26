.PHONY: help build up down restart logs clean

help: ## Show this help message
	@echo 'Usage: make [target]'
	@echo ''
	@echo 'Available targets:'
	@awk 'BEGIN {FS = ":.*?## "} /^[a-zA-Z_-]+:.*?## / {printf "  %-15s %s\n", $$1, $$2}' $(MAKEFILE_LIST)

build: ## Build Docker images
	docker-compose build

up: ## Start services
	docker-compose up -d

up-build: ## Build and start services
	docker-compose up --build -d

down: ## Stop and remove containers
	docker-compose down

restart: ## Restart services
	docker-compose restart

logs: ## View logs
	docker-compose logs -f

logs-backend: ## View backend logs
	docker-compose logs -f backend

logs-frontend: ## View frontend logs
	docker-compose logs -f frontend

clean: ## Stop, remove containers, and clean up
	docker-compose down -v
	docker system prune -f

ps: ## Show running containers
	docker-compose ps

rebuild: ## Rebuild and restart services
	docker-compose up --build -d --force-recreate

prod: ## Start production configuration
	docker-compose -f docker-compose.prod.yml up --build -d

prod-down: ## Stop production services
	docker-compose -f docker-compose.prod.yml down


