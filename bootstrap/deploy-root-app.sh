#!/bin/bash
# Deploy root app-of-apps to ArgoCD

set -e

echo "Deploying root application..."

# Apply AppProject first
kubectl apply -f argocd/projects/platform.yaml

# Apply root app
kubectl apply -f argocd/root-app.yaml

echo ""
echo "Root application deployed!"
echo ""
echo "Check status:"
echo "  kubectl get applications -n argocd"
echo ""
echo "Watch sync:"
echo "  argocd app sync root-app"
echo "  argocd app get root-app"
