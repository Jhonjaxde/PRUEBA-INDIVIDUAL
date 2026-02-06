# PowerShell Script para desplegar BookStore en Kubernetes
# Uso: .\deploy.ps1

# Colores para output
$Green = [System.ConsoleColor]::Green
$Red = [System.ConsoleColor]::Red
$Yellow = [System.ConsoleColor]::Yellow
$Blue = [System.ConsoleColor]::Cyan

function Write-ColorOutput([string]$message, [System.ConsoleColor]$color = $Green) {
    Write-Host $message -ForegroundColor $color
}

function Write-Header([string]$text) {
    Write-Host ""
    Write-Host "╔$('═' * ($text.Length + 2))╗" -ForegroundColor $Blue
    Write-Host "║ $text ║" -ForegroundColor $Blue
    Write-Host "╚$('═' * ($text.Length + 2))╝" -ForegroundColor $Blue
    Write-Host ""
}

function Test-KubectlInstalled {
    try {
        kubectl version --client | Out-Null
        return $true
    }
    catch {
        return $false
    }
}

function Test-KubernetesCluster {
    try {
        kubectl cluster-info | Out-Null
        return $true
    }
    catch {
        return $false
    }
}

function Apply-Manifest([string]$file, [string]$description) {
    Write-ColorOutput "→ Deployment: $description" $Yellow
    kubectl apply -f $file
    
    if ($LASTEXITCODE -ne 0) {
        Write-ColorOutput "✗ Error al aplicar $file" $Red
        return $false
    }
    
    Write-ColorOutput "✓ $description aplicado exitosamente" $Green
    return $true
}

function Wait-ForDeployment([string]$name, [int]$timeout = 30) {
    Write-ColorOutput "  Esperando $name..." $Yellow
    
    try {
        kubectl wait deployment $name -n bookstore --for=condition=available --timeout="${timeout}s" 2>$null
        Write-ColorOutput "  ✓ $name está listo" $Green
    }
    catch {
        Write-ColorOutput "  ⚠ Timeout esperando $name (continuando...)" $Yellow
    }
}

# Verificaciones iniciales
Write-Header "Verificando requisitos"

if (-not (Test-KubectlInstalled)) {
    Write-ColorOutput "✗ kubectl no está instalado o no está en el PATH" $Red
    Write-ColorOutput "Descargalo de: https://kubernetes.io/docs/tasks/tools/install-kubectl-windows/" $Yellow
    exit 1
}

Write-ColorOutput "✓ kubectl instalado" $Green

if (-not (Test-KubernetesCluster)) {
    Write-ColorOutput "✗ No se puede conectar al cluster de Kubernetes" $Red
    Write-ColorOutput "Asegúrate de:" $Yellow
    Write-Host "  1. Docker Desktop está abierto y Kubernetes habilitado, O"
    Write-Host "  2. Minikube está corriendo (minikube start)"
    exit 1
}

Write-ColorOutput "✓ Cluster de Kubernetes disponible" $Green

# Obtener contexto actual
$context = kubectl config current-context
Write-ColorOutput "✓ Contexto: $context" $Green

# Confirmar despliegue
Write-Host ""
Write-ColorOutput "⚠ Esto va a desplegar BookStore en tu cluster Kubernetes"
Write-Host "   Cluster: $context"
Write-Host ""
$response = Read-Host "¿Deseas continuar? (s/N)"

if ($response -ne "s" -and $response -ne "S") {
    Write-ColorOutput "Despliegue cancelado" $Red
    exit 0
}

# Comenzar despliegue
Write-Header "Iniciando despliegue de BookStore"

# 1. Namespace
Write-ColorOutput "→ Paso 1/9: Creando namespace" $Blue
Apply-Manifest "00-namespace.yaml" "Namespace bookstore"

# 2. ConfigMap
Write-ColorOutput "→ Paso 2/9: ConfigMap de Prometheus" $Blue
Apply-Manifest "01-configmap.yaml" "ConfigMap prometheus"

# 3. PersistentVolumeClaim
Write-ColorOutput "→ Paso 3/9: PersistentVolumeClaim de PostgreSQL" $Blue
Apply-Manifest "02-postgres-pvc.yaml" "PVC postgres"

# 4. PostgreSQL
Write-ColorOutput "→ Paso 4/9: Desplegando PostgreSQL" $Blue
Apply-Manifest "03-postgres.yaml" "StatefulSet postgres"
Start-Sleep -Seconds 15
Write-ColorOutput "Esperando PostgreSQL..." $Yellow
Start-Sleep -Seconds 15

# 5. Consul
Write-ColorOutput "→ Paso 5/9: Desplegando Consul" $Blue
Apply-Manifest "04-consul.yaml" "Deployment consul"
Start-Sleep -Seconds 10

# 6. Traefik
Write-ColorOutput "→ Paso 6/9: Desplegando Traefik" $Blue
Apply-Manifest "05-traefik.yaml" "Deployment traefik"
Wait-ForDeployment "proxy" 60

# 7. Microservicios
Write-ColorOutput "→ Paso 7/9: Desplegando microservicios" $Blue
Apply-Manifest "06-authors.yaml" "Deployment authors"
Apply-Manifest "07-books.yaml" "Deployment books"
Apply-Manifest "08-customers.yaml" "Deployment customers"
Start-Sleep -Seconds 10
Wait-ForDeployment "authors" 60
Wait-ForDeployment "books" 60
Wait-ForDeployment "customers" 60

# 8. Frontend
Write-ColorOutput "→ Paso 8/9: Desplegando Frontend" $Blue
Apply-Manifest "09-web-react.yaml" "Deployment web-react"
Wait-ForDeployment "web-react" 60

# 9. Monitoring
Write-ColorOutput "→ Paso 9/9: Desplegando stack de monitoring" $Blue
Apply-Manifest "10-prometheus.yaml" "Deployment prometheus"
Apply-Manifest "11-grafana.yaml" "Deployment grafana"
Start-Sleep -Seconds 10

# Resumen final
Write-Header "Despliegue completado"

Write-Host ""
Write-ColorOutput "Servicios desplegados:" $Green
Write-Host ""

$services = kubectl get svc -n bookstore --no-headers
Write-Host $services

Write-Host ""
Write-ColorOutput "Estado de los pods:" $Green
Write-Host ""

$pods = kubectl get pods -n bookstore
Write-Host $pods

# Información de acceso
Write-Header "Información de acceso"

Write-Host ""
Write-ColorOutput "Opción 1: Usando kubectl port-forward" $Blue
Write-Host ""
Write-Host "  # Frontend"
Write-Host "  kubectl port-forward -n bookstore svc/web-react 5173:80"
Write-Host "  # Prometheus"
Write-Host "  kubectl port-forward -n bookstore svc/prometheus 9090:9090"
Write-Host "  # Grafana"
Write-Host "  kubectl port-forward -n bookstore svc/grafana 3000:3000"
Write-Host ""

Write-ColorOutput "Opción 2: Usando LoadBalancer (si está disponible)" $Blue
Write-Host ""
Write-Host "  kubectl get svc -n bookstore"
Write-Host "  Luego accede al EXTERNAL-IP mostrado"
Write-Host ""

if ($context -like "*docker*") {
    Write-ColorOutput "Opción 3: Con Docker Desktop" $Blue
    Write-Host ""
    Write-Host "  Los servicios LoadBalancer están en: localhost:<puerto>"
    Write-Host "  Frontend: http://localhost:80"
    Write-Host "  Traefik: http://localhost:8888"
    Write-Host ""
}

if ($context -like "*minikube*") {
    Write-ColorOutput "Opción 3: Con Minikube" $Blue
    Write-Host ""
    Write-Host "  minikube service web-react -n bookstore"
    Write-Host "  minikube service prometheus -n bookstore"
    Write-Host "  minikube service grafana -n bookstore"
    Write-Host ""
}

Write-Host ""
Write-ColorOutput "Para ver logs de un servicio:" $Blue
Write-Host ""
Write-Host "  kubectl logs -n bookstore deployment/authors -f"
Write-Host "  kubectl logs -n bookstore deployment/books -f"
Write-Host "  kubectl logs -n bookstore deployment/customers -f"
Write-Host ""

Write-ColorOutput "Para limpiar el despliegue:" $Red
Write-Host ""
Write-Host "  kubectl delete namespace bookstore"
Write-Host ""

Write-ColorOutput "✓ ¡Despliegue completado exitosamente!" $Green
