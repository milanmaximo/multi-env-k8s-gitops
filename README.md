# Multi-Environment Kubernetes GitOps

Production-ready GitOps repository for managing multiple Kubernetes environments using ArgoCD 2.7 and the app-of-apps pattern.

## Features

- **App-of-Apps Pattern**: Declarative management of all applications from a single root
- **Multi-Environment Support**: dev, staging, and production with different sync policies
- **Kustomize Overlays**: Environment-specific configurations without duplication
- **GitOps Workflow**: Git as the single source of truth
- **Automated Deployments**: Configurable sync policies per environment
- **GitLab CI/CD**: Automated validation and testing

## Architecture

```
root-app (app-of-apps)
├── dev-apps      → environments/dev/    (auto-sync + self-heal)
├── staging-apps  → environments/staging/ (auto-sync only)
└── prod-apps     → environments/prod/    (manual approval)
```

## Applications

| Application | Description | Image |
|-------------|-------------|-------|
| guestbook | Sample web application | heptio/ks-guestbook-demo:0.2 |
| nginx | Web server with custom config | nginx:1.25-alpine |
| redis | Cache and message broker | redis:7.0-alpine |

## Environment Differences

| Aspect | Dev | Staging | Production |
|--------|-----|---------|------------|
| Replicas | 1 | 2 | 3 |
| Resources | Minimal | Moderate | High |
| Auto-Sync | ✅ | ✅ | ❌ |
| Self-Heal | ✅ | ❌ | ❌ |
| Anti-Affinity | ❌ | ❌ | ✅ |

## Quick Start

### 1. Install ArgoCD

```bash
./bootstrap/install-argocd.sh
```

### 2. Deploy Root Application

```bash
./bootstrap/deploy-root-app.sh
```

### 3. Access ArgoCD UI

```bash
kubectl port-forward svc/argocd-server -n argocd 8080:443
```

Visit: https://localhost:8080

## Requirements

- Kubernetes 1.27+
- ArgoCD 2.7+
- kubectl

## Repository Structure

```
.
├── argocd/
│   ├── root-app.yaml           # Root app-of-apps
│   ├── apps/                   # Child applications per environment
│   │   ├── dev.yaml
│   │   ├── staging.yaml
│   │   └── prod.yaml
│   └── projects/
│       └── platform.yaml       # AppProject definition
├── apps/                       # Base application manifests
│   ├── guestbook/
│   ├── nginx/
│   └── redis/
├── environments/               # Kustomize overlays
│   ├── dev/
│   ├── staging/
│   └── prod/
├── bootstrap/                  # Setup scripts
│   ├── install-argocd.sh
│   └── deploy-root-app.sh
└── docs/                       # Documentation
    ├── deployment.md
    └── argocd-concepts.md
```

## Sync Policies

- **Dev**: Automatic sync with self-healing enabled
- **Staging**: Automatic sync, manual intervention possible
- **Production**: Manual approval required for all changes

## GitLab CI Pipeline

- YAML validation with yamllint
- ArgoCD manifest validation
- Kustomize build tests
- kubectl dry-run validation

## Documentation

- [Deployment Guide](docs/deployment.md) - Installation and usage
- [ArgoCD Concepts](docs/argocd-concepts.md) - Architecture and patterns
- [Monitoring Guide](docs/monitoring.md) - Metrics, alerts, and dashboards
- [Best Practices](docs/best-practices.md) - GitOps guidelines
- [Troubleshooting](docs/troubleshooting.md) - Common issues and solutions
- [Contributing](CONTRIBUTING.md) - Development workflow

## GitOps Workflow

1. Make changes to application manifests
2. Commit and push to Git
3. GitLab CI validates changes
4. ArgoCD detects changes automatically
5. Applications sync based on environment policy

## License

MIT
