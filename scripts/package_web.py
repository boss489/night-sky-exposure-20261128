"""Add font attribution to a freshly exported Godot Web bundle."""
from pathlib import Path
import shutil

project = Path(__file__).resolve().parent.parent
web = project / "docs"
index = web / "index.html"
if not index.is_file() or not (web / "index.pck").is_file():
    raise SystemExit("Export Web to docs/index.html before packaging licenses")
shutil.copyfile(project / "assets" / "OFL.txt", web / "OFL.txt")
(web / "LICENSES.md").write_text(
    "# Font credits and license\n\n"
    "Nanum Gothic Regular (`assets/NanumGothic-Regular.ttf`), copyright "
    "(c) 2010 NHN Corporation. Licensed under the SIL Open Font License 1.1. "
    "Read the [full copyright notice and license](OFL.txt).\n",
    encoding="utf-8",
)
(web / "credits.html").write_text(
    '<!doctype html><html lang="en"><meta charset="utf-8">'
    '<meta name="viewport" content="width=device-width,initial-scale=1">'
    '<title>Night Sky Exposure — font credits</title>'
    '<body style="font:16px/1.5 sans-serif;max-width:42rem;margin:2rem auto;padding:0 1rem">'
    '<h1>Font credits</h1><p>Nanum Gothic Regular, copyright (c) 2010 NHN Corporation. '
    'Licensed under the SIL Open Font License 1.1. '
    '<a href="OFL.txt">Full copyright notice and license</a>.</p>'
    '<p><a href="index.html">Back to the game</a></p></body></html>\n',
    encoding="utf-8",
)
html = index.read_text(encoding="utf-8")
marker = '<link rel="license" href="OFL.txt">'
credits = ('<a href="credits.html" aria-label="Font credits and license" '
           'style="position:fixed;bottom:2px;right:4px;z-index:2;'
           'font:11px sans-serif;color:#b9d9e3;background:#071326;'
           'padding:2px 5px;border-radius:4px">Font license</a>')
if marker not in html:
    html = html.replace('</head>', f'  {marker}\n\t</head>', 1)
if credits not in html:
    html = html.replace('</body>', f'  {credits}\n\t</body>', 1)
index.write_text(html, encoding="utf-8")
print("Packaged Web font license and credits")
