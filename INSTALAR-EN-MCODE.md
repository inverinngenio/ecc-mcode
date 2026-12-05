# Instalar desde MiniMax Code

La forma más rápida de instalarlo es **copiar y pegar un bloque de texto en
MiniMax Code**. El agente hace todo: clona, instala y comprueba.

## El bloque

Copia esto tal cual en el chat de MiniMax Code y envíalo:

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

## Qué va a pasar

El agente ejecuta tres cosas y te devuelve un resumen:

| Paso | Qué hace | Dónde |
| --- | --- | --- |
| Clonar | baja el repo (25 MB) | `~/ecc-mcode` |
| Instalar | skills, agentes, hooks y comandos | `~/.minimax` y `~/.zcode` |
| Comprobar | el doctor verifica rutas, hooks y agentes | `tools/doctor.py` |

El resultado esperado es:

```
  ok  todo en orden

  0 errores, 0 avisos
```

**Reinicia la aplicación** al final: las apps leen el catálogo al arrancar, así
que hasta que no reinicies no verás las skills nuevas.

## Y ahora, probarlo

```bash
~/ecc-mcode/probar.sh
```

Comprueba la instalación, mide el catálogo, ejecuta los hooks con un payload
de prueba e imprime la guía de pruebas. La versión completa, con qué pegar en
el chat y qué tiene que pasar en cada caso, está en
[`PROBAR.md`](PROBAR.md).

## Si prefieres la terminal

Sin agente de por medio, en una terminal:

```bash
git clone https://github.com/inverinngenio/ecc-mcode.git ~/ecc-mcode
cd ~/ecc-mcode
./install.sh
python3 tools/doctor.py
```

## Si algo falla

El doctor dice exactamente qué y dónde. Los motivos habituales:

- **"ningún handler apunta a un fichero que no existe"** — se movió o borró
  `~/.minimax/ecc-port/` o `~/.zcode/ecc-port/`. Vuelve a lanzar
  `./install.sh`.
- **"el checkout de ECC en … no existe"** — el runtime de hooks quedó apuntando
  a un checkout de ECC antiguo. `./install.sh` lo corrige; el runtime vendorizado
  va incluido en el repo.
- **"la skill X no tiene descripción"** — el árbol quedó a medias. Vuelve a
  lanzar `./install.sh`.

Para dejar las aplicaciones como estaban:

```bash
~/ecc-mcode/desinstalar.sh
```

## Actualizar más adelante

```bash
cd ~/ecc-mcode
git pull
./install.sh
```

Y si quieres solo lo esencial (209 skills en vez de 428, y la mitad de
tokens de catálogo):

```bash
./tools/apply_profiles.sh core
```

Es reversible: `./tools/apply_profiles.sh all` devuelve el catálogo completo.

## Nota sobre los servidores MCP

El catálogo incluye una skill (`mcp-on-demand`) que entrena al agente para que
**te pida** los servidores MCP que necesite —Context7, por ejemplo— en el
momento en que los necesite, en vez de asumir que ya están conectados. No hay
que configurar nada de antemano: cuando una tarea lo requiera, el agente te
dirá qué servidor necesita, con qué transporte y endpoint, y qué desbloquea.
La credencial la introduces tú.
