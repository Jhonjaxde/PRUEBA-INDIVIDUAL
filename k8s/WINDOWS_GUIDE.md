# Kubernetes Deployment Guide for Windows

## Preparación

### 1. Instalar Kubernetes en Windows

#### Opción A: Docker Desktop (Recomendado)
1. Descargar [Docker Desktop for Windows](https://www.docker.com/products/docker-desktop)
2. Instalar y reiniciar
3. Habilitar Kubernetes:
   - Abrir Docker Desktop Settings → Kubernetes → Enable Kubernetes
   - Esperar a que se inicialice (5-10 minutos)

#### Opción B: Minikube
```powershell
# Instalar Minikube (si no lo tienes)
choco install minikube -y

# Iniciar Minikube
minikube start --driver=docker

# Configurar kubectl para usar Minikube
minikube kubectl -- config use-context minikube
```

#### Opción C: WSL2 + kubectl
```powershell
# Instalar WSL2 primero
wsl --install

# En PowerShell como administrador:
choco install kubernetes-cli -y
```

### 2. Verificar que kubectl funciona

```powershell
kubectl version --client
kubectl cluster-info
```

## Desplegar BookStore

### Opción 1: Usar el script bash (si tienes Git Bash o WSL)

```powershell
# Desde WSL:
bash k8s/deploy.sh
```

### Opción 2: Desplegar manualmente (PowerShell)

```powershell
# Navegar al directorio k8s
cd .\k8s\

# 1. Crear namespace
kubectl apply -f 00-namespace.yaml

# 2. ConfigMap de Prometheus
kubectl apply -f 01-configmap.yaml

# 3. Volumen para PostgreSQL
kubectl apply -f 02-postgres-pvc.yaml

# 4. PostgreSQL
kubectl apply -f 03-postgres.yaml
Start-Sleep -Seconds 30

# 5. Consul
kubectl apply -f 04-consul.yaml
Start-Sleep -Seconds 10

# 6. Traefik
kubectl apply -f 05-traefik.yaml

# 7. Microservicios
kubectl apply -f 06-authors.yaml
kubectl apply -f 07-books.yaml
kubectl apply -f 08-customers.yaml

# 8. Frontend
kubectl apply -f 09-web-react.yaml

# 9. Monitoring
kubectl apply -f 10-prometheus.yaml
kubectl apply -f 11-grafana.yaml
```

## Verificar el despliegue

```powershell
# Ver todos los pods
kubectl get pods -n bookstore

# Ver servicios
kubectl get svc -n bookstore

# Ver más detalles
kubectl get all -n bookstore

# Ver logs de un servicio
kubectl logs -n bookstore deployment/authors

# Describir un pod
kubectl describe pod -n bookstore <pod-name>
```

## Acceder a los servicios

### Opción 1: Con Docker Desktop (Kubernetes integrado)

```powershell
# Los servicios LoadBalancer estén en localhost
# Frontend: http://localhost:80 (o el puerto asignado)
# Traefik: http://localhost:8888
# Prometheus: http://localhost:9090
# Grafana: http://localhost:3000
```

### Opción 2: Con Minikube

```powershell
# Abrir automáticamente un servicio en el navegador
minikube service web-react -n bookstore
minikube service prometheus -n bookstore
minikube service grafana -n bookstore

# Obtener URLs
minikube service --url web-react -n bookstore
```

### Opción 3: Port Forward (cualquier cluster)

```powershell
# Frontend
kubectl port-forward -n bookstore svc/web-react 5173:80

# Prometheus
kubectl port-forward -n bookstore svc/prometheus 9090:9090

# Grafana
kubectl port-forward -n bookstore svc/grafana 3000:3000

# Traefik Admin
kubectl port-forward -n bookstore svc/proxy 8888:8080
```

## Comandos útiles

```powershell
# Escalar un deployment
kubectl scale deployment authors -n bookstore --replicas=3

# Ver eventos en tiempo real
kubectl get events -n bookstore --watch

# Ejecutar comando en un pod
kubectl exec -it -n bookstore deployment/authors -- /bin/bash

# Copiar archivo desde pod
kubectl cp bookstore/pod-name:/path/to/file ./local-file

# Ver uso de recursos
kubectl top nodes
kubectl top pods -n bookstore

# Actualizar un deployment con nueva imagen
kubectl set image deployment/authors -n bookstore authors=jjarteaga/app-authors:latest

# Rollout a versión anterior
kubectl rollout undo deployment/authors -n bookstore

# Ver historial de deployments
kubectl rollout history deployment/authors -n bookstore
```

## Troubleshooting en Windows

### Pod stuck en "ImagePull" o "ImagePullBackOff"

```powershell
# Verificar el error específico
kubectl describe pod -n bookstore <pod-name>

# Si es por autenticación en Docker Hub:
kubectl create secret docker-registry regcred `
    --docker-server=docker.io `
    --docker-username=tu-usuario `
    --docker-password=tu-token `
    -n bookstore
```

### Pod crashes en bucle

```powershell
# Ver los últimos logs (incluso de pods muertos)
kubectl logs -n bookstore deployment/authors --previous

# O en tiempo real:
kubectl logs -n bookstore deployment/authors -f
```

### StorageClass no disponible

```powershell
# Ver storage classes disponibles
kubectl get storageclass

# Ver si el PVC está pending:
kubectl describe pvc -n bookstore postgres-pvc
```

### Networking issues

```powershell
# Probar conectividad entre pods
kubectl exec -it -n bookstore deployment/authors -- ping books

# Ver DNS
kubectl exec -it -n bookstore deployment/authors -- nslookup postgres
```

## Limpiar todo

```powershell
# Opción 1: Eliminar solo el namespace (elimina todo dentro)
kubectl delete namespace bookstore

# Opción 2: Ejecutar el script cleanup
bash k8s/cleanup.sh
```

## Notas importantes para Windows

1. **Line endings**: Si dan problemas los scripts .sh, convertir a Unix line endings:
   ```powershell
   dos2unix deploy.sh cleanup.sh
   ```

2. **WSL2**: Para mejor rendimiento, usar WSL2 como Docker backend

3. **Minikube con Docker Desktop**: Pueden haber conflictos, preferir uno u otro

4. **Rutas UNC en kubectl**: Si hay problemas con paths, usar rutas absolutas

5. **Permisos**: Algunos comandos pueden necesitar ejecutarse como administrador

## Links útiles

- [Documentación de Kubernetes](https://kubernetes.io/docs/)
- [Kubectl Cheat Sheet](https://kubernetes.io/docs/reference/kubectl/cheatsheet/)
- [Docker Desktop Kubernetes](https://docs.docker.com/desktop/kubernetes/)
- [Minikube Guides](https://minikube.sigs.k8s.io/docs/)
