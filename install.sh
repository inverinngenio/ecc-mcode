#!/usr/bin/env bash
# install.sh — instala el catalogo de ECC en MiniMax Code y/o ZCode.
#
#   ./install.sh                 # detecta las apps instaladas y las instala
#   ./install.sh --mcode         # solo MiniMax Code
#   ./install.sh --zcode         # solo ZCode
#   ./install.sh --dry-run       # muestra lo que haria sin tocar nada
#
# Que instala:
#
#   MiniMax Code (~/.minimax)
#     skills/<nombre>/SKILL.md      428 skills (327 de ECC + 99 comandos + la
#                                   skill propia de la politica MCP)
#     agents/<nombre>/              72 agentes: agent.md + config.yaml +
#                                   ecc-spec.md + .agent-instance-id
#     hooks.json                    27 handlers en 7 eventos (modo 600)
#     ecc-port/                     shim + runtime de hooks (autocontenido)
#
#   ZCode (~/.zcode)
#     skills/<nombre>/SKILL.md      329 skills
#     commands/<nombre>.md          99 comandos nativos
#     agents/<nombre>.md            72 subagentes
#     cli/config.json               25 handlers en 6 eventos
#     ecc-port/                     shim + runtime de hooks (autocontenido)
#
# No hace falta tener el checkout de ECC: el catalogo viene en `catalog/` y el
# runtime de hooks va vendorizado en `vendor/`.

set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CATALOG="$HERE/catalog"
MCODE_DIR="$HOME/.minimax"
ZCODE_DIR="$HOME/.zcode"

DO_MCODE=0
DO_ZCODE=0
DRY_RUN=0
COMPRESS=1

for arg in "$@"; do
  case "$arg" in
    --mcode) DO_MCODE=1 ;;
    --zcode) DO_ZCODE=1 ;;
    --all) DO_MCODE=1; DO_ZCODE=1 ;;
    --dry-run) DRY_RUN=1 ;;
    --no-compress) COMPRESS=0 ;;
    -h|--help) sed -n '2,30p' "$0"; exit 0 ;;
    *) echo "opcion desconocida: $arg" >&2; exit 2 ;;
  esac
done

if [ "$DO_MCODE" = "0" ] && [ "$DO_ZCODE" = "0" ]; then
  [ -d "$MCODE_DIR" ] && DO_MCODE=1
  [ -d "$ZCODE_DIR" ] && DO_ZCODE=1
  if [ "$DO_MCODE" = "0" ] && [ "$DO_ZCODE" = "0" ]; then
    # No hay ninguna app instalada todavia. Se instala en las dos: es lo que
    # promete el comando sin argumentos, y una app que se instale despues
    # recogera el catalogo sin trabajo extra.
    DO_MCODE=1
    DO_ZCODE=1
    echo "Ninguna app detectada en este equipo: instalo en las dos."
    echo "Usa --mcode o --zcode para instalar solo en una."
    echo
  fi
fi

if [ ! -d "$CATALOG/mcode" ] && [ ! -d "$CATALOG/zcode" ]; then
  echo "ERROR: no existe $CATALOG. Este repositorio no trae el catalogo;" >&2
  echo "  generalo con: <este repo>/tools/build.sh   (necesita el checkout de ECC)" >&2
  exit 2
fi

# Precondiciones. Sin esto, un python3 que no esta en el PATH falla a mitad
# de la instalacion y con un mensaje que no dice nada util.
if ! command -v python3 >/dev/null 2>&1; then
  echo "ERROR: no se encuentra python3 en el PATH." >&2
  echo "  El instalador lo necesita. En macOS: xcode-select --install" >&2
  exit 1
fi
if ! command -v node >/dev/null 2>&1; then
  echo "AVISO: no se encuentra node en el PATH." >&2
  echo "  El catalogo se instala igual, pero los hooks no podran ejecutarse." >&2
  echo "  MiniMax Code y ZCode ya lo traen consigo, asi que esto es raro." >&2
  echo
fi

echo "════════════════════════════════════════════════════════════"
echo " ECC -> MiniMax Code / ZCode"
echo "════════════════════════════════════════════════════════════"
echo "  catalogo: $CATALOG"
echo "  destino : $([ "$DO_MCODE" = "1" ] && printf '%s ' "$MCODE_DIR")$([ "$DO_ZCODE" = "1" ] && printf '%s ' "$ZCODE_DIR")"
echo

if [ "$DRY_RUN" = "1" ]; then
  echo "DRY-RUN: no se toca nada."
  [ -d "$CATALOG/mcode" ] && echo "  MCode: $(find "$CATALOG/mcode/skills" -maxdepth 1 -mindepth 1 -type d | wc -l | tr -d ' ') skills, $(python3 -c "import json;print(len(json.load(open('$CATALOG/mcode/agents.json'))))") agentes, $(python3 -c "import json;d=json.load(open('$CATALOG/mcode/hooks.json'));print(sum(len(g['hooks']) for gs in d['hooks'].values() for g in gs))") handlers"
  [ -d "$CATALOG/zcode" ] && echo "  ZCode: $(find "$CATALOG/zcode/skills" -maxdepth 1 -mindepth 1 -type d | wc -l | tr -d ' ') skills, $(find "$CATALOG/zcode/commands" -maxdepth 1 -type f -name '*.md' | wc -l | tr -d ' ') comandos, $(find "$CATALOG/zcode/agents" -maxdepth 1 -type f -name '*.md' | wc -l | tr -d ' ') agentes"
  exit 0
fi

# ── MiniMax Code ─────────────────────────────────────────────────────────────
if [ "$DO_MCODE" = "1" ] && [ -d "$CATALOG/mcode" ]; then
  echo "── MiniMax Code ──"
  ECC_PORT_DIST="$CATALOG" "$HERE/tools/install.sh" "$MCODE_DIR/skills" install >/dev/null
  echo "  skills   : $(find "$MCODE_DIR/skills" -maxdepth 1 -mindepth 1 -type d | wc -l | tr -d ' ')"

  python3 "$HERE/tools/install_mcode_agents.py" --agents "$MCODE_DIR/agents" --dist "$CATALOG/mcode"
  python3 "$HERE/tools/install_mcode_hooks.py"  --data-dir "$MCODE_DIR" --dist "$CATALOG/mcode"

  if [ "$COMPRESS" = "1" ]; then
    python3 "$HERE/tools/compress_descriptions.py" --skills "$MCODE_DIR/skills" --max-chars 180 | head -6 || true
  fi
  python3 "$HERE/tools/apply_mcp_policy.py" --skills "$MCODE_DIR/skills" --agents "$MCODE_DIR/agents"
  echo
fi

# ── ZCode ────────────────────────────────────────────────────────────────────
if [ "$DO_ZCODE" = "1" ] && [ -d "$CATALOG/zcode" ]; then
  echo "── ZCode ──"
  ECC_PORT_DIST="$CATALOG" "$HERE/tools/install_zcode.sh" "$ZCODE_DIR" install
  python3 "$HERE/tools/apply_mcp_policy.py" --skills "$ZCODE_DIR/skills" --agents "$ZCODE_DIR/agents"
  echo
fi

# ── Comprobacion ─────────────────────────────────────────────────────────────
# Solo se comprueban las apps que se acaban de instalar: el doctor avisa de
# lo que falte, y no tiene sentido quejarse de una app que no toca.
DOCTOR_ARGS=()
[ "$DO_MCODE" = "1" ] && DOCTOR_ARGS+=(--mcode "$MCODE_DIR")
[ "$DO_ZCODE" = "1" ] && DOCTOR_ARGS+=(--zcode "$ZCODE_DIR")
python3 "$HERE/tools/doctor.py" "${DOCTOR_ARGS[@]}" || true

cat <<'EOF'

Listo. Para que las apps recojan el catalogo:

  MiniMax Code  -> reinicia la app (o abre una sesion nueva).
  ZCode         -> reinicia la app.

El catalogo queda disponible sin activar nada: el agente carga la skill que
necesite cuando la necesita.

Comprobacion en cualquier momento:

  python3 <este repo>/tools/doctor.py
EOF
