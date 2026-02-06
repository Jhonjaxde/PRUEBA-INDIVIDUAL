# app-react

Módulo backend para la aplicación app-react basado en Quarkus.

## Descripción

Esta es una aplicación Quarkus que proporciona APIs REST para la funcionalidad de app-react.

## Compilación

```bash
gradle build
```

## Ejecución

```bash
gradle quarkusDev
```

## Docker

### JVM Image
```bash
docker build -f src/main/docker/Dockerfile.jvm -t app-react:latest .
```

### Micro Image
```bash
docker build -f src/main/docker/Dockerfile -t app-react:latest .
```
