# Deployment Guide

## Prerequisites

- Kubernetes 1.27+
- kubectl configured
- ArgoCD CLI (optional)

## Installation

### 1. Install ArgoCD

```bash
./bootstrap/install-argocd.sh
```

This will install ArgoCD 2.7.6 in the `argocd` namespace.

### 2. Access ArgoCD UI

Get the admin password:
```bash
kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath='{.data.password}' | base64 -d
```

Port-forward the UI:
```bash
kubectl port-forward svc/argocd-server -n argocd 8080:443
```

Access at: https://localhost:8080
- Username: `admin`
- Password: (from step above)

### 3. Deploy Root Application

```bash
./bootstrap/deploy-root-app.sh
```

This creates the app-of-apps pattern root application.

## Application Structure

The root application automatically deploys:
- **dev-apps**: Development environment applications
- **staging-apps**: Staging environment applications
- **prod-apps**: Production environment applications

Each environment deploys:
- Guestbook application
- NGINX web server

## Sync Policies

| Environment | Auto-Sync | Self-Heal | Manual Approval |
|-------------|-----------|-----------|-----------------|
| dev | ✅ | ✅ | ❌ |
| staging | ✅ | ❌ | ❌ |
| prod | ❌ | ❌ | ✅ |

## Managing Applications

### View all applications
```bash
kubectl get applications -n argocd
```

### Sync an application manually
```bash
argocd app sync dev-apps
```

### View application details
```bash
argocd app get dev-apps
```

### View application diff
```bash
argocd app diff staging-apps
```

## Troubleshooting

### Application not syncing

Check application status:
```bash
kubectl describe application dev-apps -n argocd
```

### View sync status
```bash
argocd app get dev-apps --show-operation
```

### Force refresh
```bash
argocd app sync dev-apps --force
```

### View logs
```bash
kubectl logs -n argocd -l app.kubernetes.io/name=argocd-application-controller
```

## Updating Applications

1. Make changes to manifests in `apps/` or `environments/`
2. Commit and push to Git
3. ArgoCD will automatically detect changes
4. For dev: automatic sync
5. For staging: automatic sync (no self-heal)
6. For prod: manual sync required

## Rollback

ArgoCD maintains history of all deployments:

```bash
# View history
argocd app history dev-apps

# Rollback to previous version
argocd app rollback dev-apps <revision-id>
```
