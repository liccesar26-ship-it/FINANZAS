#!/bin/bash
# Prepara el contenedor para producir y REVISAR documentos de oficina.
#
# El contenedor remoto trae sólo el núcleo de LibreOffice: sin el módulo de
# Writer no puede abrir un .docx, y toda conversión falla con
# "source file could not be loaded". Sin poppler no hay forma de pasar el PDF
# a imagen. Con las dos piezas se puede renderizar un documento y mirarlo
# antes de entregarlo.
set -euo pipefail

# Sólo tiene sentido en el entorno remoto; en una máquina local ya hay Office.
if [ "${CLAUDE_CODE_REMOTE:-}" != "true" ]; then
  exit 0
fi

need_pkgs=()

# libswlo.so es el módulo de Writer: si no está, LibreOffice no lee .docx.
if ! ls /usr/lib/libreoffice/program/libswlo.so >/dev/null 2>&1; then
  need_pkgs+=(libreoffice-writer)
fi

# libsclo.so es el de Calc, para .xlsx.
if ! ls /usr/lib/libreoffice/program/libsclo.so >/dev/null 2>&1; then
  need_pkgs+=(libreoffice-calc)
fi

# libsdlo.so es el de Impress, para .pptx.
if ! ls /usr/lib/libreoffice/program/libsdlo.so >/dev/null 2>&1; then
  need_pkgs+=(libreoffice-impress)
fi

# pdftoppm convierte el PDF en imágenes revisables.
if ! command -v pdftoppm >/dev/null 2>&1; then
  need_pkgs+=(poppler-utils)
fi

# pandoc sirve para leer documentos existentes como texto.
if ! command -v pandoc >/dev/null 2>&1; then
  need_pkgs+=(pandoc)
fi

if [ ${#need_pkgs[@]} -eq 0 ]; then
  echo "Herramientas de documentos: ya estaban instaladas."
  exit 0
fi

export DEBIAN_FRONTEND=noninteractive
echo "Instalando herramientas de documentos: ${need_pkgs[*]}"

# El índice de paquetes viene con versiones ya superadas y devuelve 404.
apt-get update -qq >/dev/null 2>&1 || true

if apt-get install -y -qq "${need_pkgs[@]}" >/dev/null 2>&1; then
  echo "Herramientas de documentos listas."
else
  # Que la falla no impida arrancar la sesión.
  echo "AVISO: no se pudieron instalar (${need_pkgs[*]}). Habrá que hacerlo a mano." >&2
fi
