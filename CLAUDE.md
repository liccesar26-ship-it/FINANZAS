# Instrucciones permanentes

## Verificación visual: en todos los documentos, sin excepción

Antes de entregar cualquier documento con formato (.docx, .xlsx, .pptx o .pdf),
hay que renderizarlo y mirarlo. Aplica a todos: al primero y al corregido, al
que parece sencillo y al complicado, al que se manda por chat y al que se manda
por correo. No hay documento que se salte este paso.

No basta con revisar el XML por dentro. Los defectos que importan sólo se ven
en la página armada: una fila partida entre dos hojas, un correo o una palabra
cortada a la mitad, una tabla más angosta que la caja, un texto desbordado de
su celda, una columna colapsada.

El procedimiento:

```bash
# 1. Convertir a PDF
python3 "$(ls -d /root/.claude/skills/synced/*/docx)/scripts/office/soffice.py" \
  --headless --convert-to pdf --outdir <carpeta> <archivo>

# 2. Pasar cada página a imagen
pdftoppm -jpeg -r 100 <archivo.pdf> page

# 3. Abrir page-1.jpg, page-2.jpg… con la herramienta Read y revisarlas
```

Si algo se ve mal, se corrige y se vuelve a renderizar. Sólo se entrega después
de haber visto la versión final.

## Envío por correo: PDF ligero

El adjunto de un correo viaja codificado en base64 dentro de la llamada, así
que un PDF pesado no es transcribible sin riesgo de corromperlo. La conversión
directa de un .docx pesa decenas de KB porque incrusta las fuentes.

Para mandar por correo, se arma el PDF con reportlab usando las fuentes base
del formato (`Times-Roman`, `Times-Bold`, `Times-Italic`), que por
especificación no se incrustan. El archivo baja a unos pocos KB, se ve igual en
cualquier lector y sí cabe íntegro. Ese PDF también se revisa a imagen antes de
mandarlo, como cualquier otro.

Después de enviar, se confirma con `get_message` que el adjunto quedó
registrado con su nombre y como `application/pdf`.

## Herramientas del contenedor

El contenedor remoto trae LibreOffice incompleto: sólo el núcleo, sin los
módulos de Writer, Calc e Impress. Sin ellos no abre un .docx y cualquier
conversión falla con «source file could not be loaded», que parece un archivo
dañado y no lo es. Tampoco trae poppler, pandoc ni reportlab.

El hook `.claude/hooks/session-start.sh` instala todo eso al arrancar la sesión
y avisa si algo quedó faltando. Si no corrió, se instala a mano y se sigue
trabajando, sin preguntar y sin entregar el documento a ciegas:

```bash
apt-get update && apt-get install -y libreoffice-writer libreoffice-calc \
  libreoffice-impress poppler-utils pandoc
pip install --break-system-packages reportlab
```

## Formato

Los documentos institucionales de la Ponencia 1 van en Times New Roman. En
tablas de trabajo con muchas columnas se puede bajar el cuerpo a 8, 9 o 10
puntos para que quepan, conservando la tipografía.
