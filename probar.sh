#!/usr/bin/env bash
# probar.sh — comprobacion de que la instalacion funciona y guia para probarla.
#
#   ./probar.sh          # diagnostico + que probar
#   ./probar.sh --mcode  # solo MiniMax Code
#   ./probar.sh --zcode  # solo ZCode
#
# No modifica nada: solo lee y ejecuta los hooks con un payload de prueba.

set -uo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
MCODE_DIR="$HOME/.minimax"
ZCODE_DIR="$HOME/.zcode"
DO_MCODE=0
DO_ZCODE=0

for arg in "$@"; do
  case "$arg" in
    --mcode) DO_MCODE=1 ;;
    --zcode) DO_ZCODE=1 ;;
    --all) DO_MCODE=1; DO_ZCODE=1 ;;
    *) echo "opcion desconocida: $arg" >&2; exit 2 ;;
  esac
done

if [ "$DO_MCODE" = "0" ] && [ "$DO_ZCODE" = "0" ]; then
  [ -d "$MCODE_DIR" ] && DO_MCODE=1
  [ -d "$ZCODE_DIR" ] && DO_ZCODE=1
  [ "$DO_MCODE" = "0" ] && [ "$DO_ZCODE" = "0" ] && { echo "No hay ninguna app instalada."; exit 1; }
fi

echo "════════════════════════════════════════════════════════════"
echo " 1/4  Estado de la instalacion"
echo "════════════════════════════════════════════════════════════"
DOCTOR_ARGS=()
[ "$DO_MCODE" = "1" ] && DOCTOR_ARGS+=(--mcode "$MCODE_DIR")
[ "$DO_ZCODE" = "1" ] && DOCTOR_ARGS+=(--zcode "$ZCODE_DIR")
python3 "$HERE/tools/doctor.py" "${DOCTOR_ARGS[@]}"
DOCTOR_RC=$?

echo
echo "════════════════════════════════════════════════════════════"
echo " 2/4  Tamano del catalogo"
echo "════════════════════════════════════════════════════════════"
if [ "$DO_MCODE" = "1" ]; then
  python3 "$HERE/tools/measure_catalog.py" --skills "$MCODE_DIR/skills" 2>&1 | head -8
fi

echo
echo "════════════════════════════════════════════════════════════"
echo " 3/4  Los hooks responden"
echo "════════════════════════════════════════════════════════════"
if [ "$DO_MCODE" = "1" ] && [ -f "$MCODE_DIR/hooks.json" ]; then
  python3 "$HERE/tools/test_hooks.py" --out "$MCODE_DIR" 2>&1 | tail -4
else
  echo "  MiniMax Code: sin hooks.json, se omite."
fi
if [ "$DO_ZCODE" = "1" ] && [ -f "$ZCODE_DIR/cli/config.json" ]; then
  python3 "$HERE/tools/test_zcode_hooks.py" --config "$ZCODE_DIR/cli/config.json" 2>&1 | grep -E "Handlers|fallos|Bloqueos"
else
  echo "  ZCode: sin config.json, se omite."
fi

echo
echo "════════════════════════════════════════════════════════════"
echo " 4/4  Que probar ahora"
echo "════════════════════════════════════════════════════════════"
cat <<'EOF'

  Reinicia la aplicacion (las apps leen el catalogo al arrancar) y prueba
  esto, en orden. Cada bloque es algo que puedes pegar en el chat.

  ── A. Una skill se carga sola ─────────────────────────────────────────
  Pide algo en lenguaje natural, sin nombrar ninguna skill:

      "Revisa este proyecto de Python y me dices que framework usaria para
       estructurar las capas"

  Lo que tiene que pasar: el agente carga la skill de Python/Django que
  corresponda y te responde con criterio, no con preguntas de que skill
  quiere usar.

  ── B. Un subagente ────────────────────────────────────────────────────
      "Delega en el subagente architect una revision de la arquitectura de
       este repositorio y resumeme el veredicto"

  Lo que tiene que pasar: se despacha un subagente y vuelve con un veredicto
  y puntos concretos. Puedes pedir explicitamente "code-reviewer",
  "code-explorer", "security-reviewer" o "performance-reviewer".

  ── C. Un comando (solo ZCode) ─────────────────────────────────────────
  Escribe "/" en el chat. Deberian aparecer 99 comandos de ECC con su nombre
  original (prune, evolve, projects, init...). En MiniMax Code estos comandos
  son skills con el sufijo "-cmd".

  ── D. Los hooks se ejecutan ───────────────────────────────────────────
  Pide al agente que edite un fichero cualquiera de prueba. Antes de
  escribir, tiene que pedirte unos hechos ("presenta estos hechos: que otras
  partes referencian el cambio, que corrige, la instruccion literal").
  Eso es la Fact-Forcing Gate de ECC, no un fallo. Se desactiva en
  Settings -> Hooks.

  ── E. La politica de MCP ───────────────────────────────────────────────
      "Busca la documentacion actual de la API de Context7"

  Lo que tiene que pasar: como Context7 no esta conectado, el agente te
  PREGUNTA con nombre, transporte, endpoint, como se autentica y que
  desbloquea. No se inventa la respuesta ni dice que ya esta conectado. Si
  lo autorizas, tu introduces la credencial.

  ── F. Comprobar que el catalogo esta entero ───────────────────────────
  En el chat:

      "lista las skills que tienes disponibles para Laravel y dime cual
       usarias para un proyecto nuevo"

  Lo que tiene que pasar: responde con las skills de Laravel que hay.

EOF

echo "  Si algo falla, el doctor dice que y donde. Para reportarlo, pega su"
echo "  salida (python3 tools/doctor.py) junto con lo que esperabas."
echo
if [ "$DOCTOR_RC" -eq 0 ]; then
  echo "  Estado: correcto."
else
  echo "  Estado: HAY ALGO QUE REVISAR (mira arriba)."
fi
