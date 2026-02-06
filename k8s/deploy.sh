#!/bin/bash

# Script para desplegar BookStore en Kubernetes

set -e

NAMESPACE="bookstore"
BLUE='\033[0;34m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${BLUE}================================"
echo "BookStore Kubernetes Deployment"
echo "================================${NC}\n"

# Verificar que kubectl está disponible
if ! command -v kubectl &> /dev/null; then
    echo -e "${YELLOW}kubectl no está instalado o no está en PATH${NC}"
    exit 1
fi

# Crear namespace
echo -e "${BLUE}1. Creando namespace...${NC}"
kubectl apply -f 00-namespace.yaml
echo -e "${GREEN}✓ Namespace creado${NC}\n"

# ConfigMap
echo -e "${BLUE}2. Creando ConfigMap para Prometheus...${NC}"
kubectl apply -f 01-configmap.yaml
echo -e "${GREEN}✓ ConfigMap creado${NC}\n"

# PVC
echo -e "${BLUE}3. Creando PersistentVolumeClaim...${NC}"
kubectl apply -f 02-postgres-pvc.yaml
echo -e "${GREEN}✓ PVC creado${NC}\n"

# PostgreSQL
echo -e "${BLUE}4. Desplegando PostgreSQL...${NC}"
kubectl apply -f 03-postgres.yaml
echo -e "${YELLOW}Esperando a que PostgreSQL esté listo...${NC}"
kubectl wait --for=condition=ready pod -l app=postgres -n $NAMESPACE --timeout=120s || true
sleep 10
echo -e "${GREEN}✓ PostgreSQL desplegado${NC}\n"

# Consul
echo -e "${BLUE}5. Desplegando Consul...${NC}"
kubectl apply -f 04-consul.yaml
kubectl wait --for=condition=ready pod -l app=consul -n $NAMESPACE --timeout=60s || true
sleep 5
echo -e "${GREEN}✓ Consul desplegado${NC}\n"

# Traefik
echo -e "${BLUE}6. Desplegando Traefik...${NC}"
kubectl apply -f 05-traefik.yaml
kubectl wait --for=condition=ready pod -l app=traefik -n $NAMESPACE --timeout=60s || true
echo -e "${GREEN}✓ Traefik desplegado${NC}\n"

# Microservicios
echo -e "${BLUE}7. Desplegando microservicios...${NC}"
kubectl apply -f 06-authors.yaml
kubectl apply -f 07-books.yaml
kubectl apply -f 08-customers.yaml
echo -e "${YELLOW}Esperando a que los microservicios estén listos...${NC}"
kubectl wait --for=condition=ready pod -l app=authors -n $NAMESPACE --timeout=60s || true
kubectl wait --for=condition=ready pod -l app=books -n $NAMESPACE --timeout=60s || true
kubectl wait --for=condition=ready pod -l app=customers -n $NAMESPACE --timeout=60s || true
echo -e "${GREEN}✓ Microservicios desplegados${NC}\n"

# Frontend
echo -e "${BLUE}8. Desplegando frontend...${NC}"
kubectl apply -f 09-web-react.yaml
echo -e "${GREEN}✓ Frontend desplegado${NC}\n"

# Monitoring
echo -e "${BLUE}9. Desplegando Prometheus y Grafana...${NC}"
kubectl apply -f 10-prometheus.yaml
kubectl apply -f 11-grafana.yaml
echo -e "${GREEN}✓ Monitoring desplegado${NC}\n"

# Mostrar información
echo -e "${BLUE}================================"
echo "Deployment completado"
echo "================================${NC}\n"

echo -e "${YELLOW}Servicios desplegados:${NC}"
kubectl get svc -n $NAMESPACE

echo -e "\n${YELLOW}Pods:${NC}"
kubectl get pods -n $NAMESPACE

echo -e "\n${YELLOW}Acceso a servicios:${NC}"
echo "  - Frontend (web-react): $(kubectl get svc -n $NAMESPACE web-react -o jsonpath='{.status.loadBalancer.ingress[0].ip}') o localhost (si está en minikube)"
echo "  - Traefik Admin: http://localhost:8888"
echo "  - Prometheus: http://localhost:9090"
echo "  - Grafana: http://localhost:3000 (admin/admin)"
echo "  - Consul: http://localhost:8500"

echo -e "\n${GREEN}¡Deployment completado! ✓${NC}"
