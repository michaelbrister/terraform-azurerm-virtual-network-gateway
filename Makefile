.DEFAULT_GOAL := check
.PHONY: init fmt validate lint security test test-integration docs docs-check check

init:
	terraform init -backend=false -input=false

fmt:
	terraform fmt -recursive

validate: init
	terraform validate

lint: init
	tflint
	@set -e; for example in examples/*; do if [ -d "$$example" ]; then (cd "$$example" && tflint); fi; done

security:
	trivy config --skip-version-check --skip-check-update --skip-dirs .terraform --severity HIGH,CRITICAL --exit-code 1 .

docs:
	terraform-docs markdown table --lockfile=false --output-file README.md --output-mode inject .

docs-check:
	terraform-docs markdown table --lockfile=false --output-file README.md --output-mode inject --output-check .

test:
	cd test && TERRATEST_OFFLINE=true FLOCI_TEST=false go test -count=1 ./...

test-integration:
	cd test && TERRATEST_OFFLINE=false FLOCI_TEST=false go test -count=1 ./...

check: validate lint docs-check test-integration security
	terraform fmt -check -recursive
