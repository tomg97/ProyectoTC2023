# -*- coding: utf-8 -*-
"""Genera Manual_de_ayuda_ComercializAR_BORRADOR_v3.docx con estilos y tablas nativas de Word.

Uso:  python generar_manual_v3.py [--force]

El contenido esta definido en manual_v3_contenido.py. Marcas dentro de los textos:
    [[texto]]   nombre que aparece en pantalla (se escribe en negrita)
    `texto`     identificador, archivo o ruta (se escribe en fuente monoespaciada)
    {ref:clave} referencia a otra seccion (se reemplaza por "seccion N")

ATENCION: volver a ejecutar con --force reemplaza el .docx, incluidas las capturas
que se le hayan pegado a mano en Word.
"""
import re
import sys
from pathlib import Path

from docx import Document
from docx.enum.table import WD_CELL_VERTICAL_ALIGNMENT, WD_ROW_HEIGHT_RULE
from docx.enum.text import WD_ALIGN_PARAGRAPH, WD_TAB_ALIGNMENT
from docx.oxml import OxmlElement
from docx.oxml.ns import qn
from docx.shared import Cm, Pt, RGBColor

from manual_v3_contenido import ANEXO, INTRO, PORTADA, SECCIONES

AQUI = Path(__file__).resolve().parent
SALIDA = AQUI / "Manual_de_ayuda_ComercializAR_BORRADOR_v3.docx"

AZUL = "1565C0"
AZUL_OSCURO = "0D2B4E"
GRIS_TEXTO = "5F6B7A"
GRIS_LINEA = "D9DEE7"
FILA_ALTERNA = "F5F7FB"
FONDO_ETIQUETA = "E8F0FB"
FONDO_NOTA = "EEF4FC"
NARANJA = "D9822B"
FONDO_IMPORTANTE = "FFF4E3"

ANCHO_UTIL = 16.0  # cm (A4 con margenes de 2,5 cm)
ALTO_CAPTURA = 6.0  # cm reservados para cada captura de pantalla (la celda crece si la imagen es mas alta)

PPR_SEQ = [
    "w:pStyle", "w:keepNext", "w:keepLines", "w:pageBreakBefore", "w:framePr",
    "w:widowControl", "w:numPr", "w:suppressLineNumbers", "w:pBdr", "w:shd",
    "w:tabs", "w:suppressAutoHyphens", "w:kinsoku", "w:wordWrap",
    "w:overflowPunct", "w:topLinePunct", "w:autoSpaceDE", "w:autoSpaceDN",
    "w:bidi", "w:adjustRightInd", "w:snapToGrid", "w:spacing", "w:ind",
    "w:contextualSpacing", "w:mirrorIndents", "w:suppressOverlap", "w:jc",
    "w:textDirection", "w:textAlignment", "w:textboxTightWrap",
    "w:outlineLvl", "w:divId", "w:cnfStyle", "w:rPr", "w:sectPr", "w:pPrChange",
]
TCPR_SEQ = [
    "w:cnfStyle", "w:tcW", "w:gridSpan", "w:hMerge", "w:vMerge", "w:tcBorders",
    "w:shd", "w:noWrap", "w:tcMar", "w:textDirection", "w:tcFitText",
    "w:vAlign", "w:hideMark",
]
TBLPR_SEQ = [
    "w:tblStyle", "w:tblpPr", "w:tblOverlap", "w:bidiVisual",
    "w:tblStyleRowBandSize", "w:tblStyleColBandSize", "w:tblW", "w:jc",
    "w:tblCellSpacing", "w:tblInd", "w:tblBorders", "w:shd", "w:tblLayout",
    "w:tblCellMar", "w:tblLook",
]

REFS = {}
contador_figuras = 0


# ---------------------------------------------------------------- utilidades XML

def insertar_en_orden(padre, hijo, etiqueta, secuencia):
    """Inserta `hijo` respetando el orden de elementos que exige el esquema de Word."""
    previo = padre.find(qn(etiqueta))
    if previo is not None:
        padre.remove(previo)
    sucesores = secuencia[secuencia.index(etiqueta) + 1:]
    padre.insert_element_before(hijo, *sucesores)


def borde(etiqueta, val="single", sz=4, color=GRIS_LINEA, espacio=0):
    el = OxmlElement(etiqueta)
    el.set(qn("w:val"), val)
    el.set(qn("w:sz"), str(sz))
    el.set(qn("w:space"), str(espacio))
    el.set(qn("w:color"), color)
    return el


def sombreado(fill):
    el = OxmlElement("w:shd")
    el.set(qn("w:val"), "clear")
    el.set(qn("w:color"), "auto")
    el.set(qn("w:fill"), fill)
    return el


def sombrear_celda(celda, fill):
    insertar_en_orden(celda._tc.get_or_add_tcPr(), sombreado(fill), "w:shd", TCPR_SEQ)


def bordes_tabla(tabla, val="single", sz=4, color=GRIS_LINEA, internos=True):
    bordes = OxmlElement("w:tblBorders")
    lados = ["top", "left", "bottom", "right"] + (["insideH", "insideV"] if internos else [])
    for lado in lados:
        bordes.append(borde("w:" + lado, val, sz, color))
    insertar_en_orden(tabla._tbl.tblPr, bordes, "w:tblBorders", TBLPR_SEQ)


def margenes_celdas(tabla, vertical=70, horizontal=110):
    """Fija el margen interno de las celdas (en vigesimos de punto)."""
    mar = OxmlElement("w:tblCellMar")
    for lado, valor in (("top", vertical), ("left", horizontal), ("bottom", vertical), ("right", horizontal)):
        el = OxmlElement("w:" + lado)
        el.set(qn("w:w"), str(valor))
        el.set(qn("w:type"), "dxa")
        mar.append(el)
    insertar_en_orden(tabla._tbl.tblPr, mar, "w:tblCellMar", TBLPR_SEQ)


def marcar_fila(fila, encabezado=False):
    trPr = fila._tr.get_or_add_trPr()
    no_partir = OxmlElement("w:cantSplit")
    trPr.append(no_partir)
    if encabezado:
        rep = OxmlElement("w:tblHeader")
        trPr.append(rep)


def agregar_campo(parrafo, instruccion, texto_inicial=""):
    """Inserta un campo de Word (TOC, PAGE, SEQ) con un resultado inicial visible."""
    def marca(tipo):
        r = parrafo.add_run()
        el = OxmlElement("w:fldChar")
        el.set(qn("w:fldCharType"), tipo)
        r._r.append(el)

    marca("begin")
    r = parrafo.add_run()
    instr = OxmlElement("w:instrText")
    instr.set(qn("xml:space"), "preserve")
    instr.text = instruccion
    r._r.append(instr)
    marca("separate")
    resultado = parrafo.add_run(texto_inicial)
    marca("end")
    return resultado


# ---------------------------------------------------------------- texto con formato

PATRON_MARCAS = re.compile(r"(\[\[.+?\]\]|`[^`]+`)")


def resolver_refs(texto):
    def reemplazo(m):
        clave = m.group(1)
        if clave not in REFS:
            raise KeyError("Referencia desconocida: " + clave)
        return "sección\u00a0%d" % REFS[clave]  # espacio de no separación
    return re.sub(r"\{ref:(\w+)\}", reemplazo, texto)


def escribir(parrafo, texto, negrita=False, cursiva=False, color=None, tam=None):
    """Agrega el texto al parrafo: [[...]] pasa a negrita y lo encerrado entre acentos graves, a monoespaciado."""
    for parte in PATRON_MARCAS.split(resolver_refs(texto)):
        if not parte:
            continue
        if parte.startswith("[["):
            run = parrafo.add_run(parte[2:-2])
            run.bold = True
        elif parte.startswith("`"):
            run = parrafo.add_run(parte[1:-1])
            run.font.name = "Consolas"
            run._r.get_or_add_rPr().rFonts.set(qn("w:eastAsia"), "Consolas")
            run.font.size = Pt((tam or 11) - 1)
            run.bold = negrita or None
        else:
            run = parrafo.add_run(parte)
            run.bold = negrita or None
        run.italic = cursiva or None
        if color:
            run.font.color.rgb = RGBColor.from_string(color)
        if tam and not parte.startswith("`"):
            run.font.size = Pt(tam)
    return parrafo


def espaciado(parrafo, antes=0, despues=6, interlineado=None):
    fmt = parrafo.paragraph_format
    fmt.space_before = Pt(antes)
    fmt.space_after = Pt(despues)
    if interlineado:
        fmt.line_spacing = interlineado


# ---------------------------------------------------------------- bloques

def parrafo(doc, texto):
    p = doc.add_paragraph()
    escribir(p, texto)
    return p


def separador(doc, puntos=4):
    p = doc.add_paragraph()
    espaciado(p, 0, 0)
    p.paragraph_format.line_spacing = Pt(puntos)
    return p


def lista(doc, items):
    for item in items:
        p = doc.add_paragraph(style="List Bullet")
        escribir(p, item)
        espaciado(p, 0, 3)


def pasos(doc, items):
    for i, item in enumerate(items, 1):
        p = doc.add_paragraph()
        p.paragraph_format.left_indent = Cm(0.9)
        p.paragraph_format.first_line_indent = Cm(-0.6)
        escribir(p, "%d.  %s" % (i, item))
        espaciado(p, 0, 3)


def aviso(doc, etiqueta, texto, color_borde, fondo):
    p = doc.add_paragraph()
    pPr = p._p.get_or_add_pPr()
    bordes = OxmlElement("w:pBdr")
    bordes.append(borde("w:left", "single", 24, color_borde, 8))
    insertar_en_orden(pPr, bordes, "w:pBdr", PPR_SEQ)
    insertar_en_orden(pPr, sombreado(fondo), "w:shd", PPR_SEQ)
    p.paragraph_format.left_indent = Cm(0.35)
    espaciado(p, 6, 8)
    run = p.add_run(etiqueta + ". ")
    run.bold = True
    run.font.color.rgb = RGBColor.from_string(color_borde)
    escribir(p, texto)
    return p


def tabla(doc, encabezados, anchos, filas, negritas=(0,)):
    """Tabla con encabezado azul. `negritas` indica que columnas van completas en negrita."""
    t = doc.add_table(rows=1, cols=len(encabezados))
    t.autofit = False
    bordes_tabla(t)
    margenes_celdas(t)
    for i, ancho in enumerate(anchos):
        t.columns[i].width = Cm(ancho)

    fila_enc = t.rows[0]
    marcar_fila(fila_enc, encabezado=True)
    for i, titulo in enumerate(encabezados):
        celda = fila_enc.cells[i]
        celda.width = Cm(anchos[i])
        sombrear_celda(celda, AZUL)
        p = celda.paragraphs[0]
        espaciado(p, 0, 0)
        p.paragraph_format.keep_with_next = True  # el encabezado no queda solo al pie de la pagina
        run = p.add_run(titulo)
        run.bold = True
        run.font.color.rgb = RGBColor(0xFF, 0xFF, 0xFF)

    for n, datos in enumerate(filas):
        fila = t.add_row()
        marcar_fila(fila)
        for i, contenido in enumerate(datos):
            celda = fila.cells[i]
            celda.width = Cm(anchos[i])
            if n % 2 == 1:
                sombrear_celda(celda, FILA_ALTERNA)
            parrafos = contenido if isinstance(contenido, (list, tuple)) else [contenido]
            for k, texto in enumerate(parrafos):
                p = celda.paragraphs[0] if k == 0 else celda.add_paragraph()
                espaciado(p, 0, 0 if k == len(parrafos) - 1 else 4)
                escribir(p, texto, negrita=(i in negritas))
    separador(doc, 8)
    return t


def ficha(doc, filas):
    """Tabla de datos de la pantalla: acceso, permiso y formulario."""
    anchos = (3.6, ANCHO_UTIL - 3.6)
    t = doc.add_table(rows=0, cols=2)
    t.autofit = False
    bordes_tabla(t)
    margenes_celdas(t)
    for i, ancho in enumerate(anchos):
        t.columns[i].width = Cm(ancho)
    for etiqueta, valor in filas:
        fila = t.add_row()
        marcar_fila(fila)
        c0, c1 = fila.cells
        c0.width, c1.width = Cm(anchos[0]), Cm(anchos[1])
        sombrear_celda(c0, FONDO_ETIQUETA)
        p0 = c0.paragraphs[0]
        espaciado(p0, 0, 0)
        run = p0.add_run(etiqueta)
        run.bold = True
        run.font.color.rgb = RGBColor.from_string(AZUL_OSCURO)
        p1 = c1.paragraphs[0]
        espaciado(p1, 0, 0)
        escribir(p1, valor)
    separador(doc, 8)


def captura(doc, epigrafe):
    """Recuadro reservado para pegar una captura de pantalla, con su epigrafe."""
    global contador_figuras
    contador_figuras += 1

    t = doc.add_table(rows=1, cols=1)
    t.autofit = False
    bordes_tabla(t, val="dashed", sz=8, color="9AA5B4", internos=False)
    margenes_celdas(t)
    t.columns[0].width = Cm(ANCHO_UTIL)
    fila = t.rows[0]
    fila.height = Cm(ALTO_CAPTURA)
    fila.height_rule = WD_ROW_HEIGHT_RULE.AT_LEAST
    marcar_fila(fila)
    celda = fila.cells[0]
    celda.width = Cm(ANCHO_UTIL)
    celda.vertical_alignment = WD_CELL_VERTICAL_ALIGNMENT.CENTER

    p = celda.paragraphs[0]
    p.alignment = WD_ALIGN_PARAGRAPH.CENTER
    p.paragraph_format.keep_with_next = True
    espaciado(p, 0, 2)
    escribir(p, "Espacio para captura de pantalla", negrita=True, color="8A94A3", tam=12)
    p2 = celda.add_paragraph()
    p2.alignment = WD_ALIGN_PARAGRAPH.CENTER
    p2.paragraph_format.keep_with_next = True
    espaciado(p2, 0, 2)
    escribir(p2, epigrafe, color="8A94A3")
    p3 = celda.add_paragraph()
    p3.alignment = WD_ALIGN_PARAGRAPH.CENTER
    p3.paragraph_format.keep_with_next = True
    espaciado(p3, 0, 0)
    escribir(p3, "Pegue aquí la imagen y borre este texto.", cursiva=True, color="A7B0BD", tam=9)

    pie = doc.add_paragraph(style="Caption")
    pie.alignment = WD_ALIGN_PARAGRAPH.CENTER
    pie.add_run("Figura ")
    agregar_campo(pie, "SEQ Figura \\* ARABIC", str(contador_figuras))
    pie.add_run(". " + resolver_refs(epigrafe))


def render(doc, bloques):
    for bloque in bloques:
        tipo, args = bloque[0], bloque[1:]
        if tipo == "p":
            parrafo(doc, args[0])
        elif tipo == "h2":
            doc.add_heading(resolver_refs(args[0]), level=2)
        elif tipo == "lista":
            lista(doc, args[0])
            separador(doc, 4)
        elif tipo == "pasos":
            pasos(doc, args[0])
            separador(doc, 4)
        elif tipo == "captura":
            captura(doc, args[0])
        elif tipo == "campos":
            encabezados = args[1] if len(args) > 1 else ("Campo", "Descripción")
            tabla(doc, encabezados, (4.2, ANCHO_UTIL - 4.2), args[0])
        elif tipo == "acciones":
            tabla(doc, ("Acción", "Qué hace"), (4.2, ANCHO_UTIL - 4.2), args[0])
        elif tipo == "tabla":
            tabla(doc, args[0], args[1], args[2], *args[3:])
        elif tipo == "nota":
            aviso(doc, "Nota", args[0], AZUL, FONDO_NOTA)
        elif tipo == "importante":
            aviso(doc, "Importante", args[0], NARANJA, FONDO_IMPORTANTE)
        else:
            raise ValueError("Bloque desconocido: %r" % (tipo,))


# ---------------------------------------------------------------- estilos y pagina

def quitar_fuentes_de_tema(estilo, fuente="Calibri"):
    estilo.font.name = fuente
    rFonts = estilo.element.get_or_add_rPr().get_or_add_rFonts()
    for atributo in ("w:asciiTheme", "w:hAnsiTheme", "w:eastAsiaTheme", "w:cstheme"):
        rFonts.attrib.pop(qn(atributo), None)
    for atributo in ("w:ascii", "w:hAnsi", "w:eastAsia", "w:cs"):
        rFonts.set(qn(atributo), fuente)


def configurar(doc):
    sec = doc.sections[0]
    sec.page_width, sec.page_height = Cm(21.0), Cm(29.7)
    sec.left_margin = sec.right_margin = Cm(2.5)
    sec.top_margin = sec.bottom_margin = Cm(2.5)
    sec.different_first_page_header_footer = True

    est = doc.styles
    normal = est["Normal"]
    quitar_fuentes_de_tema(normal)
    normal.font.size = Pt(11)
    normal.paragraph_format.space_after = Pt(6)
    normal.paragraph_format.line_spacing = 1.1

    h1 = est["Heading 1"]
    quitar_fuentes_de_tema(h1)
    h1.font.size = Pt(20)
    h1.font.bold = True
    h1.font.color.rgb = RGBColor.from_string(AZUL)
    h1.paragraph_format.page_break_before = True
    h1.paragraph_format.keep_with_next = True
    h1.paragraph_format.space_before = Pt(0)
    h1.paragraph_format.space_after = Pt(12)
    linea = OxmlElement("w:pBdr")
    linea.append(borde("w:bottom", "single", 12, AZUL, 4))
    insertar_en_orden(h1.element.get_or_add_pPr(), linea, "w:pBdr", PPR_SEQ)

    h2 = est["Heading 2"]
    quitar_fuentes_de_tema(h2)
    h2.font.size = Pt(14)
    h2.font.bold = True
    h2.font.color.rgb = RGBColor.from_string(AZUL_OSCURO)
    h2.paragraph_format.keep_with_next = True
    h2.paragraph_format.space_before = Pt(14)
    h2.paragraph_format.space_after = Pt(6)

    pie = est["Caption"]
    quitar_fuentes_de_tema(pie)
    pie.font.size = Pt(9.5)
    pie.font.bold = False
    pie.font.italic = True
    pie.font.color.rgb = RGBColor.from_string(GRIS_TEXTO)
    pie.paragraph_format.space_before = Pt(4)
    pie.paragraph_format.space_after = Pt(12)

    quitar_fuentes_de_tema(est["List Bullet"])

    # Idioma del documento: espanol (Argentina), para el corrector ortografico de Word.
    for lang in est.element.iter(qn("w:lang")):
        lang.set(qn("w:val"), "es-AR")

    # Evita que Word abra el archivo en "Modo de compatibilidad".
    compat = doc.settings.element.find(qn("w:compat"))
    if compat is not None:
        modo = None
        for ajuste in compat.findall(qn("w:compatSetting")):
            if ajuste.get(qn("w:name")) == "compatibilityMode":
                modo = ajuste
        if modo is None:
            modo = OxmlElement("w:compatSetting")
            modo.set(qn("w:name"), "compatibilityMode")
            modo.set(qn("w:uri"), "http://schemas.microsoft.com/office/word")
            compat.append(modo)
        modo.set(qn("w:val"), "15")

    doc.core_properties.title = "Manual de ayuda de ComercializAR"
    doc.core_properties.subject = PORTADA["subtitulo"]
    doc.core_properties.language = "es-AR"

    p = sec.footer.paragraphs[0]
    p.style = est["Normal"]  # sin las tabulaciones predefinidas del estilo de pie de pagina
    p.paragraph_format.tab_stops.add_tab_stop(Cm(ANCHO_UTIL), WD_TAB_ALIGNMENT.RIGHT)
    p.add_run("Manual de ayuda de ComercializAR\tPágina ")
    agregar_campo(p, "PAGE", "1")
    for run in p.runs:  # incluye los tramos del campo, para que el numero herede el formato
        run.font.size = Pt(9)
        run.font.color.rgb = RGBColor.from_string(GRIS_TEXTO)


def portada(doc):
    for _ in range(7):
        espaciado(doc.add_paragraph(), 0, 12)
    p = doc.add_paragraph()
    espaciado(p, 0, 0)
    escribir(p, "MANUAL DE AYUDA", negrita=True, color=AZUL, tam=26)
    p = doc.add_paragraph()
    espaciado(p, 0, 6)
    escribir(p, "ComercializAR", negrita=True, color=AZUL_OSCURO, tam=44)
    p = doc.add_paragraph()
    pPr = p._p.get_or_add_pPr()
    linea = OxmlElement("w:pBdr")
    linea.append(borde("w:top", "single", 18, AZUL, 10))
    insertar_en_orden(pPr, linea, "w:pBdr", PPR_SEQ)
    espaciado(p, 10, 30)
    escribir(p, PORTADA["subtitulo"], color=GRIS_TEXTO, tam=15)
    ficha(doc, PORTADA["datos"])


def indice(doc):
    p = doc.add_paragraph()
    p.paragraph_format.page_break_before = True
    espaciado(p, 0, 12)
    escribir(p, "Contenido", negrita=True, color=AZUL, tam=20)
    p = doc.add_paragraph()
    agregar_campo(
        p, 'TOC \\o "1-1" \\h \\z \\u',
        "Para generar el índice, haga clic derecho aquí y elija «Actualizar campo».",
    )


# ---------------------------------------------------------------- armado

MARCAS_PROHIBIDAS = ("[[", "]]", "`", "**", "::", "{ref", "__")


def textos_del_documento(doc):
    cuerpo = doc.element.body
    for t in cuerpo.iter(qn("w:t")):
        yield t.text or ""


def verificar(doc):
    problemas = []
    for texto in textos_del_documento(doc):
        for marca in MARCAS_PROHIBIDAS:
            if marca in texto:
                problemas.append((marca, texto))
    if problemas:
        for marca, texto in problemas[:20]:
            print("  MARCA SIN PROCESAR %r en: %s" % (marca, texto))
        raise SystemExit("El documento contiene marcas sin procesar; no se guardó.")


def construir():
    for numero, seccion in enumerate(SECCIONES, 1):
        REFS[seccion["clave"]] = numero

    doc = Document()
    configurar(doc)
    portada(doc)
    indice(doc)

    doc.add_heading(INTRO["titulo"], level=1)
    render(doc, INTRO["bloques"])

    for numero, seccion in enumerate(SECCIONES, 1):
        doc.add_heading("%d. %s" % (numero, seccion["titulo"]), level=1)
        ficha(doc, seccion["ficha"])
        render(doc, seccion["bloques"])

    doc.add_heading(ANEXO["titulo"], level=1)
    render(doc, ANEXO["bloques"])

    verificar(doc)
    return doc


if __name__ == "__main__":
    if SALIDA.exists() and "--force" not in sys.argv:
        raise SystemExit(
            "Ya existe %s.\nUse --force para reemplazarlo (se pierden las capturas pegadas a mano)." % SALIDA.name
        )
    documento = construir()
    # SECURITY-REVIEW: unica escritura a disco; ruta fija junto al script, sin datos externos.
    documento.save(str(SALIDA))
    print("Generado: %s" % SALIDA)
    print("Secciones: %d | Figuras reservadas: %d" % (len(SECCIONES), contador_figuras))
