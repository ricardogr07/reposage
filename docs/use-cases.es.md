# Casos de Uso

## Auditoría descriptiva

Corre `reposage report` en un repo para obtener un desglose legible:
lenguajes y frameworks detectados, resumen de dependencias, hipótesis de
arquitectura, y un checklist de calidad (tests, docs, CI, empaquetado, lint,
tipado). Útil antes de integrarte a un codebase desconocido, o como artefacto
adjunto en un PR.

Pasa `--agent-file AGENTS.md` para además escribir un brief accionable por un
agente, así un agente de código obtiene contexto del repo sin leer todo el
árbol primero.

## Calificación Seis Estándares

`reposage audit` califica un repo de 0 a 6 contra seis estándares de
preparación para producción, útil como gate de CI (`--fail-under N`) o
revisión de salud puntual:

0. **Reproducible**: entorno fijado, lockfile, determinismo con semilla.
1. **Legible**: estructura legible, nomenclatura, cobertura de docstrings.
2. **Estructurado**: capas claras, configuración externalizada (sin secretos en el código fuente).
3. **Probado**: un test suite real valida comportamiento y controla la calidad del modelo.
4. **Desplegado**: una ruta de despliegue, entorno aislado, CI/CD con gates.
5. **Responsable**: historial significativo, ownership, observabilidad.

### Repositorios de ciencia de datos / ML

El motor de Seis Estándares es consciente de DS/ML: los archivos Python se
clasifican por rol (`training`, `serving`, `pipeline`, `data`, `test`,
`other`) usando tokens de ruta, imports, y globs de configuración opcionales.
Varios checks cambian de comportamiento según el rol, por ejemplo un repo sin
modelo entrenado obtiene "no aplica" en vez de fallar el gate de calidad del
modelo. Ve el README del
[repositorio en GitHub](https://github.com/ricardogr07/reposage) para el
desglose completo y cómo fijar archivos mal clasificados.

## Integración con CI

![GitHub Actions descarga el repositorio, prepara Python, ejecuta RepoSage y produce un reporte o calificación.](ci.svg)

Agrega `.github/workflows/reposage.yml` para generar un reporte y una calificación de los Seis Estándares:

```yaml
name: RepoSage
on: [push, pull_request, workflow_dispatch]
permissions:
  contents: read
jobs:
  audit:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
        with:
          fetch-depth: 0
      - uses: actions/setup-python@v5
        with:
          python-version: '3.12'
      - uses: ricardogr07/reposage@v0.4.0
        with:
          version: '0.4.0'
          output: reposage-report.md
      - uses: actions/upload-artifact@v4
        with:
          name: reposage-report
          path: reposage-report.md
      - uses: ricardogr07/reposage/ds-audit@v0.4.0
        with:
          version: '0.4.0'
          fail-under: '4'
```

El reporte queda disponible como artefacto del workflow. `ds-audit` escribe anotaciones y una tarjeta de calificación en el resumen del job; `fail-under: '4'` hace fallar el job si la calificación es menor que 4 de 6. El historial completo permite evaluar las comprobaciones de historial. Para mayor reproducibilidad y seguridad de la cadena de suministro, fija las referencias de las acciones a SHA revisados. Las comprobaciones que ejecutan subprocesos están desactivadas por defecto.

### Ejemplo del portafolio

El [caso de estudio de RepoSage en el portafolio](https://ricardogr07.github.io/projects/reposage/) describe su uso para auditar repositorios del portafolio y evaluar proyectos desconocidos.

## Servidor MCP remoto

RepoSage también se distribuye como un servidor FastMCP que expone
`audit_repository` y `audit_standards` como herramientas remotas, así un
agente consciente de MCP puede auditar un repo por URL sin clonarlo
localmente. Ve [Arquitectura](architecture.es.md#despliegue-opcional) para la
ruta de despliegue.
