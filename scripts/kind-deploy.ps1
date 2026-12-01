$ErrorActionPreference = 'Stop'

docker info *> $null
if ($LASTEXITCODE -ne 0) {
    throw 'Docker Desktop Linux engine is not running. Start Docker Desktop and retry.'
}

$image = 'security-gated-demo:local'
docker build -t $image .
if ($LASTEXITCODE -ne 0) { throw 'Image build failed.' }

if ((kind get clusters) -notcontains 'security-gated-demo') {
    kind create cluster --name security-gated-demo
    if ($LASTEXITCODE -ne 0) { throw 'kind cluster creation failed.' }
}

kind load docker-image $image --name security-gated-demo
if ($LASTEXITCODE -ne 0) { throw 'Loading the image into kind failed.' }
kubectl apply -f k8s/
if ($LASTEXITCODE -ne 0) { throw 'Manifest apply failed.' }
kubectl rollout status deployment/security-demo -n security-demo --timeout=120s
if ($LASTEXITCODE -ne 0) { throw 'Deployment did not become ready.' }
kubectl port-forward -n security-demo deployment/security-demo 8080:8080
