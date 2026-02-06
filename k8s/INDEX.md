# Índice de Documentación - Kubernetes BookStore

## 📚 Documentación disponible

Este directorio contiene toda la configuración y documentación para ejecutar BookStore en Kubernetes.

### 1. 🚀 COMENZAR AQUÍ

#### **[WINDOWS_GUIDE.md](WINDOWS_GUIDE.md)** - Guía completa para Windows
- Instalación de Kubernetes (Docker Desktop / Minikube / WSL2)
- Verificación de requisitos
- Despliegue paso a paso
- Acceso a servicios
- Troubleshooting básico
- **Para quién:** Usuarios de Windows que quieren setup inicial

#### **[QUICK_REFERENCE.md](QUICK_REFERENCE.md)** - Referencia rápida
- Tabla de comandos útiles
- Comandos por tarea
- Alias de PowerShell recomendados
- Troubleshooting rápido
- **Para quién:** Usuarios que necesitan comandos específicos rapidamente

---

### 2. 🛠️ DEPLOYMENT

#### **deploy.ps1** - Script automático de despliegue
```powershell
.\deploy.ps1
```
- Verifica requisitos
- Despliega todos los servicios en orden
- Espera a que cada componente esté listo
- Muestra información de acceso al final
- **Recomendado:** Use este script para evitar errores manuales

#### **deploy.sh** - Script bash (si usas WSL)
```bash
bash deploy.sh
```
- Alternativa para usuarios de bash/Linux

#### **cleanup.ps1** - Limpiar todo
```powershell
.\cleanup.ps1
```
- Elimina all los recursos de BookStore
- Pide confirmación antes de ejecutar
- Maneja errores gracefully

#### **cleanup.sh** - Limpiar (bash)
```bash
bash cleanup.sh
```

---

### 3. 📋 ARCHIVOS KUBERNETES

Los manifests YAML están organizados en orden de despliegue:

| # | Archivo | Componente | Propósito |
|---|---------|-----------|----------|
| 00 | `00-namespace.yaml` | Namespace | Crear "bookstore" namespace |
| 01 | `01-configmap.yaml` | ConfigMap | Configuración de Prometheus |
| 02 | `02-postgres-pvc.yaml` | PersistentVolumeClaim | Almacenamiento para BD |
| 03 | `03-postgres.yaml` | StatefulSet | Base de datos PostgreSQL |
| 04 | `04-consul.yaml` | Deployment | Service Discovery |
| 05 | `05-traefik.yaml` | Deployment + Service | API Gateway |
| 06 | `06-authors.yaml` | Deployment | Microservicio de Autores |
| 07 | `07-books.yaml` | Deployment | Microservicio de Libros |
| 08 | `08-customers.yaml` | Deployment | Microservicio de Clientes |
| 09 | `09-web-react.yaml` | Deployment + Service | Frontend React |
| 10 | `10-prometheus.yaml` | Deployment | Recolector de métricas |
| 11 | `11-grafana.yaml` | Deployment | Dashboard de métricas |

---

### 4. 📖 DOCUMENTACIÓN DETALLADA

#### **[README.md](README.md)** - Documentación general
Contenido:
- Descripción general de la arquitectura
- Requisitos del sistema
- Guía de despliegue step-by-step
- Configuración de servicios
- Acceso a UI de componentes
- Troubleshooting general
- Notas de producción

**Para quién:** Información completa y visión general

#### **[TROUBLESHOOTING_WINDOWS.md](TROUBLESHOOTING_WINDOWS.md)** - Guía detallada de problemas
Secciones:
1. Instalación y configuración
2. Problemas comunes en Kubernetes
3. Problemas específicos con servicios
4. Debugging de aplicaciones
5. Performance y recursos
6. Checklist de troubleshooting
7. Escalada

**Para quién:** Usuarios con problemas que necesitan soluciones detalladas

---

## 📊 Mapa de flujo de despliegue

```
INICIO
  ↓
[Verificar kubectl]
  ↓
[Verificar Cluster]
  ↓
[Crear Namespace] (00-namespace.yaml)
  ↓
[ConfigMap] (01-configmap.yaml)
  ↓
[PostgreSQL PVC] (02-postgres-pvc.yaml)
  ↓
[PostgreSQL] (03-postgres.yaml) [ESPERAR 30s]
  ↓
[Consul] (04-consul.yaml) [ESPERAR 10s]
  ↓
[Traefik] (05-traefik.yaml)
  ↓
[Microservicios] (06-08) → Authors, Books, Customers
  ↓
[Frontend] (09-web-react.yaml)
  ↓
[Monitoring] (10-11) → Prometheus, Grafana
  ↓
[Verificaciones]
  ├─ kubectl get pods
  ├─ kubectl get svc
  ├─ Ver eventos
  └─ Port-forward a servicios
  ↓
✅ COMPLETADO
```

---

## 🎯 Casos de uso frecuentes

### "Quiero desplegar por primera vez"
1. Leer: [WINDOWS_GUIDE.md](WINDOWS_GUIDE.md) - Sección instalación
2. Ejecutar: `.\deploy.ps1`
3. Si hay problemas, consultar: [QUICK_REFERENCE.md](QUICK_REFERENCE.md)

### "Necesito un comando específico"
→ Ir a: [QUICK_REFERENCE.md](QUICK_REFERENCE.md)

### "Algún componente no funciona"
1. Buscar el componente en [TROUBLESHOOTING_WINDOWS.md](TROUBLESHOOTING_WINDOWS.md)
2. Seguir la solución propuesta
3. Si no funciona, ver "Escalada" en ese archivo

### "Quiero entender la arquitectura"
→ Leer: [README.md](README.md) - Sección Architecture

### "Necesito ver logs"
```powershell
# Referencia rápida:
kubectl logs -n bookstore deployment/authors -f
```

### "Quiero acceder a las UI (Grafana, Prometheus, etc)"
→ Ver [QUICK_REFERENCE.md](QUICK_REFERENCE.md) - Sección "Port Forwarding"

---

## 🔍 Búsqueda rápida

### Por Componente
- **PostgreSQL:** Ver 03-postgres.yaml, TROUBLESHOOTING_WINDOWS.md § "PostgreSQL: Conexión rechazada"
- **Consul:** Ver 04-consul.yaml, TROUBLESHOOTING_WINDOWS.md § "Consul: No registra servicios"
- **Traefik:** Ver 05-traefik.yaml, TROUBLESHOOTING_WINDOWS.md § "Traefik: Rutas no funcionan"
- **Frontend (React):** Ver 09-web-react.yaml, TROUBLESHOOTING_WINDOWS.md § "Frontend: No carga datos"

### Por Problema
- **Pod no inicia:** TROUBLESHOOTING_WINDOWS.md § "Pods stuck en Pending"
- **No puedo conectar:** TROUBLESHOOTING_WINDOWS.md § "kubectl no puede conectar"
- **Imágenes no descargan:** TROUBLESHOOTING_WINDOWS.md § "ImagePullBackOff"
- **App crashea:** TROUBLESHOOTING_WINDOWS.md § "CrashLoopBackOff"

### Por Tarea
- **Ver logs:** QUICK_REFERENCE.md § "Logs"
- **Port forward:** QUICK_REFERENCE.md § "Port Forwarding" o WINDOWS_GUIDE.md
- **Ejecutar comando:** QUICK_REFERENCE.md § "Ejecutar comandos en containers"
- **Reiniciar:** QUICK_REFERENCE.md § "Reiniciar componentes"

---

## 📞 Información de acceso

### Serviços locales (después de desplegar)

```powershell
# Frontend
kubectl port-forward -n bookstore svc/web-react 5173:80
# → http://localhost:5173

# Prometheus
kubectl port-forward -n bookstore svc/prometheus 9090:9090
# → http://localhost:9090

# Grafana
kubectl port-forward -n bookstore svc/grafana 3000:3000
# → http://localhost:3000 (admin/admin)

# Consulta
kubectl port-forward -n bookstore svc/consul 8500:8500
# → http://localhost:8500

# Traefik
kubectl port-forward -n bookstore svc/proxy 8888:8080
# → http://localhost:8888/dashboard/
```

---

## ✅ Checklist pre-despliegue

- [ ] ¿Tienes Windows 10/11 (1903+)?
- [ ] ¿Docker Desktop o Minikube instalado?
- [ ] ¿kubectl configurado?
- [ ] ¿Cluster accesible? (`kubectl cluster-info`)
- [ ] ¿Suficiente CPU/RAM? (4 CPU, 8GB RAM mínimo)
- [ ] ¿Las imágenes Docker disponibles?
- [ ] ¿Puerto 5432, 8080, 3000, etc. libres?

---

## 📱 Cheat Sheets incluidos

En este directorio:
- `WINDOWS_GUIDE.md` - Instalación y setup
- `QUICK_REFERENCE.md` - Comandos útiles
- `TROUBLESHOOTING_WINDOWS.md` - Solución de problemas

En la raíz del proyecto:
- `/deployment/book-store/docker-compose-metricas.yml` - Configuración original (para referencia)

---

## 🔧 Customization

Para modificar el despliegue, edita los archivos YAML:

```powershell
# Por ejemplo, para cambiar réplicas:
# Editar 06-authors.yaml
# Cambiar: replicas: 1 → replicas: 3

# Luego redeploy:
kubectl apply -f 06-authors.yaml
```

Para cambios complejos, ver [README.md](README.md) § "Production Recommendations"

---

## 📚 Documentación externa

- [Kubernetes Oficial - kubectl cheat sheet](https://kubernetes.io/docs/reference/kubectl/cheatsheet/)
- [Kubernetes Oficial - Troubleshooting](https://kubernetes.io/docs/tasks/debug-application-cluster/debug-application/)
- [Docker Desktop Kubernetes](https://docs.docker.com/desktop/kubernetes/)
- [Minikube Documentation](https://minikube.sigs.k8s.io/docs/)

---

## 🆚 Docker Compose vs Kubernetes

Si vienes de docker-compose-metricas.yml:

| Aspecto | Docker Compose | Kubernetes |
|--------|---|---|
| Nivel | Desarrollo | Producción |
| Clustering | No | Sí (multi-nodo) |
| Auto-restart | Básico | Avanzado (probes) |
| Escalado | Manual | Automático (HPA) |
| Persistencia | Volúmenes locales | PersistentVolumes |
| Discovery | Docker Network | DNS + Service Discovery |
| Load Balancing | Built-in | Services + Ingress |
| Configuración | .yml flat | Namespaces + RBAC |

Los manifests de aquí replicar la misma lógica que docker-compose.yml pero con capacidades enterprise.

---

**Version:** 1.0  
**Última actualización:** Enero 2025  
**Mantenedor:** Equipo de BookStore

---

## 🚨 SOS - Si todo está roto

```powershell
# 1. Ver qué está pasando
kubectl describe all -n bookstore

# 2. Ver eventos
kubectl get events -n bookstore --sort-by='.lastTimestamp'

# 3. Ver logs de todo
kubectl logs -n bookstore --all-containers=true -f

# 4. Nuclear option - borrar y reimplementar
kubectl delete namespace bookstore
# Espera a que se delete
.\deploy.ps1
```

Si eso no funciona:
1. Consulta TROUBLESHOOTING_WINDOWS.md
2. Reinicia Docker Desktop / Minikube
3. Busca el error específico en Google
4. Si todo falla, reporta al equipo

---

**Gracias por usar BookStore en Kubernetes! 🚀**
