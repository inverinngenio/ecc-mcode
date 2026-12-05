# Cómo probarlo

Cinco minutos, seis comprobaciones. Cada una dice **qué pegar**, **qué tiene
que pasar** y **qué significa si no pasa**.

Antes de empezar: **reinicia la aplicación**. Las apps leen el catálogo al
arrancar, así que hasta que no reinicies no verás nada nuevo.

Para el diagnóstico automático:

```bash
./probar.sh
```

Ese script no modifica nada: comprueba el estado de la instalación, mide el
catálogo y ejecuta los hooks con un payload de prueba. Al final te imprime
esta misma guía en la terminal.

---

## A. Una skill se carga sola

Pega esto en el chat:

```text
Revisa este proyecto de Python y dime qué framework usaría para estructurar
las capas
```

**Lo que tiene que pasar:** el agente carga la skill de Python/Django que
corresponda y responde con criterio, sin preguntarte qué skill quiere usar.

**Si falla:** si te pide datos que no necesitas o responde de forma genérica, la
skill no se está cargando. Comprueba con el doctor.
está cargando. Comprueba con el doctor.

## B. Un subagente

```text
Delega en el subagente architect una revisión de la arquitectura de este
repositorio y resúmeme el veredicto
```

**Lo que tiene que pasar:** se despacha un subagente y vuelve con un veredicto
y puntos concretos.

Los 72 subagentes cubren, entre otros: `architect`, `code-reviewer`,
`code-explorer`, `security-reviewer`, `performance-reviewer`,
`test-writer`, `python-pro`, `laravel-pro`, `devils-advocate`,
`code-simplifier`.

**Si falla:** pide el subagente por su nombre, sin decir "delega en…":
`code-reviewer`, revisa los cambios de esta rama.

## C. Los comandos (ZCode)

Escribe `/` en el chat.

**Lo que tiene que pasar:** aparecen **99 comandos** de ECC con su nombre
original: `prune`, `evolve`, `projects`, `init`, `plan`, `review`…

En MiniMax Code no hay comandos nativos, así que los mismos 99 se instalaron
como skills con el sufijo `-cmd` (`code-review-cmd`, `orch-build-mvp-cmd`,
`plan-canvas-cmd`…). Los 13 que colisionaban con el nombre de una skill
existente son los únicos con ese sufijo.

## D. Los hooks se ejecutan

Pide al agente que edite un fichero de prueba:

```text
Añade un comentario al principio de README.md explicando qué es este proyecto
```

**Lo que tiene que pasar:** antes de escribir, el agente te pide presentar unos
hechos:

> Before editing …, present these facts: 1. List other docs or code that
> reference the section being changed… 2. State what the change corrects or
> adds… 3. Quote the user's current instruction verbatim

Eso es la **Fact-Forcing Gate** de ECC. **No es un fallo**: es el mecanismo que
obliga a que el agente se entere de lo que toca antes de tocarlo.

**Si te molesta:** Settings → Hooks → Global, y desactívala. Se puede
reactivar cuando quieras.

Los otros hooks son menos visibles: cuentan tokens, miden el coste de la
sesión, avisan de ficheros de documentación que se modifican, y capturan el
estado al terminar.

## E. La política de MCP

```text
Busca la documentación actual de la API de Context7
```

**Lo que tiene que pasar:** como Context7 **no** está conectado, el agente te
pregunta con los datos concretos:

- nombre del servidor
- transporte (`streamable-http`)
- endpoint (`https://mcp.context7.com/mcp`)
- cómo se autentica (OAuth en el navegador, sin API key)
- qué parte de la tarea desbloquea

**Y no debe:** inventarse la respuesta de la documentación, ni decir que el
servidor "ya está conectado" solo porque la configuración existe.

Si lo autorizas, el agente lo configura y tú introduces la credencial. Después
te reporta por separado **configuración** (está declarado y habilitado) y
**conectividad** (las herramientas responden). Si no lo comprueba, te lo dice.

Esta es la diferencia entre este port y el catálogo de ECC tal cual: aquí los
servidores MCP se piden cuando hacen falta, no se presuponen.

## F. El catálogo está entero

```text
Lista las skills que tienes disponibles para Laravel y dime cuál usarías
para un proyecto nuevo
```

**Lo que tiene que pasar:** responde con las skills de Laravel que hay
(`laravel-patterns`, `laravel-security`, `laravel-testing`, `php-reviewer`…).

**Y con el catálogo completo son 428 skills.** Para ver cuántas hay ahora
mismo:

```bash
python3 tools/measure_catalog.py --skills ~/.minimax/skills
```

---

## Si algo no va

### El doctor

```bash
python3 tools/doctor.py
```

Debe salir `0 errores, 0 avisos`. Si no, dice exactamente qué y dónde. Los
motivos habituales:

| Lo que dice | Qué hacer |
| --- | --- |
| `no encuentra <app>` | Esa app no está instalada en tu equipo. No es un error. |
| `handler apunta a <fichero>, que no existe` | Se movió `~/.minimax/ecc-port/`. Vuelve a lanzar `./install.sh`. |
| `el checkout de ECC en <ruta> no existe` | El runtime quedó apuntando a un checkout antiguo. `./install.sh` lo corrige. |
| `skill <X> sin descripcion` | El árbol quedó a medias. `./install.sh`. |

### Revertirlo todo

```bash
./desinstalar.sh
```

Deja las aplicaciones como estaban: borra las skills, los comandos, los
agentes y los hooks de este catálogo, y no toca nada más.

### Actualizar

```bash
cd ~/ecc-mcode
git pull
./install.sh
```

### Recortar el catálogo

```bash
./tools/apply_profiles.sh core    # 209 skills en vez de 428, la mitad de tokens
./tools/apply_profiles.sh all     # volver a todo
```

Es reversible: solo mueve directorios entre `~/.minimax/skills` y
`~/.minimax/skills-library`, nunca borra.

---

## Cómo reportar un problema

Pega en el issue del repo:

1. La salida de `python3 tools/doctor.py`.
2. Qué esperabas y qué pasó.
3. Tu sistema (`sw_vers` en macOS) y la versión de la app.

Si el problema es una skill concreta, di su nombre: está en el primer
frontmatter de `~/.minimax/skills/<nombre>/SKILL.md`.
