# Kubernetes - Quick Reference para Windows

## Instalación rápida

| Tarea | Comando |
|-------|---------|
| Instalar kubectl | `choco install kubernetes-cli -y` |
| Iniciar Docker Desktop Kubernetes | Abrir Docker Desktop → Settings → Kubernetes → Enable |
| Instalar Minikube | `choco install minikube -y` |
| Iniciar Minikube | `minikube start --driver=docker --cpus=4 --memory=8000` |

## Desplegar BookStore

```powershell
# Opción 1: Script automático (RECOMENDADO)
cd k8s
.\deploy.ps1

# Opción 2: Manual
foreach($file in @("00-namespace","01-configmap","02-postgres-pvc","03-postgres","04-consul","05-traefik","06-authors","07-books","08-customers","09-web-react","10-prometheus","11-grafana")) {
    kubectl apply -f "$file.yaml"
    Start-Sleep -Seconds 5
}
```

## Ver estado

| Comando | Descripción |
|---------|-------------|
| `kubectl get pods -n bookstore` | Ver todos los pods |
| `kubectl get svc -n bookstore` | Ver todos los servicios |
| `kubectl get all -n bookstore` | Ver todo |
| `kubectl get events -n bookstore` | Ver eventos recientes |
| `kubectl top pods -n bookstore` | Ver uso de CPU y memoria |

## Logs

```powershell
# Ver logs en vivo
kubectl logs -n bookstore deployment/authors -f

# Ver últimas 50 líneas
kubectl logs -n bookstore deployment/authors --tail=50

# Ver logs previos (si el pod murió)
kubectl logs -n bookstore deployment/authors --previous

# Ver logs de todos los pods de un deployment
kubectl logs -n bookstore -l app=authors
```

## Port Forwarding

```powershell
# Frontend
kubectl port-forward -n bookstore svc/web-react 5173:80
# Luego abre: http://localhost:5173

# Prometheus
kubectl port-forward -n bookstore svc/prometheus 9090:9090
# Luego abre: http://localhost:9090

# Grafana
kubectl port-forward -n bookstore svc/grafana 3000:3000
# Luego abre: http://localhost:3000 (admin/admin)

# Consul
kubectl port-forward -n bookstore svc/consul 8500:8500
# Luego abre: http://localhost:8500

# Traefik
kubectl port-forward -n bookstore svc/proxy 8888:8080
# Luego abre: http://localhost:8888/dashboard/
```

## Ejecutar comandos en containers

```powershell
# Abrir terminal interactivo
kubectl exec -it -n bookstore deployment/authors -- /bin/sh

# Ejecutar comando
kubectl exec -n bookstore deployment/authors -- curl http://books:8030/ping

# Ver variables de entorno
kubectl exec -n bookstore deployment/authors -- printenv | findstr JAVA
```

## Debugging

```powershell
# Ver descripción detallada de un pod con todos los eventos
kubectl describe pod -n bookstore <nombre-pod>

# Ver descripción de un deployment
kubectl describe deployment -n bookstore authors

# Probar conectividad DENTRO del cluster
kubectl run -it --rm debug --image=busybox --restart=Never -n bookstore -- sh
# Dentro:
# ping postgres
# wget -O- http://authors:8070/ping
# exit

# Ver último error en un pod
kubectl get pod -n bookstore <nombre-pod> -o jsonpath='{.status.containerStatuses[0].lastState.terminated.message}'
```

## Reiniciar componentes

```powershell
# Reiniciar un deployment (mata todos los pods)
kubectl rollout restart deployment/authors -n bookstore

# Borrar un pod específico (se crea automáticamente otro)
kubectl delete pod -n bookstore <nombre-pod>

# Escalar a N réplicas
kubectl scale deployment authors -n bookstore --replicas=3
```

## Actualizar

```powershell
# Cambiar imagen de un deployment
kubectl set image deployment/authors -n bookstore authors=jjarteaga/app-authors:latest --record

# Ver historial de cambios
kubectl rollout history deployment/authors -n bookstore

# Revertir al estado anterior
kubectl rollout undo deployment/authors -n bookstore
```

## Copiar archivos

```powershell
# Copiar DESDE pod
kubectl cp bookstore/authors-abc123:/app/logs/app.log ./app.log

# Copiar HACIA pod
kubectl cp ./config.yaml bookstore/authors-abc123:/app/config.yaml
```

## Limpiar

```powershell
# Eliminar todo de BookStore
kubectl delete namespace bookstore

# O ejecutar script
.\cleanup.ps1

# Limpiar imágenes Docker
docker image prune -a

# Limpiar volúmenes
docker volume prune -f
```

## Estado problemático?

```powershell
# Pod en Pending?
kubectl describe pod -n bookstore <pod> | findstr -A10 "Events:"

# Pod en CrashLoopBackOff?
kubectl logs -n bookstore <pod> --previous

# Pod en ImagePullBackOff?
# Ver: https://WINDOWS_GUIDE.md#problema-pods-en-imagepullbackoff

# No hay conectividad?
# Ejecutar debug pod arriba
# Probar: curl, ping, wget desde dentro

# Muy lento?
kubectl top nodes
# Si está al 100%, reducir en Docker Desktop settings
```

## Context y configuración

```powershell
# Ver contexto actual
kubectl config current-context

# Ver todos los contextos
kubectl config get-contexts

# Cambiar contexto
kubectl config use-context docker-desktop
kubectl config use-context minikube

# Ver clusters
kubectl config get-clusters

# Ver usuarios
kubectl config get-users
```

## Información del cluster

```powershell
# Info general
kubectl cluster-info

# Versión
kubectl version

# Nodos disponibles
kubectl get nodes

# Descripciones de nodos
kubectl describe nodes

# Almacenamiento disponible
kubectl get storageclass

# PersistentVolumeClaims
kubectl get pvc -n bookstore
```

## Tip: Alias útiles

```powershell
# Agregar al tu PowerShell profile:
# Típicamente: C:\Users\$env:USERNAME\Documents\PowerShell\profile.ps1

# O ejecutar en tu terminal:
Set-Alias k kubectl
Set-Alias kgs 'kubectl get svc' 
Set-Alias kgp 'kubectl get pods'
Set-Alias kl 'kubectl logs'
Set-Alias ke 'kubectl exec'

# Luego usar:
k get pods -n bookstore
kl -n bookstore deployment/authors -f
```

## CommonTasks

### "Mi pod no está funcionando"
1. `kubectl get pods -n bookstore` - Ver estado
2. `kubectl describe pod -n bookstore <pod>` - Ver qué está mal
3. `kubectl logs -n bookstore <pod>` - Ver mensajes de error
4. Si hay error, arreglarlo y hacer redeploy

### "No puedo acceder al frontend"
1. `kubectl port-forward -n bookstore svc/web-react 5173:80`
2. Abre http://localhost:5173
3. Si no funciona, ver logs: `kubectl logs -n bookstore deployment/web-react -f`

### "La base de datos no inicia"
1. `kubectl get pods -n bookstore | findstr postgres`
2. `kubectl logs -n bookstore statefulset/postgres -f`
3. Si no funciona: `kubectl delete statefulset postgres -n bookstore && kubectl apply -f 03-postgres.yaml`

### "Quiero ver qué está en la base de datos"
1. `kubectl exec -it -n bookstore postgres-0 -- psql -U postgres -d distribuida`
2. Dentro de psql:
   ```sql
   \dt                    -- Ver tablas
   SELECT * FROM author;  -- Ver autores
   SELECT * FROM book;    -- Ver libros
   \q                     -- Salir
   ```

## Documentación

- [Oficial: kubectl Cheat Sheet](https://kubernetes.io/docs/reference/kubectl/cheatsheet/)
- [Oficial: kubectl Reference](https://kubernetes.io/docs/reference/generated/kubectl/kubectl-commands/)
- Ver archivos en `/k8s/`:
  - `WINDOWS_GUIDE.md` - Instalación y setup
  - `TROUBLESHOOTING_WINDOWS.md` - Problemas comunes
  - `README.md` - Documentación general

## Atajos de Windows útil

```powershell
# Copiar al portapapeles
kubectl get pods -n bookstore | clip

# Guardar en archivo
kubectl get pods -n bookstore > pods.txt

# Piping útil (buscar en output)
kubectl logs -n bookstore deployment/authors | findstr ERROR

# Más de una página?
kubectl logs -n bookstore deployment/authors | more
```

## Ver Grafana

```powershell
kubectl port-forward -n bookstore svc/grafana 3000:3000
# Abre http://localhost:3000
# Usuario: admin
# Contraseña: admin
# Click en + → Import
# Ingresa ID: 3662 (para Kubernetes Cluster Monitoring)
# Y elige datasource Prometheus
```

---

**Last Updated:** Enero 2025
**Version:** 1.0
**Para más ayuda:** Ver TROUBLESHOOTING_WINDOWS.md
