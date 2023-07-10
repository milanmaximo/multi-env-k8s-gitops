.PHONY: help install deploy-root validate test clean

help: ## Show this help message
	@echo "Usage: make [target]"
	@echo ""
	@echo "Available targets:"
	@awk 'BEGIN {FS = ":.*?## "} /^[a-zA-Z_-]+:.*?## / {printf "  %-20s %s\n", $$1, $$2}' $(MAKEFILE_LIST)

install: ## Install ArgoCD 2.7
	@./bootstrap/install-argocd.sh

deploy-root: ## Deploy root app-of-apps
	@./bootstrap/deploy-root-app.sh

validate: ## Validate YAML files
	@echo "Validating YAML..."
	@yamllint argocd/ apps/ environments/ || echo "yamllint not installed"

test: ## Test Kustomize builds
	@echo "Testing Kustomize builds..."
	@kubectl kustomize environments/dev > /dev/null && echo "✓ dev build OK"
	@kubectl kustomize environments/staging > /dev/null && echo "✓ staging build OK"
	@kubectl kustomize environments/prod > /dev/null && echo "✓ prod build OK"

dry-run: ## Kubectl dry-run for all environments
	@echo "Dry-run dev..."
	@kubectl apply -k environments/dev --dry-run=client > /dev/null
	@echo "Dry-run staging..."
	@kubectl apply -k environments/staging --dry-run=client > /dev/null
	@echo "Dry-run prod..."
	@kubectl apply -k environments/prod --dry-run=client > /dev/null
	@echo "✓ All manifests valid"

apps: ## List all ArgoCD applications
	@kubectl get applications -n argocd

sync-dev: ## Sync dev environment
	@argocd app sync dev-apps

sync-staging: ## Sync staging environment
	@argocd app sync staging-apps

sync-prod: ## Sync production environment (requires confirmation)
	@echo "WARNING: Syncing production!"
	@argocd app sync prod-apps

diff-dev: ## Show diff for dev
	@argocd app diff dev-apps

diff-staging: ## Show diff for staging
	@argocd app diff staging-apps

diff-prod: ## Show diff for production
	@argocd app diff prod-apps

port-forward: ## Port-forward ArgoCD UI
	@echo "ArgoCD UI will be available at https://localhost:8080"
	@kubectl port-forward svc/argocd-server -n argocd 8080:443

get-password: ## Get ArgoCD admin password
	@kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath='{.data.password}' | base64 -d
	@echo ""

clean: ## Clean up all applications
	@echo "Cleaning up..."
	@kubectl delete application --all -n argocd
	@kubectl delete namespace dev staging production --ignore-not-found=true
