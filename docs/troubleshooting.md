# Troubleshooting Guide

## Common Issues

### Application Stuck in "Progressing" State

**Symptoms**: Application shows "Progressing" status indefinitely

**Possible Causes**:
1. Deployment waiting for pods to become ready
2. Image pull errors
3. Resource constraints (CPU/memory)
4. Missing dependencies

**Solutions**:

```bash
# Check application status
argocd app get dev-apps

# Check pods
kubectl get pods -n dev

# Describe failing pod
kubectl describe pod <pod-name> -n dev

# Check events
kubectl get events -n dev --sort-by='.lastTimestamp'

# View logs
kubectl logs <pod-name> -n dev
```

### Application Out of Sync

**Symptoms**: Sync status shows "OutOfSync"

**Possible Causes**:
1. Manual changes made to cluster
2. Drift detection enabled
3. External controller modifying resources
4. Sync policy disabled

**Solutions**:

```bash
# View what's different
argocd app diff dev-apps

# Force sync
argocd app sync dev-apps --force

# Enable auto-sync
argocd app set dev-apps --sync-policy automated
```

### Sync Operation Failed

**Symptoms**: Red "Failed" status, sync operation errors

**Possible Causes**:
1. Invalid YAML syntax
2. Missing RBAC permissions
3. Resource quota exceeded
4. Validation webhook rejection

**Solutions**:

```bash
# View sync operation logs
argocd app get dev-apps --show-operation

# Check ArgoCD logs
kubectl logs -n argocd -l app.kubernetes.io/name=argocd-application-controller

# Validate manifests locally
kubectl apply -k environments/dev --dry-run=client

# Check RBAC
kubectl auth can-i create deployment --as=system:serviceaccount:argocd:argocd-application-controller -n dev
```

### Kustomize Build Errors

**Symptoms**: "failed to build kustomize app" error

**Possible Causes**:
1. Invalid kustomization.yaml
2. Missing base resources
3. Patch target not found
4. Circular dependencies

**Solutions**:

```bash
# Test build locally
kubectl kustomize environments/dev

# Check kustomization syntax
yamllint environments/dev/kustomization.yaml

# Validate base exists
ls -la apps/guestbook/

# Debug verbose output
kustomize build environments/dev --enable-alpha-plugins
```

### Git Repository Access Issues

**Symptoms**: "Unable to connect to repository" error

**Possible Causes**:
1. Incorrect repository URL
2. Authentication failure
3. Network connectivity
4. Repository deleted/moved

**Solutions**:

```bash
# Test Git access from ArgoCD pod
kubectl exec -n argocd -it <argocd-repo-server-pod> -- \
  git ls-remote https://github.com/milanmaximo/multi-env-k8s-gitops.git

# Check repository credentials
kubectl get secret -n argocd <repo-secret>

# Re-add repository
argocd repo add https://github.com/milanmaximo/multi-env-k8s-gitops.git

# Check network policies
kubectl get networkpolicy -n argocd
```

### Resource Not Appearing in Cluster

**Symptoms**: ArgoCD shows "Synced" but resource doesn't exist

**Possible Causes**:
1. Wrong namespace
2. Resource filtered by prune
3. RBAC preventing creation
4. Cluster resource limits

**Solutions**:

```bash
# Check if resource was created
kubectl get all -n dev

# Check ArgoCD resource tracking
argocd app resources dev-apps

# Verify namespace
kubectl get ns dev

# Check resource quota
kubectl describe resourcequota -n dev
```

### Self-Heal Not Working

**Symptoms**: Manual changes persist despite self-heal enabled

**Possible Causes**:
1. Self-heal disabled
2. Sync interval too long
3. Application paused
4. Resource excluded from tracking

**Solutions**:

```bash
# Verify self-heal is enabled
argocd app get dev-apps | grep "Self Heal"

# Check sync policy
kubectl get application dev-apps -n argocd -o yaml | grep -A 10 syncPolicy

# Force reconciliation
argocd app sync dev-apps

# Check ignored differences
argocd app get dev-apps --show-params
```

## ArgoCD Component Issues

### ArgoCD Server Not Responding

```bash
# Check server status
kubectl get pods -n argocd -l app.kubernetes.io/name=argocd-server

# View server logs
kubectl logs -n argocd -l app.kubernetes.io/name=argocd-server --tail=100

# Restart server
kubectl rollout restart deployment argocd-server -n argocd

# Check service
kubectl get svc argocd-server -n argocd
```

### Application Controller Performance Issues

```bash
# Check controller metrics
kubectl top pod -n argocd -l app.kubernetes.io/name=argocd-application-controller

# View controller logs
kubectl logs -n argocd -l app.kubernetes.io/name=argocd-application-controller --tail=100

# Scale controller (if needed)
kubectl scale deployment argocd-application-controller -n argocd --replicas=2

# Check reconciliation settings
kubectl get configmap argocd-cm -n argocd -o yaml | grep timeout
```

### Repo Server Issues

```bash
# Check repo server status
kubectl get pods -n argocd -l app.kubernetes.io/name=argocd-repo-server

# View repo server logs
kubectl logs -n argocd -l app.kubernetes.io/name=argocd-repo-server

# Clear repo cache
kubectl exec -n argocd <argocd-repo-server-pod> -- rm -rf /tmp/_argocd-repo
```

## Debugging Techniques

### Enable Debug Logging

Edit argocd-cm ConfigMap:

```yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: argocd-cm
  namespace: argocd
data:
  application.instanceLabelKey: argocd.argoproj.io/instance
  server.log.level: debug
```

### View Resource History

```bash
# View sync history
argocd app history dev-apps

# View specific revision
argocd app manifests dev-apps --revision 5

# Compare revisions
argocd app diff dev-apps --revision 4 --revision 5
```

### Inspect Application Spec

```bash
# Get full application definition
kubectl get application dev-apps -n argocd -o yaml

# Check sync status details
kubectl get application dev-apps -n argocd -o jsonpath='{.status.sync}'

# View health status
kubectl get application dev-apps -n argocd -o jsonpath='{.status.health}'
```

## Performance Tuning

### Reduce Sync Frequency

```yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: argocd-cm
  namespace: argocd
data:
  timeout.reconciliation: 300s  # Default is 180s
```

### Optimize Git Fetching

```yaml
data:
  timeout.reconciliation: 180s
  repository.credentials: |
    - url: https://github.com
      usernameSecret:
        name: github-creds
        key: username
      passwordSecret:
        name: github-creds
        key: password
```

### Scale Components

```bash
# Scale application controller
kubectl scale deployment argocd-application-controller -n argocd --replicas=2

# Scale repo server
kubectl scale deployment argocd-repo-server -n argocd --replicas=3
```

## Recovery Procedures

### Restore from Git History

```bash
# Find working commit
git log --oneline

# Revert to working state
git revert <bad-commit-hash>
git push

# ArgoCD will automatically sync
```

### Emergency Rollback

```bash
# View history
argocd app history prod-apps

# Rollback to specific revision
argocd app rollback prod-apps <revision-id>

# Verify rollback
argocd app get prod-apps
```

### Full Reset

If everything fails:

```bash
# Delete all applications
kubectl delete applications --all -n argocd

# Re-deploy root app
kubectl apply -f argocd/root-app.yaml

# Wait for sync
watch kubectl get applications -n argocd
```

## Getting Help

### Collect Diagnostic Information

```bash
# ArgoCD version
argocd version

# Cluster info
kubectl cluster-info

# Application status
argocd app get dev-apps

# Recent logs
kubectl logs -n argocd -l app.kubernetes.io/name=argocd-application-controller --tail=500 > controller.log
kubectl logs -n argocd -l app.kubernetes.io/name=argocd-server --tail=500 > server.log
kubectl logs -n argocd -l app.kubernetes.io/name=argocd-repo-server --tail=500 > repo.log
```

### Useful Resources

- ArgoCD Documentation: https://argo-cd.readthedocs.io/
- ArgoCD GitHub Issues: https://github.com/argoproj/argo-cd/issues
- ArgoCD Slack: https://argoproj.github.io/community/join-slack/
