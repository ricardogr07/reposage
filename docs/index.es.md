# RepoSage

RepoSage es una herramienta de análisis de repositorios asistida por IA que
produce una auditoría técnica estructurada de una base de código. La
extracción estática va primero: sin llamadas a APIs, sin red, sin
dependencias en tiempo de ejecución salvo que pidas explícitamente
enriquecimiento con IA.

[:fontawesome-brands-github: Repositorio en GitHub](https://github.com/ricardogr07/reposage){ .md-button }
[:fontawesome-brands-python: Paquete en PyPI](https://pypi.org/project/reposage/){ .md-button }

## Qué hace

- **Reporte descriptivo** (`reposage report`): desglose de lenguajes, resumen
  de dependencias, hipótesis de arquitectura, checklist de calidad, puntos
  de riesgo.
- **Auditoría Seis Estándares** (`reposage audit`): califica un repo de 0 a 6
  contra los Seis Estándares de código listo para producción, ver
  [Casos de Uso](use-cases.es.md).
- **Enriquecimiento con IA opcional**: roles de módulos, puntos de deuda
  técnica, y top-5 mejoras, solo cuando pasas `--enrich`.

Ve [Inicio Rápido](quickstart.es.md) para instalarlo y correrlo, o
[Arquitectura](architecture.es.md) para la estructura del paquete y el flujo
de datos.
