# GitOps Best Practices

## Repository Structure

### Separate Concerns

- **apps/**: Base application manifests (environment-agnostic)
- **environments/**: Environment-specific overlays
- **argocd/**: ArgoCD application and project definitions

### Single Responsibility

Each application should have its own directory with:
- Deployment manifest
- Service definition
- ConfigMap/Secret templates
- Kustomization file

## Git Workflow

### Branch Strategy

```
main
├── feature/new-app
├── hotfix/production-issue
└── release/v1.0.0
```

- **main**: Production-ready code
- **feature/**: New features and applications
- **hotfix/**: Urgent production fixes
- **release/**: Release branches for staging

### Commit Messages

Use conventional commits:

```
feat: add redis application to all environments
fix: correct nginx configmap volume mount
docs: update deployment guide
chore: bump image versions
```

### Pull Request Flow

1. Create feature branch
2. Make changes
3. Run validation locally (`make validate`)
4. Create pull request
5. GitLab CI validates automatically
6. Merge to main after approval

## Application Management

### Resource Limits

Always define resource limits:

```yaml
resources:
  requests:
    cpu: 100m
    memory: 128Mi
  limits:
    cpu: 200m
    memory: 256Mi
```

### Health Checks

Include liveness and readiness probes:

```yaml
livenessProbe:
  httpGet:
    path: /health
    port: 8080
  initialDelaySeconds: 30
  periodSeconds: 10

readinessProbe:
  httpGet:
    path: /ready
    port: 8080
  initialDelaySeconds: 5
  periodSeconds: 5
```

### Labels and Annotations

Use consistent labeling:

```yaml
metadata:
  labels:
    app: myapp
    environment: production
    managed-by: argocd
    version: v1.0.0
```

## Environment Configuration

### Dev Environment

- Single replica
- Minimal resources
- Auto-sync with self-heal
- Use for testing changes

### Staging Environment

- Multiple replicas
- Moderate resources
- Auto-sync without self-heal
- Pre-production testing

### Production Environment

- High availability (3+ replicas)
- Production resources
- Manual sync approval
- Pod anti-affinity rules
- No self-heal

## Sync Policies

### When to Use Auto-Sync

✅ **Use auto-sync for:**
- Development environments
- Non-critical applications
- Configuration changes

❌ **Avoid auto-sync for:**
- Production environments
- Database migrations
- Breaking changes

### Prune Settings

**Enable prune (prune: true):**
- Development environments
- When resources should be removed automatically

**Disable prune (prune: false):**
- Production environments
- When manual review is required

## Secrets Management

### Never Commit Plain Secrets

❌ Bad:
```yaml
apiVersion: v1
kind: Secret
data:
  password: cGFzc3dvcmQ=  # base64 is NOT encryption
```

✅ Good:
- Use Sealed Secrets
- Use External Secrets Operator
- Use Vault
- Use SOPS

### Sealed Secrets Example

```bash
# Create sealed secret
kubeseal --format yaml < secret.yaml > sealed-secret.yaml

# Commit sealed-secret.yaml to Git
git add sealed-secret.yaml
```

## Kustomize Best Practices

### Use Patches Instead of Duplicating

❌ Bad: Duplicate entire files per environment

✅ Good: Use patches for differences

```yaml
patches:
  - patch: |-
      - op: replace
        path: /spec/replicas
        value: 3
    target:
      kind: Deployment
```

### Common Labels

Apply labels to all resources:

```yaml
commonLabels:
  environment: production
  managed-by: argocd
```

## Rollback Strategy

### Track Deployments

ArgoCD maintains history automatically:

```bash
# View history
argocd app history prod-apps

# Rollback
argocd app rollback prod-apps 5
```

### Git Revert

For critical issues:

```bash
git revert <commit-hash>
git push
```

ArgoCD will automatically sync the reverted state.

## Testing

### Pre-Commit Validation

Run locally before committing:

```bash
make validate  # YAML validation
make test      # Kustomize build
make dry-run   # kubectl dry-run
```

### GitLab CI

Automated validation on every commit:
- YAML linting
- Kustomize build tests
- Manifest validation

## Monitoring

### Health Status

Monitor application health:
- Healthy: All resources OK
- Progressing: Deployment in progress
- Degraded: Some resources failing
- Suspended: Application paused

### Sync Status

Track sync state:
- Synced: Cluster matches Git
- OutOfSync: Changes detected
- Unknown: Status unclear

### Alerts

Set up alerts for:
- Sync failures
- Degraded applications
- Out of sync > 10 minutes
- Failed health checks

## Performance

### Reduce Sync Frequency

For large deployments:

```yaml
spec:
  syncPolicy:
    syncOptions:
      - PruneLast=true
```

### Optimize Git Polling

Default: 3 minutes

Adjust in argocd-cm:

```yaml
timeout.reconciliation: 180s
```

## Security

### RBAC

Implement least privilege:

```yaml
apiVersion: rbac.authorization.k8s.io/v1
kind: Role
metadata:
  name: developer
rules:
  - apiGroups: [""]
    resources: ["pods", "services"]
    verbs: ["get", "list"]
```

### Network Policies

Restrict traffic between applications:

```yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: allow-nginx
spec:
  podSelector:
    matchLabels:
      app: nginx
  ingress:
    - from:
        - podSelector:
            matchLabels:
              app: frontend
```

## Troubleshooting

### Application Won't Sync

1. Check Git repository access
2. Verify Kustomize builds locally
3. Review ArgoCD logs
4. Check sync policies

### Resources Not Applying

1. Verify RBAC permissions
2. Check resource quotas
3. Review namespace limits
4. Validate manifests

### Out of Sync After Manual Changes

1. Enable self-heal for auto-revert
2. Or: Sync from UI/CLI manually
3. Best: Avoid manual changes

## Migration Strategy

### Moving to GitOps

1. **Inventory**: Document existing deployments
2. **Convert**: Transform to GitOps structure
3. **Test**: Deploy to dev environment
4. **Validate**: Ensure everything works
5. **Migrate**: Move staging, then production
6. **Monitor**: Watch for issues

### Progressive Rollout

Start with non-critical applications:
1. Internal tools
2. Development environments
3. Staging environments
4. Production (one app at a time)
