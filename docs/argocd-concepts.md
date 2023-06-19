# ArgoCD Concepts

## App-of-Apps Pattern

The app-of-apps pattern is a method to manage multiple applications as a single unit.

### Structure

```
root-app (parent)
├── dev-apps (child)
│   ├── guestbook
│   └── nginx
├── staging-apps (child)
│   ├── guestbook
│   └── nginx
└── prod-apps (child)
    ├── guestbook
    └── nginx
```

### Benefits

1. **Single Source of Truth**: All applications defined in Git
2. **Centralized Management**: One root app manages all environments
3. **Consistency**: Same application structure across environments
4. **Easy Updates**: Update Git, ArgoCD syncs automatically

## Projects

AppProjects provide logical grouping and RBAC boundaries.

Our `platform` project:
- Defines allowed source repositories
- Specifies permitted destination namespaces
- Controls cluster resource access
- Enables multi-tenancy

## Sync Policies

### Automated Sync
Applications automatically sync when Git changes are detected.

```yaml
syncPolicy:
  automated:
    prune: true      # Delete resources removed from Git
    selfHeal: true   # Revert manual changes in cluster
```

### Manual Sync
Applications require manual approval to sync.

Used for production to prevent accidental deployments.

## Sync Options

### CreateNamespace
Automatically creates target namespace if it doesn't exist.

```yaml
syncOptions:
  - CreateNamespace=true
```

### Prune
When enabled, ArgoCD deletes Kubernetes resources that are no longer defined in Git.

**Use Cases:**
- Dev/Staging: Safe to enable (prune: true)
- Production: Consider carefully (prune: false)

### Self-Heal
When enabled, ArgoCD reverts manual changes made to the cluster back to the Git state.

**Use Cases:**
- Dev: Enable for automatic correction
- Staging: Disable to allow testing
- Production: Disable to prevent unexpected changes

## Health Status

ArgoCD tracks application health:

- **Healthy**: All resources running correctly
- **Progressing**: Resources being created/updated
- **Degraded**: Some resources failing
- **Suspended**: Application paused
- **Missing**: Resources not found in cluster

## Sync Status

- **Synced**: Cluster state matches Git
- **OutOfSync**: Cluster differs from Git
- **Unknown**: Unable to determine status

## Kustomize Integration

ArgoCD natively supports Kustomize overlays:

```yaml
source:
  path: environments/dev  # Points to Kustomization
```

Benefits:
- No Helm required
- Environment-specific patches
- Resource transformations
- Label/annotation management

## Multi-Environment Strategy

### Base Applications
Common application manifests in `apps/` directory.

### Environment Overlays
Environment-specific customizations in `environments/` directory.

| Environment | Replicas | Resources | Auto-Sync | Self-Heal |
|-------------|----------|-----------|-----------|-----------|
| dev | 1 | Minimal | Yes | Yes |
| staging | 2 | Moderate | Yes | No |
| prod | 3 | High | No | No |

### Promotion Flow

```
dev → staging → production
```

1. Changes deployed to dev automatically
2. Once tested, sync to staging
3. After validation, manually sync to production
