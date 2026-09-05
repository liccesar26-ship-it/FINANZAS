#!/bin/bash
# Prepara el contenedor para producir, REVISAR y ENVIAR documentos de oficina.
#
# El contenedor remoto trae sólo el núcleo de LibreOffice: sin los módulos de
# Writer, Calc e Impress no puede abrir un .docx, .xlsx ni .pptx, y toda
# conversión falla con "source file could not be loaded", que parece archivo
# dañado y no lo es. Sin poppler no hay forma de pasar el PDF a imagen para
# mirarlo. Sin reportlab no se puede armar un PDF ligero para mandar por
# correo, porque el adjunto viaja codificado y uno pesado no cabe.
#
# Todo o nada: si falta una pieza, el resto queda a medias.
set -euo pipefail

# Sólo tiene sentido en el entorno remoto; en una máquina local ya hay Office.
if [ "${CLAUDE_CODE_REMOTE:-}" != "true" ]; then
  exit 0
fi

faltantes=()
pkgs=()

# --- Paquetes del sistema -------------------------------------------------
# libswlo.so es el módulo de Writer: si no está, LibreOffice no lee .docx.
if ! ls /usr/lib/libreoffice/program/libswlo.so >/dev/null 2>&1; then
  pkgs+=(libreoffice-writer)
fi

# libsclo.so es el de Calc, para .xlsx.
if ! ls /usr/lib/libreoffice/program/libsclo.so >/dev/null 2>&1; then
  pkgs+=(libreoffice-calc)
fi

# libsdlo.so es el de Impress, para .pptx.
if ! ls /usr/lib/libreoffice/program/libsdlo.so >/dev/null 2>&1; then
  pkgs+=(libreoffice-impress)
fi

# pdftoppm convierte el PDF en imágenes revisables.
if ! command -v pdftoppm >/dev/null 2>&1; then
  pkgs+=(poppler-utils)
fi

# pandoc lee documentos existentes como texto.
if ! command -v pandoc >/dev/null 2>&1; then
  pkgs+=(pandoc)
fi

if [ ${#pkgs[@]} -gt 0 ]; then
  export DEBIAN_FRONTEND=noninteractive
  echo "Instalando: ${pkgs[*]}"
  # El índice de paquetes viene con versiones ya superadas y devuelve 404.
  apt-get update -qq >/dev/null 2>&1 || true
  apt-get install -y -qq "${pkgs[@]}" >/dev/null 2>&1 || true
fi

# --- Bibliotecas de Python ------------------------------------------------
# reportlab arma PDF con las fuentes base del formato, que no se incrustan.
# Un PDF así pesa unos pocos KB y sí cabe como adjunto de correo.
if ! python3 -c 'import reportlab' >/dev/null 2>&1; then
  echo "Instalando: reportlab"
  pip install --quiet --break-system-packages reportlab >/dev/null 2>&1 \
    || pip install --quiet reportlab >/dev/null 2>&1 || true
fi

# --- Verificación: que ninguna pieza quede a medias -----------------------
ls /usr/lib/libreoffice/program/libswlo.so >/dev/null 2>&1 || faltantes+=("LibreOffice Writer (.docx)")
ls /usr/lib/libreoffice/program/libsclo.so >/dev/null 2>&1 || faltantes+=("LibreOffice Calc (.xlsx)")
ls /usr/lib/libreoffice/program/libsdlo.so >/dev/null 2>&1 || faltantes+=("LibreOffice Impress (.pptx)")
command -v pdftoppm >/dev/null 2>&1 || faltantes+=("poppler-utils (PDF a imagen)")
command -v pandoc >/dev/null 2>&1 || faltantes+=("pandoc (leer documentos)")
python3 -c 'import reportlab' >/dev/null 2>&1 || faltantes+=("reportlab (PDF ligero para correo)")

if [ ${#faltantes[@]} -eq 0 ]; then
  echo "Herramientas de documentos: completas."
  exit 0
fi

# Que la falla no impida arrancar la sesión, pero que quede dicho qué falta.
echo "AVISO: faltan herramientas de documentos y hay que instalarlas a mano:" >&2
for f in "${faltantes[@]}"; do
  echo "  - $f" >&2
done
echo "  apt-get update && apt-get install -y libreoffice-writer libreoffice-calc libreoffice-impress poppler-utils pandoc" >&2
echo "  pip install --break-system-packages reportlab" >&2
