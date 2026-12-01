# Branch validation record

Date: 2026-12-01  
Environment: Windows workspace; local scanner databases were cached or used embedded defaults because remote scanner services were unreachable.  
Hosted GitHub Actions evidence (2026-12-01):

- `main` commit `9872b133e969a7117243ecb3c7aa53d5aa564717`: [run passed](https://github.com/Yamini5192/Automated-securitygated-CI-CD-pipeline/actions/runs/46598550463). tfsec, Checkov, Kubescape, and Trivy all passed; the image CVE scan passed; kind cluster creation, image load, manifest apply, and rollout all passed.
- `security-baseline` commit `fdfbc8562119ac5d31b720798f1890ca82e28b5a`: [run failed as expected](https://github.com/Yamini5192/Automated-securitygated-CI-CD-pipeline/actions/runs/46598600730). tfsec found 2 CRITICAL and 8 HIGH findings and exited 1; Trivy Terraform and Kubescape also failed. Later checks and deployment were skipped.

The earlier baseline run exposed a bug in `aquasecurity/tfsec-action@v1.0.0`: its entrypoint treated the nonempty string `soft_fail: false` as true and passed `--soft-fail`. It also looked up the version through an unset input, so the requested tfsec version was not installed. The workflow now runs the pinned official tfsec container directly, preserving tfsec's nonzero exit status as a blocking gate; the hosted runs above validate both the pass and fail paths.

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

## Limits of local scanner evidence

- The CLI results in the table below are local. Hosted workflow outcomes are recorded above.
- Trivy could not download its checks bundle and reported that it fell back to embedded checks. Kubescape used its cached policies and bundled defaults for unavailable policy inputs. Hosted results may differ as scanner data changes.
- The Docker Desktop Linux engine was inaccessible. The built-image vulnerability scan and kind deployment were not run locally.
- Kubescape's hosted 100% threshold passed on `main`; its baseline run failed the threshold.

## Reproduce the local policy comparisons

Run from the repository root on each branch. Install Checkov, tfsec, Trivy, and Kubescape first.

```powershell
python -c 'from checkov.main import Checkov; import sys; sys.exit(Checkov().run())' --directory infra/terraform --framework terraform --quiet --check CKV_AWS_20,CKV_AWS_24
tfsec infra/terraform --no-color --minimum-severity HIGH
trivy config --severity HIGH,CRITICAL --exit-code 1 infra/terraform
trivy config --severity HIGH,CRITICAL --exit-code 1 Dockerfile
kubescape scan framework nsa k8s --compliance-threshold 100
```

## Hosted run links

The secure `main` run passed end to end, and the intentionally insecure baseline failed tfsec and the other applicable security gates. See the hosted run records above.

