SHELL := /bin/bash
TF    := terraform -chdir=terraform

# Looked up lazily from Terraform outputs so nothing account-specific is committed.
PROFILE = $(shell $(TF) output -raw aws_profile)
REGION  = $(shell $(TF) output -raw aws_region)
ID      = $(shell $(TF) output -raw instance_id)
PARAM   = $(shell $(TF) output -raw password_parameter)
AWS     = aws --profile $(PROFILE) --region $(REGION)
LOCAL_PORT ?= 1521

.PHONY: help up down start stop status connect password fmt validate lint

help:
	@echo "Targets: up down start stop status connect password fmt validate lint"

up: ## init (with backend.hcl) + apply
	$(TF) init -backend-config=backend.hcl
	$(TF) apply

down: ## destroy everything (DB data is lost)
	$(TF) destroy

start: ## start the stopped instance (container auto-restarts)
	$(AWS) ec2 start-instances --instance-ids $(ID) --output text --query 'StartingInstances[0].CurrentState.Name'
	$(AWS) ec2 wait instance-running --instance-ids $(ID)
	@echo "Running. Give the DB ~1-2 min, then: make connect"

stop: ## stop the instance (compute billing stops; EBS keeps billing)
	$(AWS) ec2 stop-instances --instance-ids $(ID) --output text --query 'StoppingInstances[0].CurrentState.Name'

status: ## instance state + SSM agent reachability
	@$(AWS) ec2 describe-instances --instance-ids $(ID) \
	  --query 'Reservations[0].Instances[0].State.Name' --output text
	@$(AWS) ssm describe-instance-information \
	  --filters Key=InstanceIds,Values=$(ID) \
	  --query 'InstanceInformationList[0].PingStatus' --output text 2>/dev/null || true

connect: ## SSM port-forward localhost:$(LOCAL_PORT) -> instance:1521 (Ctrl-C to close)
	@echo "Connect to localhost:$(LOCAL_PORT)/FREEPDB1 (user: system). Password: make password"
	$(AWS) ssm start-session --target $(ID) \
	  --document-name AWS-StartPortForwardingSession \
	  --parameters '{"portNumber":["1521"],"localPortNumber":["$(LOCAL_PORT)"]}'

password: ## print DB password from SSM
	@$(AWS) ssm get-parameter --name $(PARAM) --with-decryption \
	  --query Parameter.Value --output text

fmt:
	terraform fmt -recursive

validate:
	terraform -chdir=bootstrap init -backend=false -input=false >/dev/null
	terraform -chdir=bootstrap validate
	$(TF) init -backend=false -input=false >/dev/null
	$(TF) validate

lint:
	tflint --init --config $(CURDIR)/.tflint.hcl
	tflint --chdir=bootstrap --config $(CURDIR)/.tflint.hcl
	tflint --chdir=terraform --config $(CURDIR)/.tflint.hcl
