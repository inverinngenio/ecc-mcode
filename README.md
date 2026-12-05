# ECC para MiniMax Code y ZCode

**Fork de [ECC](https://github.com/affaan-m/ECC) orientado a MiniMax Code y
ZCode.** Trae el catálogo completo de ECC —328 skills, 99 comandos, 72 agentes
y 27 hooks— convertido al formato que entienden esas dos aplicaciones.

No hay que activar nada. El agente carga la skill que necesita cuando la
necesita.

> Es un fork *de distribución*: el contenido viene de ECC (MIT, © 2026 Affaan
> Mustafa) y se regenera desde upstream, de modo que se actualiza con un
> `git pull` y el cambio queda auditable. Lo que se adapta es la **superficie
> de instalación** —dónde vive cada cosa, cómo se llaman las herramientas, cómo
> se declaran los agentes y los hooks—, no el contenido de las skills. El
> desglose exacto de qué es de ECC y qué es de este repo está en
> [`NOTICE.md`](NOTICE.md).

## Instalar pegando un bloque en MiniMax Code

La forma más rápida: **copia este bloque en el chat de MiniMax Code y
envíalo**. El agente clona, instala y comprueba por ti.

```text
Instala el catálogo de ECC para MiniMax Code y ZCode.

1. Clona https://github.com/inverinngenio/ecc-mcode.git en ~/ecc-mcode.
   Si el directorio ya existe, entra y ejecuta `git pull` en lugar de clonar.
2. Ejecuta ~/ecc-mcode/install.sh. Detecta MiniMax Code y ZCode e instala en
   las que encuentre; si no encuentra ninguna, instala en las dos.
3. Ejecuta `python3 ~/ecc-mcode/tools/doctor.py` y comprueba que dice
   "0 errores, 0 avisos". Si reporta algún error, arréglalo y vuelve a
   comprobarlo.
4. Al terminar, dime cuántas skills, comandos, agentes y hooks se han
   instalado en cada aplicación y avísame de que tengo que reiniciar la
   aplicación para que recoja el catálogo.

No borres nada fuera de lo que instala ese script, y no reinicies las
aplicaciones por tu cuenta.
```

Más detalle, troubleshooting y actualización en
[`INSTALAR-EN-MCODE.md`](INSTALAR-EN-MCODE.md).

## Qué necesitas antes

- **MiniMax Code** (<https://agent.minimax.io>) o **ZCode** (<https://zcode.z.ai>).
  Con al menos una de las dos instalada.
- **Node.js**: lo necesitan los hooks. Las dos apps ya lo traen consigo, así
  que normalmente no hay que hacer nada.
- **git** y **python3**: solo para clonar y para instalar.

No hace falta clonar ECC ni tener Node aparte.

## Instalar desde la terminal

```bash
git clone https://github.com/inverinngenio/ecc-mcode.git
cd ecc-mcode
./install.sh
```

El instalador detecta qué apps tienes e instala solo en esas. Si no encuentra
ninguna, instala en las dos (una app que instales después recogerá el
catálogo sin trabajo extra).

```bash
./install.sh --mcode     # solo MiniMax Code
./install.sh --zcode     # solo ZCode
./install.sh --dry-run   # ver qué haría sin tocar nada
```

## Reiniciar y comprobar

Reinicia la aplicación para que recoja el catálogo. Para saber si todo está
en su sitio:

```bash
python3 tools/doctor.py
```

Debe salir `0 errores, 0 avisos`. Si algo no cuadra, el doctor dice qué y
dónde.

## Probarlo

Hay una guía completa con seis comprobaciones, qué pegar en el chat y qué
tiene que pasar en cada una:

- [`PROBAR.md`](PROBAR.md) — la guía, para leer.
- `./probar.sh` — el diagnóstico automático, que además imprime la guía en la
  terminal. No modifica nada.

## El primer día

- **Habla normal.** Pide lo que necesites y el agente carga la skill
  correspondiente. No hay que escribir el nombre de la skill ni activarla.
- **En ZCode**, los 99 comandos de ECC están en el menú `/` con su nombre
  original.
- **Los hooks se ejecutan solos.** El más visible es la *Fact-Forcing Gate*:
  antes de editar un fichero, te pide presentar unos hechos (qué otras partes
  lo referencian, qué corrige el cambio, tu instrucción literal). Es el
  comportamiento de ECC, no un fallo. Se desactiva en Settings → Hooks.
- **Si una tarea necesita un servidor MCP** (Context7, por ejemplo), el
  agente te lo pide en ese momento, con el nombre, el transporte, el endpoint
  y qué desbloquea. La credencial la introduces tú.

## Desinstalar

```bash
./desinstalar.sh
```

Deja las apps como estaban: borra las skills, los comandos, los agentes y los
hooks de este catálogo, y no toca nada más.

---

## Qué se instala

| | MiniMax Code (`~/.minimax`) | ZCode (`~/.zcode`) |
| --- | --- | --- |
| Skills | 428 en `skills/` | 329 en `skills/` |
| Comandos | (vienen como skills: `*-cmd`) | 99 nativos en `commands/` |
| Agentes | 72 en `agents/` | 72 subagentes en `agents/` |
| Hooks | 27 en `hooks.json` (7 eventos) | 25 en `cli/config.json` (6 eventos) |
| Runtime de hooks | `ecc-port/` (autocontenido) | `ecc-port/` (autocontenido) |

Los 13 comandos de ECC cuyo nombre choca con una skill de ECC reciben el
sufijo `-cmd` (`code-review-cmd`, `orch-build-mvp-cmd`, `plan-canvas-cmd`, …).

En ZCode los 99 comandos **siguen siendo comandos**, con su nombre original y
su `allowed-tools`: ZCode ya habla el idioma de Claude Code, así que ahí no
hace falta traducir nada.

El runtime de hooks va vendorizado (`vendor/ecc-runtime/`), de modo que la
instalación **no necesita el checkout de ECC** ni depende de dónde esté
clonado este repo.

## Comprobación

```bash
python3 tools/doctor.py
```

Verifica skills, agentes, hooks y rutas, y avisa de lo que haya quedado
apuntando a un sitio que ya no existe. Es la forma de saber si la
instalación está sana sin tener que leer los logs de la aplicación.

## Los servidores MCP se piden cuando hacen falta

El catálogo de ECC da por hecho que ciertos servidores MCP —Context7,
principalmente— ya están conectados. Si no lo están, el agente tiene dos
salidas malas: fingir la salida de una herramienta que no tiene, o fallar en
silencio.

Este port instala una skill propia, [`mcp-on-demand`](port-skills/mcp-on-demand/SKILL.md),
que entrena al agente para que:

1. compruebe la configuración MCP real antes de dar por hecho nada;
2. pida al usuario que autorice el servidor que le falta, indicando nombre,
   transporte, endpoint, autenticación y qué desbloquea;
3. lo configure (la credencial la introduce el usuario, no el agente);
4. reporte **configuración y conectividad por separado**, y
5. vuelva a la tarea.

Los datos de cada proveedor están en [`profiles/mcp-providers.yaml`](profiles/mcp-providers.yaml),
y las skills que dependen de uno llevan la regla inyectada.

**Context7 no viene conectado.** Cuando una tarea lo necesite, el agente te
lo preguntará en ese momento.

## Recortar el catálogo

Instalar todo es lo recomendado, pero se puede reducir:

```bash
python3 tools/classify_profiles.py          # reparte las skills en perfiles
./tools/apply_profiles.sh core              # solo el nucleo (209 skills)
./tools/apply_profiles.sh stack laravel    # nucleo + un stack
./tools/apply_profiles.sh all              # volver a instalar todo
```

Los perfiles son YAML editable en [`profiles/`](profiles/), no una heurística
opaca. La operación es reversible: `apply_profiles.sh` solo mueve directorios
entre `~/.minimax/skills` y `~/.minimax/skills-library`, nunca borra.

El coste en contexto se recorta por longitud, no por alcance: las descripciones
se comprimen a 180 caracteres conservando el disparador. Medido:

| | skills | tokens de catálogo por turno |
| --- | --- | --- |
| Todo | 428 | ~21 000 |
| Solo `core` | 209 | ~10 000 |
| `core` + un stack | 209 + stack | ~10 000 + stack |

El runtime aplica además su propio presupuesto, así que la cifra real inyectada
es menor que la de esta tabla.

## Para quien quiera regenerarlo desde upstream

Este repositorio no **es** un fork de ECC: el catálogo se regenera desde el
upstream, de modo que subir de versión es un `git pull` y un diff auditable.

```bash
git clone https://github.com/affaan-m/ECC.git
cp profiles/paths.yaml profiles/paths.local.yaml
$EDITOR profiles/paths.local.yaml     # ecc_root: /ruta/a/ECC
./tools/build.sh --install
```

El build:

1. convierte el catálogo completo (`dist/`),
2. valida contra las reglas del runtime de cada aplicación,
3. pasa el linter oficial de MiniMax Code sobre `dist/` **y sobre el árbol
   instalado** (si falta el linter, el build falla en vez de omitirlo),
4. instala en ambas aplicaciones,
5. refresca `catalog/`, que es lo que se versiona.

Para regenerar solo el catálogo, sin instalar:

```bash
./tools/build.sh
```

## Documentación

- [`INSTALAR-EN-MCODE.md`](INSTALAR-EN-MCODE.md) — el bloque para pegar en
  MiniMax Code, qué esperar, troubleshooting y cómo actualizar.
- [`docs/port-tecnico.md`](docs/port-tecnico.md) — el mapeo completo: qué se
  traduce y cómo, los números medidos, el shim de hooks, el presupuesto por
  evento, las diferencias entre MCode y ZCode y qué queda fuera del port.
- [`NOTICE.md`](NOTICE.md) — qué parte de cada fichero viene de ECC y qué es
  trabajo de este fork.

## Licencia

MIT. Ver [`LICENSE`](LICENSE) y [`NOTICE.md`](NOTICE.md).

El catálogo, los agentes y el runtime de hooks son obra de
[Affaan Mustafa y los colaboradores de ECC](https://github.com/affaan-m/ECC),
bajo licencia MIT. Este repositorio no está afiliado con ECC ni con MiniMax.
