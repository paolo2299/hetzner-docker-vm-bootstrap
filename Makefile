LOCAL_UID := $(shell id -u)
LOCAL_GID := $(shell id -g)
HOST_SSH_DIR ?= $(CURDIR)
SSH_USER ?= deploy
TOOLS_COMPOSE := LOCAL_UID=$(LOCAL_UID) LOCAL_GID=$(LOCAL_GID) HOST_SSH_DIR=$(HOST_SSH_DIR) docker compose -f docker-compose.tools.yml
TERRAFORM := $(TOOLS_COMPOSE) run --rm terraform

.PHONY: terraform-init terraform-plan terraform-apply terraform-destroy terraform-output terraform-fmt terraform-validate ip ip6 ssh bootstrap-check

terraform-init:
	$(TERRAFORM) init $(ARGS)

terraform-plan:
	$(TERRAFORM) plan $(ARGS)

terraform-apply:
	$(TERRAFORM) apply $(ARGS)

terraform-destroy:
	$(TERRAFORM) destroy $(ARGS)

terraform-output:
	$(TERRAFORM) output $(ARGS)

terraform-fmt:
	$(TERRAFORM) fmt -recursive $(ARGS)

terraform-validate:
	$(TERRAFORM) validate $(ARGS)

ip:
	$(TERRAFORM) output -raw server_ipv4

ip6:
	$(TERRAFORM) output -raw server_ipv6

ssh:
	ssh $(SSH_ARGS) $(SSH_USER)@$$( $(TERRAFORM) output -raw server_ipv4 )

bootstrap-check:
	./ops/bootstrap-check.sh
