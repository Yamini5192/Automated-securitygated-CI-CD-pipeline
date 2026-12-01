# Branch validation record

Date: 2026-12-01  
Environment: Windows workspace; local scanner databases were cached or used embedded defaults because remote scanner services were unreachable.  
GitHub Actions run links: pending push to the new remote; no hosted runs have completed yet.

## Revisions scanned

| Branch | Commit | Purpose |
| --- | --- | --- |
| `security-baseline` | `ec80515` | Intentionally insecure Terraform, Dockerfile, and Kubernetes workload. |
| `main` | `473eac0` | Hardened sample and current scan workflow. |

## Results

| Scan | `security-baseline` | `main` |
| --- | --- | --- |
| Checkov 3.4.12, `CKV_AWS_20,CKV_AWS_24` | **Fail**, exit 1: 2 failed (public S3 ACL and open SSH ingress), 1 passed. | **Pass**, exit 0: 0 failed, 1 passed. |
| tfsec 1.28.10, minimum severity HIGH | **Fail**, exit 1: 2 CRITICAL and 8 HIGH findings, including public ingress/egress and public S3 ACL. | **Pass**, exit 0: 0 HIGH/CRITICAL; 2 MEDIUM findings are below the configured blocking threshold. |
| Trivy 0.74.0, Terraform HIGH/CRITICAL misconfigurations | **Fail**, exit 1: 9 findings (8 HIGH, 1 CRITICAL), including public S3 access, unrestricted security group traffic, and non-CMK encryption. | **Pass**, exit 0: 0 findings. |
| Trivy 0.74.0, Dockerfile HIGH/CRITICAL misconfigurations | **Fail**, exit 1: 1 HIGH finding (`DS-0002`, final `USER` is root). | **Pass**, exit 0: 0 findings. |
| Kubescape 4.0.14, NSA framework, 100% threshold | **Fail**, exit 1: 12/20 controls passed, 8 failed, 60% compliance. | **Pass**, exit 0: 20/20 controls passed, 100% compliance. |

The Terraform Checkov gate is intentionally limited to the two named checks; tfsec and Trivy provide broader HIGH/CRITICAL misconfiguration gates. Aqua has moved tfsec's active engineering to Trivy, which contains its Terraform scanning engine; see the [tfsec project notice](https://github.com/aquasecurity/tfsec) and [migration guide](https://github.com/aquasecurity/tfsec/blob/master/tfsec-to-trivy-migration-guide.md).

## Limits of this evidence

- These results were produced by local CLIs, not by the GitHub Actions workflow. The hosted workflow still needs to run after both branches are pushed.
- Trivy could not download its checks bundle and reported that it fell back to embedded checks. Kubescape used its cached policies and bundled defaults for unavailable policy inputs. Hosted results may differ as scanner data changes.
- The Docker Desktop Linux engine was inaccessible. The built-image vulnerability scan and kind deployment were not run locally.
- Kubescape's 100% threshold passed with the cached local NSA controls; the hosted run must confirm the current policy bundle also passes.

## Reproduce the local policy comparisons

Run from the repository root on each branch. Install Checkov, tfsec, Trivy, and Kubescape first.

```powershell
python -c 'from checkov.main import Checkov; import sys; sys.exit(Checkov().run())' --directory infra/terraform --framework terraform --quiet --check CKV_AWS_20,CKV_AWS_24
tfsec infra/terraform --no-color --minimum-severity HIGH
trivy config --severity HIGH,CRITICAL --exit-code 1 infra/terraform
trivy config --severity HIGH,CRITICAL --exit-code 1 Dockerfile
kubescape scan framework nsa k8s --compliance-threshold 100
```

## Add hosted run links after pushing

Push both branches, open each Actions run, and verify the secure `main` scan jobs pass while `security-baseline` fails before deployment. Replace this line with the two run URLs:

- `security-baseline`: pending push
- `main`: pending push
