from pathlib import Path
csproj = Path(r"c:\Users\TOMG97PC\Desktop\Facultad\3er año\Primer Cuatrimestre\TC\Proyecto\ProyectoTC2023\ProyectoTC2023\ProyectoTC2023\GUI.csproj")
text = csproj.read_text(encoding="utf-8")
gui = csproj.parent

def ensure_includes(suffix):
    global text
    for resx in sorted(gui.glob(f"*{suffix}")):
        inc = resx.name
        if inc in text:
            continue
        stem = inc.replace(suffix, "")
        block = f'    <EmbeddedResource Include="{inc}">\n      <DependentUpon>{stem}.cs</DependentUpon>\n    </EmbeddedResource>\n'
        anchor = f'    <EmbeddedResource Include="{stem}.resx">'
        if anchor not in text:
            print("no anchor for", inc)
            continue
        text = text.replace(anchor, block + anchor, 1)

ensure_includes(".es-AR.resx")
ensure_includes(".en-US.resx")
csproj.write_text(text, encoding="utf-8")
print("GUI.csproj updated")
