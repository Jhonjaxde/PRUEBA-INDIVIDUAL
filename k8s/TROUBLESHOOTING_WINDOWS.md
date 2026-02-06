# Troubleshooting Kubernetes en Windows

## Tabla de contenidos
1. Instalación y configuración
2. Problemas comunes en Kubernetes
3. Problemas específicos con servicios
4. Debugging de aplicaciones
5. Performance y recursos

---

## 1. Instalación y configuración

### Problema: kubectl no funciona

**Síntomas:**
```
'kubectl' no es reconocido como un comando interno o externo
```

**Soluciones:**

```powershell
# Opción 1: Instalar con Chocolatey
choco install kubernetes-cli -y

# Opción 2: Descargar manualmente de https://kubernetes.io/docs/tasks/tools/

# Opción 3: Con Docker Desktop (incluye kubectl)
# Settings → Resources → WSL Integration

# Verificar instalación
kubectl version --client
```

### Problema: Docker Desktop Kubernetes no inicia

**Síntomas:**
```
Failed to start Kubernetes
```

**Soluciones:**

```powershell
# 1. Reiniciar Docker
# Settings → Reset → Restart Docker Desktop

# 2. Si WSL2 tiene problemas:
wsl --list -v
# Asegúrate que tu distro está en version 2

# 3. Limpiar completamente
docker system prune -a
docker volume prune -f

# 4. Deshabilitar y habilitar Kubernetes again
# Settings → Kubernetes → Disable → Apply & Restart
# Settings → Kubernetes → Enable
```

### Problema: kubectl no puede conectar al cluster

**Síntomas:**
```
The connection to the server was refused - did you specify the right host or port?
```

**Soluciones:**

```powershell
# Verificar contexto actual
kubectl config current-context

# Ver todos los contextos disponibles
kubectl config get-contexts

# Cambiar contexto
kubectl config use-context docker-desktop
# o para Minikube:
kubectl config use-context minikube

# Listar clusters
kubectl config get-clusters

# Verificar que el cluster está accesible
kubectl cluster-info
```

### Problema: Minikube no inicia

**Síntomas:**
```
minikube start fails with various errors
```

**Soluciones:**

```powershell
# Borrar Minikube completamente
minikube delete

# Iniciar de nuevo con configuración clara
minikube start `
    --driver=docker `
    --cpus=4 `
    --memory=8000 `
    --kubernetes-version=latest

# Si hay problemas con el driver:
minikube config set driver docker
minikube start

# Ver logs de Minikube
minikube logs
```

---

## 2. Problemas comunes en Kubernetes

### Problema: Pods stuck en estado "Pending"

**Causa común:** No hay suficientes recursos

```powershell
# Ver estado detallado
kubectl describe pod -n bookstore <nombre-pod>

# Ver eventos
kubectl get events -n bookstore --sort-by='.lastTimestamp'

# Soluciones:
# 1. Para Docker Desktop:
# Settings → Resources → aumentar CPUs y Memory

# 2. Para Minikube:
minikube stop
minikube start --cpus=4 --memory=8000

# 3. Reducir limites de recursos en los manifests
```

### Problema: Pods en "ImagePullBackOff"

**Causa:** La imagen de Docker no puede descargarse

```powershell
# Ver error específico
kubectl describe pod -n bookstore <nombre-pod>

# Posibles soluciones:

# 1. Imágenes locales (si construiste localmente)
kubectl set image deployment/authors -n bookstore `
  authors=jjarteaga/app-authors:latest `
  --record

# 2. Si necesitas pullPolicy
kubectl patch deployment authors -n bookstore -p `
  '{"spec":{"template":{"spec":{"imagePullPolicy":"Never"}}}}'

# 3. Crear secret para Docker Hub privado
kubectl create secret docker-registry regcred `
    --docker-server=docker.io `
    --docker-username=tu-usuario `
    --docker-password=tu-token `
    --docker-email=tu-email@example.com `
    -n bookstore
```

### Problema: Pods en "CrashLoopBackOff"

**Causa:** La aplicación dentro del Pod está crasheando

```powershell
# Ver logs actuales
kubectl logs -n bookstore deployment/authors -f

# Ver logs previos (si el pod murió)
kubectl logs -n bookstore deployment/authors --previous

# Ver últimas 100 líneas
kubectl logs -n bookstore deployment/authors --tail=100

# Ver logs con timestamps
kubectl logs -n bookstore deployment/authors -f --timestamps=true

# Describir para ver eventos
kubectl describe pod -n bookstore <pod-name>
```

**Posibles causas en nuestro stack:**
- PostgreSQL no está listo cuando arranca la app
- Variables de entorno incorrectas
- Base de datos no existe
- Puerto ya en uso

**Solución:**
```powershell
# Verificar que postgres está running
kubectl get pods -n bookstore | findstr postgres

# Esperar manualmente y luego reiniciar el pod
kubectl delete pod -n bookstore <pod-name>
```

### Problema: Timeout conectando a servicios

**Causa:** Servicios no están registrados en Consul o Traefik no está configurado

```powershell
# Verificar que Consul está running
kubectl get pods -n bookstore | findstr consul

# Ver logs de Consul
kubectl logs -n bookstore deployment/consul -f

# Verificar que el service existe
kubectl get svc -n bookstore <nombre-service>

# Verificar endpoint del service
kubectl get endpoints -n bookstore

# Probar conectividad desde un pod
kubectl run -it --rm debug --image=busybox --restart=Never -n bookstore -- sh
# Dentro del pod:
ping authors
ping postgres
```

---

## 3. Problemas específicos con servicios

### PostgreSQL: Conexión rechazada

```powershell
# Ver si PostgreSQL está running
kubectl get statefulset -n bookstore postgres

# Ver logs
kubectl logs -n bookstore statefulset/postgres -f

# Verificar variables de entorno
kubectl exec -it -n bookstore postgres-0 -- printenv | findstr POSTGRES

# Conectar al pod y probar:
kubectl exec -it -n bookstore postgres-0 -- psql -U postgres

# Si falla credenciales, reiniciar:
kubectl delete statefulset postgres -n bookstore
kubectl apply -f 03-postgres.yaml

# Ver volumen está disponible
kubectl get pvc -n bookstore
```

### Consul: No registra servicios

```powershell
# Ver UI de Consul
kubectl port-forward -n bookstore svc/consul 8500:8500
# Abrir http://localhost:8500

# Ver logs
kubectl logs -n bookstore deployment/consul -f

# Verificar que el servicio está online
curl http://localhost:8500/v1/catalog/services

# Forzar re-registro (reiniciar el pod):
kubectl delete pod -n bookstore deployment/authors
```

### Traefik: Rutas no funcionan

```powershell
# Ver UI de Traefik
kubectl port-forward -n bookstore svc/proxy 8888:8080
# Abrir http://localhost:8888/dashboard/

# Ver logs
kubectl logs -n bookstore deployment/proxy -f

# Probar petición directa
curl -v http://localhost:8080/app-books/books

# Verificar configuración de Consul Provider
kubectl describe deployment proxy -n bookstore
```

### Frontend: No carga datos

```powershell
# Port-forward a frontend
kubectl port-forward -n bookstore svc/web-react 5173:80
# Abrir http://localhost:5173

# Ver logs del frontend
kubectl logs -n bookstore deployment/web-react -f

# Entrar al pod y verificar nginx
kubectl exec -it -n bookstore deployment/web-react -- /bin/sh

# Dentro del pod:
curl http://localhost:80/app-books/books
curl http://proxy:8080/app-books/books  # Verificar que el proxy existe

# Ver configuración de nginx
kubectl exec -n bookstore deployment/web-react -- cat /etc/nginx/conf.d/default.conf
```

---

## 4. Debugging de aplicaciones

### Ver logs en tiempo real

```powershell
# Logs de un deployment
kubectl logs -n bookstore deployment/books -f

# Logs de un pod específico
kubectl logs -n bookstore books-abc123-xyz456 -f

# Logs con timestamps
kubectl logs -n bookstore deployment/books -f --timestamps=true

# Últimas 50 líneas
kubectl logs -n bookstore deployment/books --tail=50

# Logs desde los últimos 10 minutos
kubectl logs -n bookstore deployment/books --since=10m
```

### Ejecutar comandos dentro de containers

```powershell
# Shell interactivo
kubectl exec -it -n bookstore deployment/authors -- /bin/sh

# Ejecutar comando directo
kubectl exec -n bookstore deployment/authors -- ls /app

# Ver variables de entorno
kubectl exec -n bookstore deployment/authors -- printenv

# Probar conectividad
kubectl exec -it -n bookstore deployment/authors -- curl http://books:8030/ping
```

### Copiar archivos

```powershell
# Desde pod a local
kubectl cp bookstore/authors-abc123:/logs/app.log ./app.log

# Desde local a pod
kubectl cp ./config.yml bookstore/authors-abc123:/app/config.yml
```

### Inspector de recursos

```powershell
# Uso actual de CPU y memoria
kubectl top pods -n bookstore

# Uso por nodo
kubectl top nodes

# Descripción completa de un pod
kubectl describe pod -n bookstore <nombre-pod>

# Descripción de un deployment
kubectl describe deployment -n bookstore authors
```

---

## 5. Performance y recursos

### Monitorear en tiempo real

```powershell
# Watch pods
kubectl get pods -n bookstore --watch

# Watch events
kubectl get events -n bookstore --watch

# Watch servicios
kubectl get svc -n bookstore --watch
```

### Aumentar recursos si es necesario

```powershell
# Ver limites actuales
kubectl describe deployment -n bookstore authors | findstr -A5 "Limits\|Requests"

# Editar deployment (abre editor)
kubectl edit deployment authors -n bookstore

# O patchear directamente:
kubectl patch deployment authors -n bookstore -p `
  '{"spec":{"template":{"spec":{"containers":[{"name":"authors","resources":{"requests":{"memory":"256Mi","cpu":"100m"},"limits":{"memory":"512Mi","cpu":"500m"}}}]}}}}'
```

### Limpiar disecos y caché

```powershell
# Limpiar imágenes no usadas
docker image prune -a

# Limpiar volúmenes huérfanos
docker volume prune

# En Kubernetes
kubectl delete pvc -n bookstore --all

# Espacio en MiniKube
minikube ssh
df -h
```

---

## Comandos útiles rápidos

```powershell
# Restart de un deployment
kubectl rollout restart deployment/authors -n bookstore

# Escalar réplicas
kubectl scale deployment authors -n bookstore --replicas=3

# Ver rollout history
kubectl rollout history deployment/authors -n bookstore

# Rollback a versión anterior
kubectl rollout undo deployment/authors -n bookstore

# Port-forward rápido
kubectl port-forward -n bookstore svc/web-react 5173:80

# Exec rápido
kubectl exec -it -n bookstore deployment/authors -- bash

# Logs seguidos (like tail -f)
kubectl logs -n bookstore deployment/authors -f

# Todos los recursos
kubectl get all -n bookstore

# Eventos recientes
kubectl get events -n bookstore --sort-by='.lastTimestamp' | findstr bookstore
```

---

## Escalada

Si los problemas persisten:

1. **Recopilar información diagnóstica:**
```powershell
kubectl cluster-info dump --output-directory=.\k8s-debug
```

2. **Describir todos los recursos:**
```powershell
kubectl describe all -n bookstore
```

3. **Revisar documentación:**
- [Oficial: Debugging Pods](https://kubernetes.io/docs/tasks/debug-application-cluster/debug-pod-replication-controller/)
- [Oficial: Troubleshoot Applications](https://kubernetes.io/docs/tasks/debug-application-cluster/debug-application/)

4. **Contactar soporte:**
- Para Docker Desktop: Docker Community Discord
- Para Minikube: GitHub Issues en kubernetes/minikube
- Para nuestra app: Ver logs en /k8s/deploy.log

---

## Checklist de troubleshooting

Use esto cuando algo no funcione:

- [ ] ¿kubectl está instalado y configurado? (`kubectl version`)
- [ ] ¿El cluster está accesible? (`kubectl cluster-info`)
- [ ] ¿El namespace existe? (`kubectl get namespace bookstore`)
- [ ] ¿Los pods están en estado Running? (`kubectl get pods -n bookstore`)
- [ ] ¿Los servicios están disponibles? (`kubectl get svc -n bookstore`)
- [ ] ¿Ver logs del pod problemático? (`kubectl logs -n bookstore ...`)
- [ ] ¿Revisar eventos recientes? (`kubectl get events -n bookstore`)
- [ ] ¿Las variables de entorno son correctas? (`kubectl exec ... -- printenv`)
- [ ] ¿La conectividad entre servicios? (`kubectl exec ... -- ping`)
- [ ] ¿Suficientes recursos disponibles? (`kubectl top nodes`)
