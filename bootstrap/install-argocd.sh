#!/bin/bash
# Install ArgoCD 2.7 on Kubernetes cluster

set -e

ARGOCD_VERSION="v2.7.6"

echo "Installing ArgoCD ${ARGOCD_VERSION}..."

# Create namespace
kubectl create namespace argocd --dry-run=client -o yaml | kubectl apply -f -

# Install ArgoCD
kubectl apply -n argocd -f https://raw.githubusercontent.com/argoproj/argo-cd/${ARGOCD_VERSION}/manifests/install.yaml

echo "Waiting for ArgoCD to be ready..."
kubectl wait --for=condition=available --timeout=300s \
  deployment -n argocd -l app.kubernetes.io/name=argocd-server

echo ""
echo "ArgoCD installed successfully!"
echo ""
echo "Get admin password:"
echo "  kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath='{.data.password}' | base64 -d"
echo ""
echo "Port-forward ArgoCD UI:"
echo "  kubectl port-forward svc/argocd-server -n argocd 8080:443"
echo ""
echo "Access UI at: https://localhost:8080"
echo "Username: admin"
