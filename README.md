# Multi-Environment Kubernetes GitOps

GitOps repository for managing multiple Kubernetes environments using ArgoCD.

## Architecture

- **App-of-Apps Pattern**: Root application managing all child applications
- **Multi-Environment**: Separate configurations for dev, staging, and production
- **ArgoCD 2.7**: Automated deployment and synchronization
- **Sealed Secrets**: Encrypted secrets in Git

## Environments

- **dev**: Development environment for testing
- **staging**: Pre-production environment
- **prod**: Production environment

## Requirements

- Kubernetes 1.27+
- ArgoCD 2.7+
- Sealed Secrets Controller

## Structure

```
.
├── argocd/           # ArgoCD application definitions
├── apps/             # Application manifests
├── environments/     # Environment-specific configurations
└── bootstrap/        # Initial setup scripts
```

## License

MIT
