# Instrucciones permanentes

## Entrega de documentos: verificación visual obligatoria

Antes de entregar cualquier documento con formato (.docx, .xlsx, .pptx o .pdf),
hay que renderizarlo y mirarlo. No basta con revisar el XML por dentro: los
defectos que importan son los que sólo se ven en la página armada, como una
fila que se parte entre dos hojas, un correo o una palabra cortada a la mitad,
una tabla más angosta que el resto de la caja, un texto que se desborda de su
celda o una columna que se colapsa.

El procedimiento:

```bash
# 1. Convertir a PDF
python3 "$(ls -d /root/.claude/skills/synced/*/docx)/scripts/office/soffice.py" \
  --headless --convert-to pdf --outdir <carpeta> <archivo>

# 2. Pasar cada página a imagen
pdftoppm -jpeg -r 100 <archivo.pdf> page

# 3. Abrir page-1.jpg, page-2.jpg… con la herramienta Read y revisarlas
```

Si algo se ve mal, se corrige y se vuelve a renderizar. Sólo se entrega
después de haber visto la versión final.

## Herramientas del contenedor

El contenedor remoto trae LibreOffice incompleto: sólo el núcleo, sin los
módulos de Writer, Calc e Impress. Sin ellos no puede abrir un .docx y
cualquier conversión falla con «source file could not be loaded», que parece
un archivo dañado y no lo es.

El hook `.claude/hooks/session-start.sh` instala lo que falta al arrancar la
sesión. Si por lo que sea no corrió, se instala a mano y se sigue trabajando,
sin preguntar y sin entregar el documento a ciegas:

```bash
apt-get update -qq && apt-get install -y libreoffice-writer poppler-utils
```

## Formato

Los documentos institucionales de la Ponencia 1 van en Times New Roman. En
tablas de trabajo con muchas columnas se puede bajar el cuerpo a 9 o 10 puntos
para que quepan, conservando la tipografía.
