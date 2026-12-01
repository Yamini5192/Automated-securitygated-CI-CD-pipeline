Warning: truncated output (original token count: 1119)
Total output lines: 59

# Automated security-gated CI/CD pipeline

A free, GitHub-hosted Actions example that gates a demo deployment on Terraform, container, and Kubernetes security scans. It uses tfsec, Checkov, Trivy, and Kubescape; it needs no paid scanner account or cloud credentials. GitHub-hosted runner usage is subject to GitHub's current plan limits.

## Gates

| Stage | Tool | Blocking policy |
| --- | --- | --- |
| Terraform | tfsec, Checkov, Trivy | tfsec blocks HIGH/CRITICAL findings. Checkov blocks public S3 ACLs (`CKV_AWS_20`) and public SSH ingress (`CKV_AWS_24`). Trivy also blocks HIGH/CRITICAL findings. |
| Container | Trivy | HIGH or CRITICAL Dockerfile misconfigurations and fixed HIGH or CRITICAL OS/library CVEs fail the job. |
| Kubernetes YAML | Kubescape | The NSA-CISA framework must reach 100% compliance. |
| Deployment | kind + kubectl | Runs only after all three scan jobs pass; deploys to a disposable cluster. |

The container uses a multi-stage build and a `scratch` runtime with a non-root user. The Kubernetes workload disables token mounting, drops Linux capabilities, uses a read-only filesystem and RuntimeDefault seccomp, sets resource bounds and health probes, and applies a default-deny network policy. On `main`, Terraform blocks public S3 access and encrypts the artifact bucket with a rotated customer-managed KMS key.

## Before/after branch comparison

The `security-baseline` branch intentionally contains insecure examples. Compare it with `main`:

```powershell
git diff --stat security-baseline..main
git diff security-baseline..main -- infra/te…319 tokens truncated…efore running either script. The deployment script builds the app image, creates a local `security-gated-demo` kind cluster if needed, loads the image, applies the secure manifests, and waits for rollout. It then forwards localhost port 8080.

To remove the local cluster:

```powershell
kind delete cluster --name security-gated-demo
```

## GitHub setup

1. Push this repository to GitHub.
2. Set `main` as the default branch and protect it with a required status check for `Security-gated CI/CD / Terraform security (Checkov)`, `... / Kubernetes manifest security (Kubescape)`, and `... / Build and scan container (Trivy)`.
3. Require pull requests and disable direct pushes to `main` if you want branch protection to enforce the gates.

The workflow grants read-only repository permissions and needs no secrets. The final kind job demonstrates a gated deployment in an ephemeral cluster; replace that job with your target deployment only after choosing an environment and credentials policy.

## Scope and limitations

This is a demonstration pipeline, not a cloud deployment. The Terraform is static IaC and does not provision resources. The 100% Kubescape threshold is deliberately strict and may need adjustment for a real application after reviewing controls and documented exceptions. Trivy ignores vulnerabilities without a published fix; remove `ignore-unfixed` if your policy should block on those too. tfsec remains available, but upstream has moved active development to Trivy. Pin third-party Actions to verified commit SHAs for production supply-chain hardening.

