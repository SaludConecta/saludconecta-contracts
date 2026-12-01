# Tokens de diseño y estados (guía de estilos del informe, 6.1, vigente)

## Colores
| Token | HEX | Uso |
|---|---|---|
| `primary` | `#0B5A8C` | Botones primarios, enlaces, encabezados |
| `primary-dark` | `#08436A` | Hover y pressed |
| `primary-light` | `#E6F0F7` | Seleccionado, cabecera del paciente |
| `secondary` | `#14A3A8` | Ilustraciones y gráficos (**no** para texto) |
| `secondary-dark` | `#0E7C80` | Texto o íconos turquesa |
| `secondary-light` | `#E3F5F5` | Fondo del asistente y de secciones informativas |
| `ink` | `#1F2933` | Texto principal |
| `text-muted` | `#52606D` | Texto secundario y procedencia |
| `border` | `#CBD2D9` | Bordes |
| `background` | `#F5F7FA` | Fondo general |
| `critical` | `#C62828` (fondo `#FBEAEA`) | Prioridad alta, alergias, errores, acciones destructivas, emergencia |
| `warning` | `#B45309` (fondo al 10 %) | Prioridad media, pendiente, fuente sin respuesta, por vencer |
| `success` | `#1E7D45` (fondo al 10 %) | Vigente, validado, integridad correcta |
| `info` | `#1D5FBF` (fondo al 10 %) | Prioridad baja, informativo |
| `inactive` | `#616E7C` (fondo al 10 %) | Vencido, revocado, inactivo |

Gráficos: serie principal en `primary`, secundaria en `secondary-dark` y banda de referencia en gris claro.

## Tipografía
| | Web (Inter) | Móvil (Atkinson Hyperlegible) |
|---|---|---|
| H1 / H2 / H3 | 24/32 · 20/28 · 16/24 (semibold) | 28/36 · 24/32 · 20/28 sp |
| Body / Small | 14/20 · 13/18 | 18/28 · 16/24 sp |
| Label | 14/20 medium | 18/24 sp medium |
| Caption (procedencia) | 12/16 | 16/22 sp |

Roboto Mono para documentos, identificadores y hashes. En las tablas web se usan cifras tabulares.

## Espaciado y forma
- Grilla de 8 px (paso de 4 px): 4, 8, 12, 16, 24, 32, 48, 64.
- Radios: 8 px en campos y botones, 12 px en tarjetas y 16 px en modales.
- Área táctil: 48×48 dp en móvil y 44×44 px en web.
- Campos: 40 px de alto en web y 56 dp en móvil, con la etiqueta siempre visible arriba.

## Estados → chip (ícono Material Symbols Rounded + texto + color)
| Entidad | Estado | Texto | Color | Ícono |
|---|---|---|---|---|
| Solicitud | PENDING / GRANTED / DENIED | Pendiente / Autorizada / Denegada | warning / success / critical | `schedule` / `task_alt` / `block` |
| Consentimiento | ACTIVE / por vencer (<48 h) / EXPIRED / REVOKED | Vigente / Por vencer / Vencido / Revocado | success / warning / inactive / inactive | `verified_user` / `schedule` / `history` / `block` |
| Autorización (búsqueda) | AUTHORIZED / PENDING / NONE / EMERGENCY_ACTIVE | Autorizado / Pendiente / Sin acceso / Emergencia activa | success / warning / inactive / critical | `verified_user` / `schedule` / `lock` / `emergency` |
| Alerta | HIGH / MEDIUM / LOW | Prioridad alta / media / baja | critical / warning / info | `warning` |
| Alerta (revisión) | NEW / REVIEWED | Nueva / Revisada | info / inactive | `fiber_new` / `task_alt` |
| Dato | VALIDATED / NOT_VALIDATED | Validado / No validado | success / warning | `task_alt` / `help` |
| Categoría | NOT_AVAILABLE / NOT_AUTHORIZED | No disponible / No autorizado | inactive / inactive | `cloud_off` / `lock` |
| Fuente | RESPONDED / UNAVAILABLE / UPDATING | Actualizada / Sin respuesta / Actualizando | success / warning / info | `database` / `sync_problem` / `sync` |
| Referencia | Con / sin contrarreferencia | Con contrarreferencia / Sin contrarreferencia | info / inactive | `swap_horiz` |
| Integridad | MATCH_ANCHORED / MATCH_PENDING_ANCHOR / MISMATCH / UNVERIFIABLE | Coincide / Coincide (pendiente de anclaje) / Discrepancia detectada / No se pudo verificar | success / info / critical / inactive | `fingerprint` |
| Acceso | EMERGENCY | Acceso de emergencia | critical | `emergency` |
| Cuenta | ACTIVE / INACTIVE / LOCKED | Activa / Inactiva / Bloqueada | success / inactive / warning | `person` |

## Textos clave
- Falta de datos (paciente): "Todavía no tenemos esta información de su establecimiento."
- Falta de datos (profesional): "No disponible: {fuente} no respondió ({fecha hora})."
- Límite del asistente: "No puedo dar diagnósticos ni indicar tratamientos. Consulte con su profesional de salud."
- Sin alertas: "No se detectaron alertas con las reglas actuales. Esto no descarta riesgos clínicos."
- Formatos: fecha `DD/MM/AAAA`, hora en 24 h y la unidad siempre junto al valor (`126 mg/dL`).
