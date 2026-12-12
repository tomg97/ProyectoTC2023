# -*- coding: utf-8 -*-
from pathlib import Path
from docx import Document
from docx.shared import Pt

OUT = Path(__file__).resolve().parent
MD = OUT / "Manual_de_ayuda_ComercializAR_BORRADOR_v2.md"
DOCX = OUT / "Manual_de_ayuda_ComercializAR_BORRADOR_v2.docx"


def bullet(doc, label, body):
    p = doc.add_paragraph(style="List Bullet")
    r1 = p.add_run(label + ": ")
    r1.bold = True
    r1.font.size = Pt(11)
    r2 = p.add_run(body)
    r2.font.size = Pt(11)


def build_docx():
    text = MD.read_text(encoding="utf-8")
    doc = Document()
    for line in text.splitlines():
        if line.startswith("# ") and not line.startswith("## "):
            doc.add_heading(line[2:].strip(), 0)
        elif line.startswith("## "):
            doc.add_heading(line[3:].strip(), 1)
        elif line.startswith("### "):
            doc.add_heading(line[4:].strip(), 2)
        elif line.startswith("- **"):
            i = line.find("**", 2)
            j = line.find("**", i + 2)
            label = line[i + 2 : j]
            body = line[j + 3 :].lstrip(" :")
            bullet(doc, label, body)
        elif line.startswith("- "):
            p = doc.add_paragraph(line[2:], style="List Bullet")
            for r in p.runs:
                r.font.size = Pt(11)
        elif line.strip():
            doc.add_paragraph(line)
    doc.save(DOCX)


if __name__ == "__main__":
    if not MD.exists():
        raise SystemExit("Falta Manual_de_ayuda_ComercializAR_BORRADOR_v2.md")
    build_docx()
    print(f"Generado: {DOCX}")