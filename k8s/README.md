# Kubernetes Deployment - BookStore

Este directorio contiene los manifiestos de Kubernetes para desplegar la aplicación BookStore en un clúster de Kubernetes.

## Prerequisitos

- Kubernetes 1.20+
- kubectl configurado para acceder a tu clúster
- Storage class disponible (para PostgreSQL)

## Estructura de archivos

```
k8s/
├── 00-namespace.yaml          # Namespace para la aplicación
├── 01-configmap.yaml          # ConfigMap para Prometheus
├── 02-postgres-pvc.yaml       # PersistentVolumeClaim para PostgreSQL
├── 03-postgres.yaml           # StatefulSet de PostgreSQL
├── 04-consul.yaml             # Deployment de Consul (Service Discovery)
├── 05-traefik.yaml            # Deployment de Traefik (API Gateway)
├── 06-authors.yaml            # Deployment de app-authors (Quarkus)
├── 07-books.yaml              # Deployment de app-books (Quarkus)
├── 08-customers.yaml          # Deployment de app-customers (Spring Boot)
├── 09-web-react.yaml          # Deployment de app-web-react (React Frontend)
├── 10-prometheus.yaml         # Deployment de Prometheus (Monitoring)
├── 11-grafana.yaml            # Deployment de Grafana (Dashboards)
└── README.md                  # Este archivo
```

## Deploying a Kubernetes

### 1. Crear el namespace

```bash
kubectl apply -f 00-namespace.yaml
```

### 2. Desplegar todos los servicios

```bash
# Opción A: Desplegar todos los manifiestos de una vez
kubectl apply -f .

# Opción B: Desplegar en orden (recomendado)
kubectl apply -f 00-namespace.yaml
kubectl apply -f 01-configmap.yaml
kubectl apply -f 02-postgres-pvc.yaml
kubectl apply -f 03-postgres.yaml
sleep 30  # Esperar a que PostgreSQL esté listo
kubectl apply -f 04-consul.yaml
sleep 10
kubectl apply -f 05-traefik.yaml
kubectl apply -f 06-authors.yaml
kubectl apply -f 07-books.yaml
kubectl apply -f 08-customers.yaml
kubectl apply -f 09-web-react.yaml
kubectl apply -f 10-prometheus.yaml
kubectl apply -f 11-grafana.yaml
```

### 3. Verificar el estado

```bash
# Ver todos los pods
kubectl get pods -n bookstore

# Ver los servicios
kubectl get svc -n bookstore

# Ver los deployments
kubectl get deployments -n bookstore

# Ver logs de un pod específico
kubectl logs -n bookstore deployment/authors

# Ver estado detallado de un pod
kubectl describe pod -n bookstore <pod-name>
```

## Acceder a los servicios

Dependiendo de tu configuración de Kubernetes, los servicios con `LoadBalancer` tendrán IPs externas:

```bash
kubectl get svc -n bookstore
```

### Puertos esperados:

- **Frontend (web-react)**: LoadBalancer en puerto 80 (o asignado)
- **Traefik Admin**: LoadBalancer en puerto 8888
- **Prometheus**: LoadBalancer en puerto 9090
- **Grafana**: LoadBalancer en puerto 3000 (usuario: admin, contraseña: admin)
- **Consul UI**: Accesible a través de Traefik en `/consul` (internamente en puerto 8500)

## Variables de entorno

Las credenciales por defecto están configuradas en los manifiestos:

- **PostgreSQL**: username=`postgres`, password=`jhonuce`
- **Grafana**: username=`admin`, password=`admin`

Para cambiarlas, edita los archivos YAML antes de desplegar o usa Secrets de Kubernetes.

## Escalado

Para escalar un deployment:

```bash
kubectl scale deployment authors -n bookstore --replicas=3
```

## Limpieza

Para eliminar toda la aplicación:

```bash
kubectl delete namespace bookstore
```

## Troubleshooting

### Pod no inicia

```bash
kubectl describe pod -n bookstore <pod-name>
kubectl logs -n bookstore <pod-name>
```

### Base de datos no conecta

Asegúrate de que:
1. PostgreSQL pods están corriendo: `kubectl get pods -n bookstore | grep postgres`
2. El servicio dbserver existe: `kubectl get svc -n bookstore | grep dbserver`
3. Verifica los logs de PostgreSQL: `kubectl logs -n bookstore -l app=postgres`

### Service Discovery (Consul) no funciona

Verifica que Consul está healthy:

```bash
kubectl exec -it -n bookstore deployment/consul -- consul members
```

### Traefik no enruta correctamente

Verifica que Traefik está conectando a Consul:

```bash
kubectl logs -n bookstore -l app=traefik
```

## Mejoras recomendadas para producción

1. **Secrets**: Usar Kubernetes Secrets para credenciales en lugar de variables de entorno planas
2. **StatefulSet para Consul**: Implementar Consul cluster (no dev mode)
3. **Ingress**: Reemplazar LoadBalancer de Traefik con Ingress Controller
4. **Persistent Volumes**: Configurar Persistent Volumes para Prometheus y Grafana
5. **Resource Limits**: Agregar `requests` y `limits` para CPU y memoria
6. **Network Policies**: Implementar network policies para seguridad
7. **Service Mesh**: Considerar usar Istio para manejo avanzado de tráfico
8. **HPA**: Implementar Horizontal Pod Autoscaling basado en métricas
9. **Certificates**: Usar cert-manager para HTTPS/TLS
10. **Logging**: Implementar stack de logging (ELK, Loki, etc.)
