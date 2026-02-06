# PowerShell Script para limpiar BookStore de Kubernetes
# Uso: .\cleanup.ps1

# Colores para output
$Red = [System.ConsoleColor]::Red
$Yellow = [System.ConsoleColor]::Yellow
$Green = [System.ConsoleColor]::Green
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

# Header
Write-Header "Limpieza de BookStore"

Write-ColorOutput "⚠ ADVERTENCIA: Esto va a ELIMINAR todos los recursos de BookStore" $Red
Write-Host "  - Todos los pods"
Write-Host "  - Todos los servicios"
Write-Host "  - Nombres de volúmenes (datos)"
Write-Host "  - El namespace 'bookstore'"
Write-Host ""

# Confirmación
$response = Read-Host "¿Está seguro de que desea continuar? Escriba 'eliminar' para confirmar"

if ($response -ne "eliminar") {
    Write-ColorOutput "Operación cancelada" $Green
    exit 0
}

Write-Host ""
Write-ColorOutput "Iniciando limpieza..." $Yellow
Write-Host ""

# Eliminar namespace (esto elimina todo dentro)
Write-ColorOutput "→ Eliminando namespace 'bookstore'..." $Yellow

try {
    kubectl delete namespace bookstore --ignore-not-found=true
    
    if ($LASTEXITCODE -eq 0) {
        Write-ColorOutput "✓ Namespace eliminado" $Green
    }
    else {
        Write-ColorOutput "⚠ No se encontró namespace 'bookstore'" $Yellow
    }
}
catch {
    Write-ColorOutput "✗ Error al eliminar namespace: $_" $Red
}

Write-Host ""
Write-ColorOutput "Esperando limpieza..." $Yellow
Start-Sleep -Seconds 5

# Verificar que se eliminó
Write-Host ""
Write-ColorOutput "Verificando recursos restantes..." $Green

try {
    $remaining = kubectl get all -n bookstore 2>$null
    
    if ($remaining) {
        Write-ColorOutput "⚠ Algunos recursos aún existen:" $Yellow
        Write-Host $remaining
    }
    else {
        Write-ColorOutput "✓ Todos los recursos han sido eliminados" $Green
    }
}
catch {
    Write-ColorOutput "✓ Namespace no existe (completamente elimina)" $Green
}

# Resumen
Write-Header "Limpieza completada"

Write-ColorOutput "✓ Todos los recursos de BookStore han sido eliminados" $Green

Write-Host ""
Write-ColorOutput "Para verificar:" $Blue
Write-Host "  kubectl get namespaces"
Write-Host "  kubectl get all --all-namespaces | findstr bookstore"
Write-Host ""

Write-ColorOutput "Para redesplear BookStore, ejecuta:" $Blue
Write-Host "  .\deploy.ps1"
