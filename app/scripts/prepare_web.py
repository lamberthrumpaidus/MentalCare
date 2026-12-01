#!/usr/bin/env python3
"""Create install assets from MentalCare's original vector and snapshot public research."""
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
import json
import re
import urllib.request
import xml.etree.ElementTree as ET
import cairosvg

ROOT = Path(__file__).resolve().parents[1]
WEB = ROOT / "web"
RESEARCH = ROOT / "assets" / "research"
IDS = ("PMC10553303", "PMC9944037", "PMC12827587")
BY = re.compile(r"^https?://(?:www\.)?creativecommons\.org/licenses/by/[0-9.]+/?$", re.I)

def prepare_icons():
    # Rasterize the original vector at the target size, not an enlarged small PNG.
    original = ET.parse(ROOT / "assets/images/logo_bunga_vector.svg").getroot()
    path = original.find("{http://www.w3.org/2000/svg}path")
    if path is None or not path.get("d"):
        raise ValueError("Original flower vector missing")
    (WEB / "icons").mkdir(parents=True, exist_ok=True)
    for name, size, maskable in (
        ("Icon-192.png", 192, False), ("Icon-512.png", 512, False),
        ("Icon-maskable-192.png", 192, True), ("Icon-maskable-512.png", 512, True),
        ("apple-touch-icon.png", 180, False),
    ):
        # Entire flower fits inside the central maskable safe circle.
        h = size * (0.60 if maskable else 0.70)
        scale = h / 117
        x, y = (size - 84 * scale) / 2, (size - h) / 2
        svg = (f'<svg xmlns="http://www.w3.org/2000/svg" width="{size}" height="{size}" viewBox="0 0 {size} {size}">'
               f'<rect width="{size}" height="{size}" fill="#EAFBF5"/>'
               f'<g transform="translate({x} {y}) scale({scale})">'
               f'<path fill="#0D9488" fill-rule="evenodd" d="{path.get("d")}"/></g></svg>')
        dest = WEB / name if name.startswith("apple") else WEB / "icons" / name
        cairosvg.svg2png(bytestring=svg.encode(), write_to=str(dest))
        assert dest.stat().st_size > 100

def snapshot(pmcid):
    # Public articles only. Never copy account, journal, or health records.
    dest = RESEARCH / f"{pmcid}.xml"
    try:
        url = f"https://www.ebi.ac.uk/europepmc/webservices/rest/{pmcid}/fullTextXML"
        req = urllib.request.Request(url, headers={"User-Agent": "MentalCareResearchLibrary/1.0", "Accept": "application/xml"})
        with urllib.request.urlopen(req, timeout=20) as response:
            data = response.read(12_000_001)
        if len(data) > 12_000_000:
            raise ValueError("Article exceeds size limit")
        root = ET.fromstring(data)
        meta = root.find(".//article-meta")
        if meta is None or root.find(".//body") is None:
            raise ValueError("No full article body")
        licenses = [v.strip() for node in meta.findall(".//license") for el in node.iter()
                    for k, v in el.attrib.items() if k.split("}")[-1] == "href"]
        if not any(BY.fullmatch(v) for v in licenses):
            raise ValueError("CC BY license not confirmed")
        dest.write_bytes(data)
        print(f"Bundled public article {pmcid}")
    except Exception as exc:
        # Do not prevent login or existing functionality from deploying when the public repository is temporarily unavailable.
        # The reader retries the official API and always offers the official publication link.
        print(f"WARNING: {pmcid} snapshot unavailable: {exc}")

def main():
    prepare_icons()
    manifest = {
        "id": "./", "name": "MentalCare", "short_name": "MentalCare",
        "description": "Pendamping kesejahteraan mental mahasiswa",
        "start_url": "./", "scope": "./", "display": "standalone",
        "background_color": "#EAF5FF", "theme_color": "#0D9488",
        "icons": [{"src": f"icons/{name}", "sizes": f"{size}x{size}", "type": "image/png", "purpose": purpose}
                  for name, size, purpose in (("Icon-192.png",192,"any"),("Icon-512.png",512,"any"),
                                              ("Icon-maskable-192.png",192,"maskable"),("Icon-maskable-512.png",512,"maskable"))]
    }
    (WEB / "manifest.json").write_text(json.dumps(manifest, indent=2), encoding="utf-8")
    RESEARCH.mkdir(parents=True, exist_ok=True)
    if not (RESEARCH / "catalog.json").exists():
        print("Bilingual corpus not generated yet; the app will discover live publications.")

if __name__ == "__main__":
    main()
