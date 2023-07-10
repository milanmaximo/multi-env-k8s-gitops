# Monitoring and Observability

## ArgoCD Metrics

ArgoCD exposes Prometheus metrics for monitoring application health and sync status.

### Metrics Endpoints

- **argocd-server**: `http://argocd-server:8083/metrics`
- **argocd-repo-server**: `http://argocd-repo-server:8084/metrics`
- **argocd-application-controller**: `http://argocd-application-controller:8082/metrics`

### Key Metrics

```
# Application sync status
argocd_app_info{sync_status="Synced|OutOfSync"}

# Application health status
argocd_app_health_status{health_status="Healthy|Degraded"}

# Reconciliation performance
argocd_app_reconcile_duration_seconds

# Repository access
argocd_git_request_duration_seconds
```

### ServiceMonitor Example

```yaml
apiVersion: monitoring.coreos.com/v1
kind: ServiceMonitor
metadata:
  name: argocd-metrics
  namespace: argocd
spec:
  selector:
    matchLabels:
      app.kubernetes.io/name: argocd-server
  endpoints:
    - port: metrics
      interval: 30s
```

## Grafana Dashboards

### Recommended Dashboards

1. **ArgoCD Overview** (ID: 14584)
   - Application sync status
   - Health status overview
   - Sync operation statistics

2. **ArgoCD Performance** (ID: 19993)
   - Reconciliation performance
   - Git repository metrics
   - API request latency

## Alerting Rules

### Critical Alerts

```yaml
apiVersion: monitoring.coreos.com/v1
kind: PrometheusRule
metadata:
  name: argocd-alerts
  namespace: argocd
spec:
  groups:
    - name: argocd
      interval: 30s
      rules:
        - alert: ApplicationOutOfSync
          expr: argocd_app_info{sync_status="OutOfSync"} == 1
          for: 10m
          labels:
            severity: warning
          annotations:
            summary: "Application {{ $labels.name }} is out of sync"
            description: "Application has been out of sync for more than 10 minutes"

        - alert: ApplicationDegraded
          expr: argocd_app_health_status{health_status="Degraded"} == 1
          for: 5m
          labels:
            severity: critical
          annotations:
            summary: "Application {{ $labels.name }} is degraded"
            description: "Application health is degraded"

        - alert: SyncOperationFailed
          expr: argocd_app_sync_total{phase="Failed"} > 0
          for: 5m
          labels:
            severity: critical
          annotations:
            summary: "Sync failed for {{ $labels.name }}"
            description: "Application sync operation failed"
```

## Logging

### ArgoCD Logs

View logs from different components:

```bash
# Application controller logs
kubectl logs -n argocd -l app.kubernetes.io/name=argocd-application-controller

# Server logs
kubectl logs -n argocd -l app.kubernetes.io/name=argocd-server

# Repo server logs
kubectl logs -n argocd -l app.kubernetes.io/name=argocd-repo-server
```

### Log Aggregation with Loki

```yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: promtail-config
data:
  promtail.yaml: |
    server:
      http_listen_port: 9080

    positions:
      filename: /tmp/positions.yaml

    clients:
      - url: http://loki:3100/loki/api/v1/push

    scrape_configs:
      - job_name: argocd
        kubernetes_sd_configs:
          - role: pod
            namespaces:
              names:
                - argocd
        relabel_configs:
          - source_labels: [__meta_kubernetes_pod_label_app_kubernetes_io_name]
            target_label: component
```

## Application Health Checks

### Custom Health Checks

ArgoCD supports custom health assessments:

```yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: argocd-cm
  namespace: argocd
data:
  resource.customizations: |
    argoproj.io/Application:
      health.lua: |
        hs = {}
        hs.status = "Progressing"
        hs.message = ""
        if obj.status ~= nil then
          if obj.status.health ~= nil then
            hs.status = obj.status.health.status
            if obj.status.health.message ~= nil then
              hs.message = obj.status.health.message
            end
          end
        end
        return hs
```

## Notifications

### Slack Integration

Configure ArgoCD notifications for Slack:

```yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: argocd-notifications-cm
  namespace: argocd
data:
  service.slack: |
    token: $slack-token

  template.app-deployed: |
    message: |
      Application {{.app.metadata.name}} is now running new version.
    slack:
      attachments: |
        [{
          "title": "{{ .app.metadata.name}}",
          "color": "good"
        }]

  trigger.on-deployed: |
    - when: app.status.operationState.phase in ['Succeeded']
      send: [app-deployed]
```

### Email Notifications

```yaml
service.email: |
  host: smtp.gmail.com
  port: 587
  from: argocd@example.com

template.app-sync-failed: |
  email:
    subject: Sync failed for {{.app.metadata.name}}
  message: |
    Application {{.app.metadata.name}} sync failed.
    Sync status: {{.app.status.sync.status}}

trigger.on-sync-failed: |
  - when: app.status.operationState.phase in ['Failed', 'Error']
    send: [app-sync-failed]
```

## Dashboard Access

Monitor GitOps operations through ArgoCD UI:

```bash
kubectl port-forward svc/argocd-server -n argocd 8080:443
```

Access at: https://localhost:8080

## Best Practices

1. **Monitor sync frequency** - Track how often applications sync
2. **Alert on failures** - Get notified immediately on sync failures
3. **Track reconciliation time** - Monitor performance
4. **Log aggregation** - Centralize logs for troubleshooting
5. **Health checks** - Define custom health for complex applications
6. **Notifications** - Configure alerts for critical events
