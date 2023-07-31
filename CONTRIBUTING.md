# Contributing Guide

## Getting Started

### Prerequisites

- Kubernetes 1.27+
- kubectl configured
- ArgoCD CLI installed
- Git
- (Optional) yamllint, kustomize CLI

### Setting Up Local Environment

1. Clone the repository:
```bash
git clone https://github.com/milanmaximo/multi-env-k8s-gitops.git
cd multi-env-k8s-gitops
```

2. Install ArgoCD:
```bash
make install
```

3. Deploy applications:
```bash
make deploy-root
```

## Development Workflow

### 1. Create a Branch

```bash
git checkout -b feature/my-feature
```

### 2. Make Changes

- Add new applications to `apps/`
- Create environment overlays in `environments/`
- Update ArgoCD applications in `argocd/`

### 3. Validate Locally

```bash
# Validate YAML
make validate

# Test Kustomize builds
make test

# Dry-run kubectl apply
make dry-run
```

### 4. Commit Changes

Follow conventional commits:

```
feat: add postgres application
fix: correct nginx service port
docs: update deployment guide
refactor: reorganize environment structure
```

### 5. Push and Create PR

```bash
git push origin feature/my-feature
```

Then create a pull request on GitHub.

## Adding New Applications

### 1. Create Base Application

```bash
mkdir -p apps/myapp
cd apps/myapp
```

Create manifests:
- `deployment.yaml`
- `service.yaml`
- `kustomization.yaml`

### 2. Add to Environments

Update `environments/*/kustomization.yaml`:

```yaml
resources:
  - ../../apps/myapp
```

### 3. Test Locally

```bash
kubectl kustomize environments/dev
kubectl kustomize environments/staging
kubectl kustomize environments/prod
```

### 4. Commit and Push

```bash
git add apps/myapp environments/
git commit -m "feat: add myapp application"
git push
```

## Modifying Environments

### Dev Environment

For quick iterations:
- Single replica
- Minimal resources
- Auto-sync with self-heal

### Staging Environment

For pre-production testing:
- Multiple replicas
- Moderate resources
- Auto-sync without self-heal

### Production Environment

Requires manual approval:
- High availability
- Production resources
- Manual sync only

## Code Review Guidelines

### Reviewers Check For

- [ ] YAML syntax is valid
- [ ] Kustomize builds successfully
- [ ] Resource limits are defined
- [ ] Labels are consistent
- [ ] Documentation is updated
- [ ] No sensitive data in commits
- [ ] Follows best practices

### Required Approvals

- 1 approval from maintainer
- All CI checks passing

## Testing

### Local Testing

```bash
# Run all validations
make validate test dry-run
```

### CI Pipeline

GitLab CI automatically runs:
1. YAML validation (yamllint)
2. ArgoCD manifest validation
3. Kustomize build tests
4. kubectl dry-run validation

## Documentation

When making changes:

1. Update relevant docs in `docs/`
2. Update README if adding features
3. Add examples in `examples/` if applicable
4. Update this guide for new workflows

## Release Process

### Version Tagging

```bash
git tag -a v1.0.0 -m "Release v1.0.0"
git push origin v1.0.0
```

### Changelog

Update `CHANGELOG.md` with:
- New features
- Bug fixes
- Breaking changes
- Migration notes

## Coding Standards

### YAML Style

- 2 spaces for indentation
- Max line length: 120 characters
- Use `---` to separate documents
- Add comments for complex logic

### Kustomize

- Use patches instead of duplication
- Apply common labels consistently
- Prefix resources by environment
- Document patches with comments

### Commit Messages

Format:
```
<type>(<scope>): <subject>

<body>

<footer>
```

Types:
- `feat`: New feature
- `fix`: Bug fix
- `docs`: Documentation
- `refactor`: Code refactoring
- `test`: Tests
- `chore`: Maintenance

## Reporting Issues

### Bug Reports

Include:
- ArgoCD version
- Kubernetes version
- Application name
- Steps to reproduce
- Expected vs actual behavior
- Logs and error messages

### Feature Requests

Describe:
- Use case
- Proposed solution
- Alternatives considered
- Impact on existing setups

## Community

### Communication

- GitHub Issues: Bug reports and features
- Pull Requests: Code contributions
- Discussions: Questions and ideas

### Code of Conduct

- Be respectful and professional
- Help newcomers
- Focus on constructive feedback
- Follow project guidelines

## License

By contributing, you agree that your contributions will be licensed under the MIT License.
