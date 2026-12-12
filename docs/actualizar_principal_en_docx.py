# -*- coding: utf-8 -*-
"""Actualiza solo la seccion 2 (Ventana principal) del borrador .docx sin regenerar el manual."""
import shutil
import sys
from pathlib import Path

from docx import Document
from docx.oxml import OxmlElement
from docx.text.paragraph import Paragraph

AQUI = Path(__file__).resolve().parent
DOCX = AQUI / "Manual_de_ayuda_ComercializAR_BORRADOR_v3.docx"

sys.path.insert(0, str(AQUI))
from manual_v3_contenido import SECCIONES  # noqa: E402
import generar_manual_v3 as gen  # noqa: E402

gen.REFS = {s["clave"]: n for n, s in enumerate(SECCIONES, 1)}
escribir = gen.escribir
resolver_refs = gen.resolver_refs


def limpiar_parrafo(parrafo):
    for run in list(parrafo.runs):
        parrafo._p.remove(run._r)


def reemplazar_parrafo(parrafo, texto):
    limpiar_parrafo(parrafo)
    escribir(parrafo, texto)


def insertar_despues(parrafo):
    nuevo = OxmlElement("w:p")
    parrafo._p.addnext(nuevo)
    return Paragraph(nuevo, parrafo._parent)


def eliminar_fila_tabla(tabla, indice):
    fila = tabla.rows[indice]
    fila._tr.getparent().remove(fila._tr)


def establecer_celda(celda, texto):
    celda.text = ""
    escribir(celda.paragraphs[0], texto)


def permiso_sin_comillas(texto):
    return texto.replace("`", "")


def bloques_principal():
    for seccion in SECCIONES:
        if seccion["clave"] == "principal":
            return seccion["bloques"]
    raise SystemExit("No se encontro la seccion principal.")


def filas_tabla_menu(bloques):
    for bloque in bloques:
        if bloque[0] == "tabla" and bloque[1][0] == "Menú":
            return bloque[3]
    raise SystemExit("No se encontro la tabla de menus.")


def notas_principal(bloques):
    return [bloque[1] for bloque in bloques if bloque[0] == "nota"]


def parrafos_ayuda(bloques):
    textos = []
    en_ayuda = False
    for bloque in bloques:
        if bloque[0] == "h2" and bloque[1] == "Ayuda":
            en_ayuda = True
            continue
        if bloque[0] == "h2" and en_ayuda:
            break
        if en_ayuda and bloque[0] == "p":
            textos.append(bloque[1])
    return textos


def indice_seccion_principal(documento):
    inicio = fin = None
    for i, parrafo in enumerate(documento.paragraphs):
        texto = parrafo.text.strip()
        if texto == "2. Ventana principal" and parrafo.style.name == "Heading 1":
            inicio = i
        elif inicio is not None and texto.startswith("3. Admin") and parrafo.style.name == "Heading 1":
            fin = i
            break
    if inicio is None or fin is None:
        raise SystemExit("No se pudo ubicar la seccion 2.")
    return inicio, fin


def indice_tabla_menu(documento):
    for i, tabla in enumerate(documento.tables):
        if not tabla.rows:
            continue
        cab = [c.text.strip() for c in tabla.rows[0].cells]
        if cab[:4] == ["Menú", "Opción", "Permiso", "Qué abre"]:
            return i
    raise SystemExit("No se encontro la tabla de menus.")


def actualizar_tabla_menu(documento, filas):
    tabla = documento.tables[indice_tabla_menu(documento)]
    objetivo = 1 + len(filas)
    while len(tabla.rows) > objetivo:
        eliminar_fila_tabla(tabla, len(tabla.rows) - 1)
    while len(tabla.rows) < objetivo:
        tabla.add_row()
    for n, datos in enumerate(filas, start=1):
        menu, opcion, permiso, que_abre = datos
        fila = tabla.rows[n]
        establecer_celda(fila.cells[0], menu)
        establecer_celda(fila.cells[1], opcion)
        establecer_celda(fila.cells[2], permiso_sin_comillas(permiso))
        establecer_celda(fila.cells[3], resolver_refs(que_abre))


def indice_subtitulo_ayuda(documento, inicio):
    for i in range(inicio, len(documento.paragraphs)):
        parrafo = documento.paragraphs[i]
        texto = parrafo.text.strip()
        if texto == "Ayuda":
            return i
        if texto.startswith("3. Admin") and parrafo.style.name == "Heading 1":
            break
    raise SystemExit("No se encontro el subtitulo Ayuda.")


def indices_notas_antes_ayuda(documento, inicio):
    indice_ayuda = indice_subtitulo_ayuda(documento, inicio)
    return [
        i
        for i in range(inicio, indice_ayuda)
        if documento.paragraphs[i].text.strip().startswith("Nota.")
    ]


def actualizar_notas(documento, inicio, notas):
    indices = indices_notas_antes_ayuda(documento, inicio)
    if not indices:
        raise SystemExit("No se encontraron parrafos Nota. en la seccion principal.")

    while len(indices) < len(notas):
        nuevo = insertar_despues(documento.paragraphs[indices[-1]])
        reemplazar_parrafo(nuevo, "Nota. ")
        indices = indices_notas_antes_ayuda(documento, inicio)

    while len(indices) > len(notas):
        parrafo = documento.paragraphs[indices[-1]]
        parrafo._element.getparent().remove(parrafo._element)
        indices = indices_notas_antes_ayuda(documento, inicio)

    indices = indices_notas_antes_ayuda(documento, inicio)[: len(notas)]
    for indice, texto in zip(indices, notas):
        reemplazar_parrafo(documento.paragraphs[indice], "Nota. " + resolver_refs(texto))


def indice_siguiente_seccion(documento, inicio):
    for i in range(inicio, len(documento.paragraphs)):
        parrafo = documento.paragraphs[i]
        if parrafo.text.strip().startswith("3. Admin") and parrafo.style.name == "Heading 1":
            return i
    return len(documento.paragraphs)


def actualizar_ayuda(documento, inicio, textos_ayuda):
    if not textos_ayuda:
        return
    indice_ayuda = indice_subtitulo_ayuda(documento, inicio)
    fin = indice_siguiente_seccion(documento, inicio)

    indice_p = indice_ayuda + 1
    while indice_p < fin and not documento.paragraphs[indice_p].text.strip():
        indice_p += 1

    reemplazar_parrafo(documento.paragraphs[indice_p], textos_ayuda[0])

    if len(textos_ayuda) < 2:
        return

    indice_f1 = indice_p + 1
    if indice_f1 < fin and "F1" in documento.paragraphs[indice_f1].text:
        reemplazar_parrafo(documento.paragraphs[indice_f1], textos_ayuda[1])
        return

    if (
        indice_f1 < fin
        and not documento.paragraphs[indice_f1].text.strip()
        and indice_f1 + 1 < fin
        and "Verificación" not in documento.paragraphs[indice_f1 + 1].text
    ):
        reemplazar_parrafo(documento.paragraphs[indice_f1 + 1], textos_ayuda[1])
        return

    nuevo = insertar_despues(documento.paragraphs[indice_p])
    reemplazar_parrafo(nuevo, textos_ayuda[1])


def actualizar():
    if not DOCX.exists():
        raise SystemExit("Falta %s" % DOCX.name)

    respaldo = DOCX.with_name(DOCX.stem + "_respaldo_principal.docx")
    shutil.copy2(DOCX, respaldo)

    bloques = bloques_principal()
    documento = Document(str(DOCX))
    inicio, _fin = indice_seccion_principal(documento)

    actualizar_tabla_menu(documento, filas_tabla_menu(bloques))
    actualizar_notas(documento, inicio, notas_principal(bloques))
    actualizar_ayuda(documento, inicio, parrafos_ayuda(bloques))

    documento.save(str(DOCX))
    print("Actualizado:", DOCX)
    print("Respaldo:", respaldo)


if __name__ == "__main__":
    actualizar()