include .env
export

export PROJECT_ROOT=${shell pwd}


env-up:
	@docker compose up -d task-crm-postgres

env-down:
	@docker compose down task-crm-postgres

env-cleanup:
	@read -p "Очистить все volume окружения? [y/N]: " ans; \
	if [ "$$ans" = "y" ]; then \
	  docker compose down task-crm-postgres && \
	  sudo rm -rf out/pgdata && \
	  echo "Done"; \
	else \
	  echo "Operation canceled" ; \
	fi

migrate-create:
	@if [ -z "$(seq)"]; then \
  		echo "Отсутствует имя файла. Пример: make migrate-create seq=init" ; \
  		exit 1; \
  	fi;
	docker compose run --rm task-crm-migrate \
		create \
		-ext sql \
		-dir /migrations \
		-seq "$(seq)"

migrate-up:
	@make migrate-action action=up

migrate-down:
	@make migrate-action action=down


migrate-action:
	@if [ -z "$(action)"]; then \
      		echo "Missing required argument action. Example: make migrate-action action=up" ; \
      		exit 1; \
    fi;
	@docker compose run --rm task-crm-migrate \
    	-path /migrations \
    	-database postgres://${POSTGRES_USER}:${POSTGRES_PASSWORD}@task-crm-postgres:5432/${POSTGRES_DB}?sslmode=disable \
    	"$(action)"
env-port-forward:
	@docker compose up -d port-forwarder
env-port-close:
	@docker compose down port-forwarder