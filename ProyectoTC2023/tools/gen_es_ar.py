import re
import xml.etree.ElementTree as ET
from pathlib import Path

GUI_DIR = Path(r"c:\Users\TOMG97PC\Desktop\Facultad\3er año\Primer Cuatrimestre\TC\Proyecto\ProyectoTC2023\ProyectoTC2023\ProyectoTC2023")

RESX_HEADER = """<?xml version="1.0" encoding="utf-8"?>
<root>
  <xsd:schema id="root" xmlns="" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:msdata="urn:schemas-microsoft-com:xml-msdata">
    <xsd:import namespace="http://www.w3.org/XML/1998/namespace" />
    <xsd:element name="root" msdata:IsDataSet="true">
      <xsd:complexType>
        <xsd:choice maxOccurs="unbounded">
          <xsd:element name="metadata">
            <xsd:complexType>
              <xsd:sequence>
                <xsd:element name="value" type="xsd:string" minOccurs="0" />
              </xsd:sequence>
              <xsd:attribute name="name" use="required" type="xsd:string" />
              <xsd:attribute name="type" type="xsd:string" />
              <xsd:attribute name="mimetype" type="xsd:string" />
              <xsd:attribute ref="xml:space" />
            </xsd:complexType>
          </xsd:element>
          <xsd:element name="assembly">
            <xsd:complexType>
              <xsd:attribute name="alias" type="xsd:string" />
              <xsd:attribute name="name" type="xsd:string" />
            </xsd:complexType>
          </xsd:element>
          <xsd:element name="data">
            <xsd:complexType>
              <xsd:sequence>
                <xsd:element name="value" type="xsd:string" minOccurs="0" msdata:Ordinal="1" />
                <xsd:element name="comment" type="xsd:string" minOccurs="0" msdata:Ordinal="2" />
              </xsd:sequence>
              <xsd:attribute name="name" type="xsd:string" use="required" msdata:Ordinal="1" />
              <xsd:attribute name="type" type="xsd:string" msdata:Ordinal="3" />
              <xsd:attribute name="mimetype" type="xsd:string" msdata:Ordinal="4" />
              <xsd:attribute ref="xml:space" />
            </xsd:complexType>
          </xsd:element>
          <xsd:element name="resheader">
            <xsd:complexType>
              <xsd:sequence>
                <xsd:element name="value" type="xsd:string" minOccurs="0" msdata:Ordinal="1" />
              </xsd:sequence>
              <xsd:attribute name="name" type="xsd:string" use="required" />
            </xsd:complexType>
          </xsd:element>
        </xsd:choice>
      </xsd:complexType>
    </xsd:element>
  </xsd:schema>
  <resheader name="resmimetype">
    <value>text/microsoft-resx</value>
  </resheader>
  <resheader name="version">
    <value>2.0</value>
  </resheader>
  <resheader name="reader">
    <value>System.Resources.ResXResourceReader, System.Windows.Forms, Version=4.0.0.0, Culture=neutral, PublicKeyToken=b77a5c561934e089</value>
  </resheader>
  <resheader name="writer">
    <value>System.Resources.ResXResourceWriter, System.Windows.Forms, Version=4.0.0.0, Culture=neutral, PublicKeyToken=b77a5c561934e089</value>
  </resheader>
"""

MANUAL_DEFAULTS = {
    "btnAplicarIdioma": "Aplicar",
    "proveedoresToolStripMenuItem": "Proveedores",
    "lblDni": "DNI:",
    "button2": "\u2753",
    "btnRegistroProveedor": "Registro proveedor",
    "btnAceptar": "Aceptar",
    "btnRechazar": "Rechazar",
    "btnRechazadas": "Rechazadas",
    "btnPendientes": "Pendientes",
    "FrmRecepcion": "FrmRecepcion",
    "FrmOrdenCompra": "FrmOrdenCompra",
}


def build_global_text_map():
    mapping = {}
    pattern = re.compile(r'this\.(\w+)\.Text\s*=\s*"((?:\\.|[^"])*)";')
    for designer in GUI_DIR.glob("*.Designer.cs"):
        content = designer.read_text(encoding="utf-8")
        for match in pattern.finditer(content):
            mapping.setdefault(match.group(1), match.group(2))
    return mapping


GLOBAL_TEXTS = build_global_text_map()


def parse_designer_texts(designer_path: Path):
    texts = {}
    if designer_path.is_file():
        content = designer_path.read_text(encoding="utf-8")
        for match in re.finditer(r'this\.(\w+)\.Text\s*=\s*"((?:\\.|[^"])*)";', content):
            texts[match.group(1)] = match.group(2)
        form_title = re.search(r'this\.Text\s*=\s*"((?:\\.|[^"])*)";', content)
        if form_title:
            texts["$this"] = form_title.group(1)
    return texts


def is_localizable_string_entry(data_el):
    name = data_el.attrib.get("name", "")
    if name.startswith("$") and name != "$this":
        return False
    if "type" in data_el.attrib or "mimetype" in data_el.attrib:
        return False
    value_el = data_el.find("value")
    if value_el is None or value_el.text is None:
        return False
    if len(value_el.text) > 500:
        return False
    return True


def read_en_us_keys(en_us_path):
    root = ET.parse(en_us_path).getroot()
    return [d.attrib["name"] for d in root.findall("data") if is_localizable_string_entry(d)]


def resolve_default(key, texts, form_stem):
    if key in texts:
        return texts[key]
    if key == form_stem and "$this" in texts:
        return texts["$this"]
    if key in GLOBAL_TEXTS:
        return GLOBAL_TEXTS[key]
    if key in MANUAL_DEFAULTS:
        return MANUAL_DEFAULTS[key]
    return None


def write_es_ar(form_stem, entries):
    out_path = GUI_DIR / f"{form_stem}.es-AR.resx"
    ordered_keys = []
    if form_stem in entries:
        ordered_keys.append(form_stem)
    ordered_keys.extend(k for k in sorted(entries.keys(), key=str.lower) if k != form_stem)
    lines = [RESX_HEADER.rstrip()]
    for key in ordered_keys:
        value = entries[key].replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;")
        lines.append(f'  <data name="{key}" xml:space="preserve">')
        lines.append(f"    <value>{value}</value>")
        lines.append("  </data>")
    lines.append("</root>")
    lines.append("")
    out_path.write_text("\n".join(lines), encoding="utf-8")
    return out_path


def main():
    missing = []
    created = []
    for en_us in sorted(GUI_DIR.glob("*.en-US.resx")):
        form_stem = en_us.name.replace(".en-US.resx", "")
        texts = parse_designer_texts(GUI_DIR / f"{form_stem}.Designer.cs")
        keys = read_en_us_keys(en_us)
        if form_stem not in keys:
            keys.append(form_stem)
        entries = {}
        for key in keys:
            default = resolve_default(key, texts, form_stem)
            if default is None:
                missing.append(f"{form_stem}: {key}")
                continue
            entries[key] = default
        if entries:
            write_es_ar(form_stem, entries)
            created.append(form_stem)
    print(f"Created/updated {len(created)} es-AR files.")
    if missing:
        print("Missing:")
        for line in missing:
            print(f"  - {line}")

if __name__ == "__main__":
    main()
