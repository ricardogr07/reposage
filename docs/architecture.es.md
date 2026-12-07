# Arquitectura

RepoSage es un pipeline determinista de auditoría de repositorios con una capa
opcional de enriquecimiento con IA. El núcleo determinista tiene cero
dependencias en tiempo de ejecución; los proveedores de IA son extras
opcionales que se cargan solo cuando se solicitan.

---

## Estructura del paquete

```
src/reposage/
├── models.py          : árbol de dataclasses compartido (AuditReport y subtipos)
├── config.py          : dataclasses de configuración congeladas (ScanConfig, EnrichConfig)
├── pipeline.py        : orquestador principal: build_audit_report()
├── cli.py             : interfaz de línea de comandos (subcomandos report / run)
├── scan/
│   ├── filesystem.py  : recorrido recursivo de archivos con política de exclusión estable
│   ├── languages.py   : detección de señales de lenguaje y framework
│   ├── dependencies.py    : detección y despacho de manifiestos
│   ├── _dep_parsers.py    : parsers de manifiestos Python/JS/TS/Ruby/Go/Java/Rust
│   ├── _dep_parsers_dotnet.py : parsers de NuGet (.csproj, packages.config, Directory.Packages.props)
│   └── repo_meta.py       : nombre del proyecto, metadatos de control de versiones
├── analysis/
│   ├── architecture.py: detección de módulo principal, hipótesis de capas, heurísticas de módulo-dios
│   ├── quality.py     : checklist y puntaje de calidad de ingeniería
│   ├── risk.py        : síntesis de puntos de riesgo
│   └── tests.py       : helpers de detección de archivos de test
├── enrichment/
│   ├── provider.py    : Protocol EnrichmentProvider + despachador enrich_report()
│   ├── models.py      : dataclasses EnrichmentResult, ModuleRole, DebtItem, Improvement
│   ├── anthropic_provider.py : implementación con SDK de Anthropic (claude-opus por defecto)
│   ├── openai_provider.py    : implementación con SDK de OpenAI (gpt-4o-mini por defecto)
│   ├── classify_prompt.py    : prompt de clasificación de rol de módulo + JSON schema
│   ├── debt_prompt.py        : prompt de deuda técnica + JSON schema
│   └── synthesis_prompt.py   : prompt de top-mejoras + JSON schema
├── standards/
│   ├── models.py      : dataclasses CheckResult / StandardResult / StandardsReport
│   ├── config.py      : StandardsConfig + loader de [tool.reposage.audit] (exclude_globs, umbrales)
│   ├── context.py     : un recorrido de filesystem + parse AST + clasificación de rol, compartido por todos los checks
│   ├── pipeline.py    : build_standards_report(): corre los seis evaluadores, calcula la calificación 0-6
│   ├── s0_reproducible.py … s5_accountable.py : los checks de los seis estándares
│   ├── _secrets.py    : detección de credenciales para s2 (árbol, historial git, .env)
│   ├── _subproc.py    : helper de subprocesos con timeout estricto
│   └── _cli.py        : manejador del subcomando `audit`
├── reports/
│   ├── markdown.py    : renderer Markdown (con secciones de enriquecimiento opcionales)
│   ├── json_report.py : renderer JSON (con clave de enriquecimiento opcional)
│   ├── standards_markdown.py : tarjeta de calificación Markdown para la auditoría Seis Estándares
│   ├── standards_json.py     : renderizado JSON de la auditoría Seis Estándares
│   └── standards_github.py   : anotaciones de workflow-command de GitHub Actions para la auditoría
└── server/
    └── app.py         : servidor HTTP FastMCP que expone la herramienta audit_repository
```

---

## Flujo de datos

![El escaneo y análisis del repositorio producen un reporte, con enriquecimiento opcional de IA.](pipeline.svg)

```
Entrada: ruta de filesystem (CLI / herramienta MCP)
          │
          ▼
   pipeline.build_audit_report(root)
          │
          ├── scan.filesystem   → lista de FileRecord
          ├── scan.languages    → LanguageBreakdown, FrameworkSignals
          ├── scan.dependencies → DependencySummary
          ├── scan.repo_meta    → nombre del proyecto, info de VCS
          │
          ├── analysis.architecture → ArchitectureGuess
          ├── analysis.quality      → QualitySignals, puntaje de calidad
          └── analysis.risk         → RiskReport
          │
          ▼
     AuditReport  (árbol de dataclasses inmutable)
          │
          ├── [opcional] enrichment.provider.enrich_report(report, provider)
          │       └── AnthropicEnricher / OpenAIEnricher
          │               └── EnrichmentResult
          │
          ▼
   reports.markdown.render_markdown_report(report, enrichment?)
   reports.json_report.render_json_report(report, enrichment?)
          │
          ▼
   Salida: string (Markdown o JSON)
```

---

## Modelos de datos clave

Todos los modelos viven en `reposage/models.py` y usan
`@dataclass(slots=True)` para inmutabilidad y bajo overhead. El tipo de nivel
superior es:

```
AuditReport
├── inventory: RepoInventory       (archivos, lenguajes, manifiestos, nombre del proyecto)
├── architecture: ArchitectureGuess (módulos, capas, hotspots, candidatos a módulo-dios)
├── quality: QualitySignals        (items de checklist, puntaje 0-100)
├── risk: RiskReport               (puntos de riesgo con severidad y acciones sugeridas)
└── dependencies: DependencySummary (deps parseadas, ecosistemas, conteos)
```

Los resultados de enriquecimiento son un árbol separado en
`reposage/enrichment/models.py`:

```
EnrichmentResult
├── module_roles: list[ModuleRole]   (módulo → capa + responsabilidad)
├── debt_items:   list[DebtItem]     (título, severidad, borrador de issue de GitHub)
├── top_improvements: list[Improvement] (rankeadas, con estimación de esfuerzo)
└── model_id: str                    (qué modelo produjo el resultado)
```

---

## Restricciones de diseño

1. **Cero dependencias en tiempo de ejecución**: `src/reposage/` solo importa
   la librería estándar en el nivel superior. `anthropic`, `openai`, `mcp`, y
   `uvicorn` son extras opcionales detrás de imports perezosos dentro de sus
   módulos respectivos.

2. **Salidas deterministas**: dado el mismo estado de repositorio, se debe
   producir el mismo reporte Markdown o JSON en cada corrida. Sin timestamps,
   IDs aleatorios, ni orden no determinista en el pipeline del núcleo.

3. **Frontera de modelos fuertemente tipada**: los resultados de scan y
   análisis se comunican a través del árbol de dataclass `AuditReport`, no
   diccionarios sueltos. Esto hace explícita y refactorizable la frontera
   entre extracción y renderizado.

4. **Enriquecimiento agnóstico de proveedor**: `EnrichmentProvider` es un
   `Protocol` estructural. Cualquier clase con un método
   `enrich(report: AuditReport) -> EnrichmentResult` lo satisface sin heredar
   de una clase base.

5. **Aislamiento por extra**: el extra `ai` instala los SDKs de Anthropic y
   OpenAI; el extra `server` instala MCP y uvicorn. Ningún extra es
   requerido para el CLI ni el pipeline base de auditoría.

6. **Límite de 400 líneas por archivo**: ningún archivo fuente en
   `src/reposage/` puede exceder 400 líneas. Aplicado por `tox -e linecount`
   (`scripts/check_line_counts.py`). Cuando un archivo se acerca al límite,
   divídelo por responsabilidad en un módulo hermano.

---

## Fronteras de capas

| Capa | Módulos | Dependencias en tiempo de ejecución permitidas |
|---|---|---|
| dominio | `scan/`, `analysis/`, `models.py` | solo stdlib |
| aplicación | `pipeline.py`, `cli.py` | dominio |
| presentación | `reports/` | dominio, aplicación |
| enriquecimiento | `enrichment/` | dominio; `anthropic` / `openai` vía import perezoso |
| infraestructura | `server/`, `api/`, `security/` | todas las capas; `mcp` / `uvicorn` vía import perezoso |

La capa de dominio nunca debe importar de enriquecimiento ni de
infraestructura. Esto mantiene el pipeline de auditoría del núcleo ejecutable
sin ningún extra opcional instalado.

---

## Puntos de extensión

### Agregar un nuevo scanner de dependencias (ej., módulos Go, Swift)

Cargo (M12) y NuGet (M13) ya están implementados como ejemplos de este
patrón.

1. Si los nuevos parsers empujarían a `_dep_parsers.py` más allá de 400
   líneas, crea un archivo hermano (ej., `_dep_parsers_go.py`) y agrega los
   parsers ahí.
2. Agrega una función `_parse_<ecosistema>(path, relative_path)` que retorne
   `list[Dependency]`.
3. Agrega la constante del nombre de archivo de manifiesto en
   `dependencies.py` (ej., `_GO_MOD = "go.mod"`).
4. Extiende `_is_supported_manifest()` para reconocer el nuevo nombre de
   archivo.
5. Agrega una rama `elif` en el bloque de despacho dentro de
   `summarize_dependencies()`.

### Agregar un nuevo proveedor de enriquecimiento (ej., Google Gemini)

1. Crea `src/reposage/enrichment/gemini_provider.py` con una clase
   `GeminiEnricher`.
2. Implementa `enrich(self, report: AuditReport) -> EnrichmentResult`
   usando los mismos tres prompts de `classify_prompt`, `debt_prompt`, y
   `synthesis_prompt`.
3. Reutiliza `_parse_result()` de `anthropic_provider.py`, es agnóstico de
   proveedor.
4. Agrega `"gemini"` al bloque de despacho `enrich_provider` en
   `server/app.py` y extiende el patrón `OPENAI_API_KEY` / `ANTHROPIC_API_KEY`
   para `GEMINI_API_KEY`.
5. Agrega el SDK al extra `ai` en `pyproject.toml`.

### Agregar un nuevo formato de reporte (ej., HTML, SARIF)

1. Crea `src/reposage/reports/html.py` (o `sarif.py`) con una función
   `render_html_report(report, enrichment=None)`.
2. Agrega una rama `--format html` en `src/reposage/cli.py`.
3. Si se expone vía MCP, agrega un parámetro `format` a `audit_repository`
   en `server/app.py`.

---

## Estrategia de testing

Los tests están divididos por los extras que requieren:

| Comando | Qué testea | Extras necesarios |
|---|---|---|
| `pytest tests/` | Pipeline del núcleo, scan, análisis, modelos, CLI | ninguno |
| `tox -e ai` | Proveedores de enriquecimiento (SDK mockeado), prompts, renderers | `ai` |
| `tox -e server` | Capa HTTP del servidor MCP, `_clone`, validación de URL | `server` |
| `tox -e lint` | Lint de Ruff + check de formato | ninguno |
| `tox -e type` | Análisis estático mypy de `src/` | ninguno |
| `tox -e linecount` | Aplica el máximo de 400 líneas por archivo fuente | ninguno |

Los fixtures de pytest compartidos viven en `tests/conftest.py`. Los
repositorios fixture para tests de tipo integración están en
`tests/fixtures/`.

Los tests de enriquecimiento usan módulos SDK mockeados
(`patch.dict(sys.modules, ...)`) así que nunca hacen llamadas reales a APIs y
corren sin credenciales.

---

## Servidor MCP

`reposage.server.app` expone dos herramientas MCP: `audit_repository` (el
reporte descriptivo Markdown/JSON) y `audit_standards` (la tarjeta de
calificación Seis Estándares). Cada llamada:

1. Valida la URL HTTPS (rechaza credenciales embebidas, esquemas no-https).
2. Resuelve el token de autenticación: parámetro `token` → variable de
   entorno `GITHUB_TOKEN` → `None`.
3. Clona el repo con
   `git -c http.extraheader=Authorization: Basic <b64>` (el token nunca se
   embebe en la URL) en un directorio temporal nuevo.
4. Llama a `pipeline.build_audit_report()` o
   `standards.pipeline.build_standards_report()`, y opcionalmente
   `enrich_report()` para `audit_repository`.
5. Limpia el clon temporal al terminar.

El servidor es una app HTTP FastMCP sin estado (`stateless_http=True`),
segura para escalado horizontal.

---

## Despliegue (opcional)

El modo servidor tiene una ruta de despliegue opcional a Azure Container
Apps, completamente separada del caso de uso normal del CLI
(`pip install reposage`). La mayoría de usuarios nunca necesita esto: existe
para que el servidor MCP pueda correr como un endpoint remoto de larga
duración en vez de un proceso local.

- `terraform/` provisiona un Container App Environment, Log Analytics, y un
  Container App que escala a cero (`min_replicas = 0`, `max_replicas = 1`).
- `.github/workflows/deploy.yml` construye la imagen, la sube a GHCR, y
  actualiza el Container App vía Azure OIDC (solo `workflow_dispatch`).
- `REPOSAGE_ALLOWED_HOST` debe estar configurado con el FQDN desplegado; la
  protección contra DNS-rebinding de FastMCP de otro modo rechaza cualquier
  Host header que no sea `localhost`.

Ve [`terraform/backend.hcl.example`](https://github.com/ricardogr07/reposage/blob/main/terraform/backend.hcl.example)
para la configuración del backend y
[`terraform/variables.tf`](https://github.com/ricardogr07/reposage/blob/main/terraform/variables.tf)
para la lista completa de variables.
