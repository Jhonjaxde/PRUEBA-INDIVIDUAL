# ⚡ 5 MINUTOS - Setup inicial en Windows

Si vienes con prisa, sigue esto:

## Paso 1: Instalar Kubernetes (3 minutos)

Elige UNO:

### Opción A: Docker Desktop (RECOMENDADO - Más fácil)
1. Descargar: https://www.docker.com/products/docker-desktop
2. Instalar y reiniciar
3. Abrir Docker → Settings → Kubernetes → "Enable Kubernetes"
4. Esperar 5+ minutos a que inicialice

### Opción B: Minikube (Si Docker no funciona)
```powershell
choco install minikube -y
minikube start --driver=docker --cpus=4 --memory=8000
```

## Paso 2: Verificar que funciona (30 segundos)
```powershell
kubectl cluster-info
# Debe mostrar: "Kubernetes control plane is running..."
```

## Paso 3: Desplegar BookStore (2 minutos)
```powershell
cd k8s
.\deploy.ps1
# Confirma presionando 's'
# Espera a que termine
```

## Paso 4: Acceder a los servicios (30 segundos)

En otra terminal:
```powershell
# Frontend
kubectl port-forward -n bookstore svc/web-react 5173:80
# Abre: http://localhost:5173

# O Grafana (métricas
kubectl port-forward -n bookstore svc/grafana 3000:3000
# Abre: http://localhost:3000
# Usuario/Contraseña: admin/admin
```

---

## ✅ ¿Funciona?

Si ves libros en http://localhost:5173 → **¡SUCCESS!**

Si hay error → Mira [TROUBLESHOOTING_WINDOWS.md](TROUBLESHOOTING_WINDOWS.md#problema-pods-stuck-en-estado-pending)

---

## 📚 Próximos pasos

- Leer [QUICK_REFERENCE.md](QUICK_REFERENCE.md) para más comandos
- Explorar Grafana en http://localhost:3000
- Ver [README.md](README.md) para arquitectura completa
- Consultar [INDEX.md](INDEX.md) para navegación

---

## 🚨 Problemas rápidos

| Problema | Solución |
|----------|----------|
| "kubectl no funciona" | `choco install kubernetes-cli -y` |
| "Cluster no accesible" | Reinicia Docker o Minikube |
| "Pods en Pending" | Espera más, o aumenta CPU/RAM en Docker settings |
| "Frontend no carga" | `kubectl logs -n bookstore deployment/web-react` |
| "Error en deploy.ps1" | Requiere PowerShell 5.1+, ejecuta como admin |

---

**¡Listo!** Usa [QUICK_REFERENCE.md](QUICK_REFERENCE.md) como tu guía de bolsillo. 🚀
