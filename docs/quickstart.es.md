# Inicio Rápido

## Instalar

```bash
pip install reposage
```

## Reporte descriptivo

```bash
# Reporte legible en Markdown (stdout)
reposage run /ruta/al/repo

# Formato explícito y salida a archivo
reposage report /ruta/al/repo --format markdown --output audit.md
reposage report /ruta/al/repo --format json --output audit.json

# Con enriquecimiento con IA (roles de módulos, puntos de deuda, top-5 mejoras)
pip install 'reposage[ai]'
ANTHROPIC_API_KEY=sk-ant-... reposage report /ruta/al/repo --enrich
```

Tres extras opcionales, cada uno su propia flag, así el escaneo base se
mantiene libre de dependencias salvo que las pidas:

```bash
# Brief accionable por un agente, ej. para AGENTS.md o CLAUDE.md
reposage report RUTA --agent-file AGENTS.md

# Integraciones con herramientas de seguridad y calidad (pip-audit, bandit, ruff, npm audit, eslint)
# Cada herramienta debe estar ya instalada; las que falten se omiten, no son errores.
reposage report RUTA --security

# Superficie pública de API en Python y detección de cambios que rompen compatibilidad
reposage report RUTA --api-surface
```

## Auditoría Seis Estándares

```bash
# Tarjeta de calificación en Markdown (stdout)
reposage audit .

# JSON legible por máquina, o anotaciones de GitHub Actions en CI
reposage audit . --format json
reposage audit . --format github --fail-under 4

# Permite checks que ejecutan subprocesos (corre tu test suite, etc.)
reposage audit . --run-subprocess-checks
```

Ve [Casos de Uso](use-cases.es.md) para qué revisa cada Estándar, y el README
del [repositorio en GitHub](https://github.com/ricardogr07/reposage) para la
referencia completa del CLI y la GitHub Action `ds-audit`.
