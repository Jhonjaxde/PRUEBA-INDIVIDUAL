#!/bin/bash

# Script para limpiar el despliegue de BookStore en Kubernetes

set -e

NAMESPACE="bookstore"
RED='\033[0;31m'
YELLOW='\033[1;33m'
GREEN='\033[0;32m'
NC='\033[0m' # No Color

echo -e "${RED}================================"
echo "BookStore Kubernetes Cleanup"
echo "================================${NC}\n"

# Confirmación
read -p "¿Estás seguro de que deseas eliminar el namespace $NAMESPACE? (y/N) " -n 1 -r
echo
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo "Cleanup cancelado"
    exit 1
fi

echo -e "${YELLOW}Eliminando namespace y todos los recursos...${NC}"
kubectl delete namespace $NAMESPACE --ignore-not-found=true

echo -e "${GREEN}✓ Namespace eliminado${NC}"
echo -e "${GREEN}¡Cleanup completado! ✓${NC}"
