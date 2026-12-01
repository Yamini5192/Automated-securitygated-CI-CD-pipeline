$ErrorActionPreference = 'Stop'

Write-Host 'Terraform: Checkov'
python -c 'from checkov.main import Checkov; import sys; sys.exit(Checkov().run())' --directory infra/terraform --framework terraform --quiet --check CKV_AWS_20,CKV_AWS_24
if ($LASTEXITCODE -ne 0) { throw 'Checkov blocked the build.' }

Write-Host 'Terraform: tfsec HIGH/CRITICAL misconfigurations'
tfsec infra/terraform --no-color --minimum-severity HIGH
if ($LASTEXITCODE -ne 0) { throw 'tfsec blocked the build.' }

Write-Host 'Terraform: Trivy HIGH/CRITICAL misconfiguration scan'
trivy config --severity HIGH,CRITICAL --exit-code 1 infra/terraform
if ($LASTEXITCODE -ne 0) { throw 'Trivy blocked the Terraform.' }

Write-Host 'Kubernetes: Kubescape NSA framework, 100% compliance threshold'
kubescape scan framework nsa k8s --compliance-threshold 100
if ($LASTEXITCODE -ne 0) { throw 'Kubescape blocked the build.' }

Write-Host 'Dockerfile: Trivy HIGH/CRITICAL misconfiguration scan'
trivy config --severity HIGH,CRITICAL --exit-code 1 Dockerfile
if ($LASTEXITCODE -ne 0) { throw 'Trivy blocked the Dockerfile.' }

Write-Host 'Container: build and Trivy HIGH/CRITICAL scan'
docker build --pull -t security-gated-demo:local .
if ($LASTEXITCODE -ne 0) { throw 'Container build failed.' }
trivy image --ignore-unfixed --severity HIGH,CRITICAL --exit-code 1 security-gated-demo:local
if ($LASTEXITCODE -ne 0) { throw 'Trivy blocked the build.' }
