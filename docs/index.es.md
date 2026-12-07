# RepoSage

RepoSage es una herramienta de análisis de repositorios asistida por IA que
produce una auditoría técnica estructurada de una base de código. La
extracción estática va primero: sin llamadas a APIs, sin red, sin
dependencias en tiempo de ejecución salvo que pidas explícitamente
enriquecimiento con IA.

## Inicio rápido

```bash
pip install reposage

# Reporte legible en Markdown (stdout)
reposage run /ruta/al/repo

# Califica un repo de 0 a 6 contra los Seis Estándares de código listo para producción
reposage audit /ruta/al/repo
```

## Dónde seguir

- [Repositorio en GitHub](https://github.com/ricardogr07/reposage): README
  completo, referencia del CLI, uso de la GitHub Action.
- [Arquitectura](https://github.com/ricardogr07/reposage/blob/main/docs/architecture.md):
  estructura del paquete, flujo de datos y la ruta opcional de despliegue en
  Azure para el modo servidor MCP.
