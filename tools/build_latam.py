#!/usr/bin/env python3
"""
Pan-LATAM Legal Formalization Engine (lean-latam-law)
Ingests official statutes from 5 Latin American countries:
  - MX: All 321 federal laws (Cámara de Diputados)
  - CL: 7 core codes & tax laws (BCN LeyChile official XML)
  - CO: 6 core codes & Constitution (Secretaría del Senado)
  - AR: 6 core codes & Constitution (InfoLEG)
  - UY: 4 core codes & Constitution (IMPO)
Generates Lean 4 modules, kernel-verified fault certificates (by decide), and JSON audit reports.
"""
import os, re, json, html as html_mod, urllib.request, ssl
import xml.etree.ElementTree as ET
from collections import Counter
from concurrent.futures import ThreadPoolExecutor, as_completed

ROOT = os.path.expanduser("~/lean-latam-law")
MX_DATA = os.path.expanduser("~/lean-mx-law/data")
RAW_DIR = os.path.join(ROOT, "data", "raw")
RES_DIR = os.path.join(ROOT, "results")
os.makedirs(RAW_DIR, exist_ok=True)
os.makedirs(RES_DIR, exist_ok=True)
for c in ("MX", "CL", "CO", "AR", "UY", "Faults"):
    os.makedirs(os.path.join(ROOT, "LatamLaw", c), exist_ok=True)

ctx = ssl.create_default_context()
ctx.check_hostname = False
ctx.verify_mode = ssl.CERT_NONE
HDR = {"User-Agent": "Mozilla/5.0 (compatible; LeanLatamLaw/0.1)"}

FOREIGN_SOURCES = [
    # CHILE (BCN XML)
    ("CL", "CPR", "Constitución Política de la República de Chile", "xml", "https://www.leychile.cl/Consulta/obtxml?opt=7&idNorma=242302"),
    ("CL", "CC", "Código Civil de Chile", "xml", "https://www.leychile.cl/Consulta/obtxml?opt=7&idNorma=172986"),
    ("CL", "CT", "Código del Trabajo de Chile", "xml", "https://www.leychile.cl/Consulta/obtxml?opt=7&idNorma=207436"),
    ("CL", "CP", "Código Penal de Chile", "xml", "https://www.leychile.cl/Consulta/obtxml?opt=7&idNorma=1984"),
    ("CL", "CCom", "Código de Comercio de Chile", "xml", "https://www.leychile.cl/Consulta/obtxml?opt=7&idNorma=1974"),
    ("CL", "LIR", "Ley sobre Impuesto a la Renta (DL 824)", "xml", "https://www.leychile.cl/Consulta/obtxml?opt=7&idNorma=6368"),
    ("CL", "LIVA", "Ley sobre Impuesto a las Ventas y Servicios (DL 825)", "xml", "https://www.leychile.cl/Consulta/obtxml?opt=7&idNorma=6369"),
    # COLOMBIA (Secretaría del Senado HTML — note main pages may link part files or contain full text)
    ("CO", "CP91", "Constitución Política de Colombia (1991)", "html", "http://www.secretariasenado.gov.co/senado/basedoc/constitucion_politica_1991.html"),
    ("CO", "ET", "Estatuto Tributario de Colombia", "html", "http://www.secretariasenado.gov.co/senado/basedoc/estatuto_tributario.html"),
    ("CO", "CC", "Código Civil de Colombia", "html", "http://www.secretariasenado.gov.co/senado/basedoc/codigo_civil.html"),
    ("CO", "CCom", "Código de Comercio de Colombia", "html", "http://www.secretariasenado.gov.co/senado/basedoc/codigo_comercio.html"),
    ("CO", "CST", "Código Sustantivo del Trabajo de Colombia", "html", "http://www.secretariasenado.gov.co/senado/basedoc/codigo_sustantivo_trabajo.html"),
    ("CO", "CP", "Código Penal de Colombia (Ley 599 de 2000)", "html", "http://www.secretariasenado.gov.co/senado/basedoc/ley_0599_2000.html"),
    # ARGENTINA (InfoLEG HTML)
    ("AR", "CN", "Constitución de la Nación Argentina", "html", "https://servicios.infoleg.gob.ar/infolegInternet/anexos/0-4999/804/norma.htm"),
    ("AR", "CCYC", "Código Civil y Comercial de la Nación Argentina", "html", "https://servicios.infoleg.gob.ar/infolegInternet/anexos/235000-239999/235975/texact.htm"),
    ("AR", "CP", "Código Penal de la Nación Argentina", "html", "https://servicios.infoleg.gob.ar/infolegInternet/anexos/15000-19999/16546/texact.htm"),
    ("AR", "LCT", "Ley de Contrato de Trabajo (Ley 20.744)", "html", "https://servicios.infoleg.gob.ar/infolegInternet/anexos/25000-29999/25552/texact.htm"),
    ("AR", "LIVA", "Ley de Impuesto al Valor Agregado (Argentina)", "html", "https://servicios.infoleg.gob.ar/infolegInternet/anexos/40000-44999/42701/texact.htm"),
    ("AR", "LIG", "Ley de Impuesto a las Ganancias (Argentina)", "html", "https://servicios.infoleg.gob.ar/infolegInternet/anexos/330000-334999/332890/texact.htm"),
    # URUGUAY (IMPO HTML)
    ("UY", "CONST", "Constitución de la República Oriental del Uruguay", "html", "https://www.impo.com.uy/bases/constitucion/1967-1967"),
    ("UY", "CC", "Código Civil de Uruguay", "html", "https://www.impo.com.uy/bases/codigo-civil/16603-1994"),
    ("UY", "CT", "Código Tributario de Uruguay", "html", "https://www.impo.com.uy/bases/codigo-tributario/14306-1974"),
    ("UY", "CP", "Código Penal de Uruguay", "html", "https://www.impo.com.uy/bases/codigo-penal/9155-1933"),
]

def fetch_raw(entry):
    cc, slug, title, fmt, url = entry
    out = os.path.join(RAW_DIR, f"{cc}_{slug}.{fmt}")
    try:
        if not os.path.exists(out) or os.path.getsize(out) < 500:
            req = urllib.request.Request(url, headers=HDR)
            with urllib.request.urlopen(req, context=ctx, timeout=25) as r:
                data = r.read()
            with open(out, "wb") as f:
                f.write(data)
        return (cc, slug, True, os.path.getsize(out), "")
    except Exception as e:
        return (cc, slug, False, 0, str(e))

print("Downloading 23 official statutes from CL, CO, AR, UY...")
with ThreadPoolExecutor(max_workers=8) as ex:
    for res in ex.map(fetch_raw, FOREIGN_SOURCES):
        print(" ", res[0], res[1], "OK" if res[2] else "FAIL", res[3], res[4])

ART_HDR_RE = re.compile(
    r"^\s*Art(?:[ií]culo|\.)\s+(\d+[oº°]?(?:\.?\s*(?:Bis|Ter|Qu[aá]ter|Quinquies|Sexies|Septies|Octies)(?:\s*\d+)?)?(?:-[A-Z](?:\s*Bis)?)?)\s*[\.\-–:°º]?\s*(.*)$",
    re.I
)
TRANS_RE = re.compile(r"^\s*(?:ART[ÍI]CULOS\s+)?TRANSITORIOS?\b", re.I)
REPEALED_RE = re.compile(
    r"(?:\bSe\s+deroga\b|\bArt[ií]culo\s+derogado\b|\bDerogado\b|\bSuprimido\b|\bINEXEQUIBLE\b|\bDEROGADO\s+por\b|\(Derogado\))",
    re.I
)
INTRA_REF_RE = re.compile(
    r"\bart[ií]culo\s+(\d+(?:-[A-Z])?(?:\s+Bis)?)\s+(?:de\s+esta\s+Ley|de\s+este\s+C[óo]digo|de\s+este\s+Estatuto|de\s+este\s+ordenamiento|de\s+la\s+presente\s+Ley|de\s+esta\s+Constituci[óo]n)\b",
    re.I
)

OUTDATED_PATTERNS = {
    "MX": [
        ("outdatedEntity", re.compile(r"\bDistrito\s+Federal\b")),
        ("outdatedCurrency", re.compile(r"\b(?:veces\s+el\s+)?salario\s+m[ií]nimo\s+general\s+vigente\b", re.I)),
        ("outdatedEntity", re.compile(r"\bProcuradur[ií]a\s+General\s+de\s+la\s+Rep[úu]blica\b")),
        ("outdatedEntity", re.compile(r"\bSecretar[ií]a\s+de\s+Comercio\s+y\s+Fomento\s+Industrial\b")),
    ],
    "AR": [
        ("outdatedCurrency", re.compile(r"\baustrales\b|\bpesos\s+ley\s+18\.188\b|\bpesos\s+argentinos\b", re.I)),
        ("outdatedEntity", re.compile(r"\bMunicipalidad\s+de\s+la\s+Ciudad\s+de\s+Buenos\s+Aires\b", re.I)),
    ],
    "CO": [
        ("outdatedEntity", re.compile(r"\bIntendencias\s+y\s+Comisar[ií]as\b|\bSantaf[eé]\s+de\s+Bogot[aá]\b", re.I)),
        ("outdatedCurrency", re.compile(r"\bsalarios?\s+m[ií]nimos?\s+legales?\s+mensuales?\b", re.I)),
    ],
    "CL": [
        ("outdatedCurrency", re.compile(r"\bescudos\b|\bsueldos\s+vitales\b", re.I)),
    ],
    "UY": [
        ("outdatedCurrency", re.compile(r"\bnuevos\s+pesos\b", re.I)),
    ],
}

def norm_art_id(raw_id: str) -> str:
    s = re.sub(r"[oº°]", "", raw_id).strip()
    s = re.sub(r"\.(?=\s|$)", "", s)
    s = re.sub(r"\s+", " ", s)
    return s.upper()

def lean_ident(cc: str, slug: str) -> str:
    s = re.sub(r"[^A-Za-z0-9_]", "_", slug)
    return f"S_{cc}_{s}"

def lean_str(s: str) -> str:
    s = s.replace("\u00a0", " ").replace("\\", "\\\\").replace('"', '\\"').replace("\n", " ").replace("\r", " ").strip()
    return f'"{s[:160]}"'

def html_to_lines(raw_bytes: bytes):
    try:
        txt = raw_bytes.decode("utf-8")
    except UnicodeDecodeError:
        txt = raw_bytes.decode("latin-1", "ignore")
    txt = re.sub(r"<(script|style)[^>]*>.*?</\1>", " ", txt, flags=re.S | re.I)
    txt = re.sub(r"<(?:p|div|br|tr|li|h\d)[^>]*>", "\n", txt, flags=re.I)
    txt = re.sub(r"<[^>]+>", " ", txt)
    txt = html_mod.unescape(txt)
    return [re.sub(r"\s+", " ", ln).strip() for ln in txt.splitlines() if ln.strip()]

def parse_chile_xml(path: str):
    """Parse BCN LeyChile official XML directly into structured articles."""
    raw = open(path, "rb").read()
    root = ET.fromstring(raw)
    articles = []
    for ef in root.iter():
        tag = ef.tag.split("}")[-1]
        if tag == "EstructuraFuncional" and ef.attrib.get("tipoParte", "").lower().startswith("art"):
            if ef.attrib.get("transitorio", "").lower() == "transitorio":
                continue
            derogado = ef.attrib.get("derogado", "").lower() == "derogado"
            nombre = ""
            texto_parts = []
            for ch in ef.iter():
                ctag = ch.tag.split("}")[-1]
                if ctag == "NombreParte" and ch.text and not nombre:
                    nombre = ch.text.strip()
            for ch in ef:
                ctag = ch.tag.split("}")[-1]
                if ctag == "Texto":
                    texto_parts.append("".join(ch.itertext()).strip())
            body = re.sub(r"\s+", " ", " ".join(texto_parts)).strip()
            if not nombre:
                m = re.match(r"Art(?:[ií]culo|\.)\s*(\d+[oº°]?(?:\s*(?:bis|ter|qu[aá]ter))?(?:-[A-Z])?)", body, re.I)
                if m:
                    nombre = m.group(1)
            if not nombre:
                continue
            aid = norm_art_id(re.sub(r"^Art[ií]culo\s*", "", nombre, flags=re.I))
            if not aid or len(aid) > 20:
                continue
            if derogado or (REPEALED_RE.search(body[:180]) and len(body) < 280):
                status = "repealed"
            else:
                status = "inForce"
            articles.append({"id": aid, "status": status, "body": body})
    return articles

def parse_plain_lines(lines):
    articles = []
    cur = None
    in_trans = False
    for s in lines:
        if TRANS_RE.match(s) and len(s) < 40:
            in_trans = True
            continue
        if in_trans:
            continue
        m = ART_HDR_RE.match(s)
        if m:
            aid = norm_art_id(m.group(1))
            rest = m.group(2).strip()
            if re.match(r"^(?:de\s+la|del|de\s+esta|de\s+este|a\s+que|y\s+el|precedente|anterior)\b", rest, re.I):
                if cur:
                    cur["lines"].append(s)
                continue
            cur = {"id": aid, "lines": [s], "repealed": False}
            articles.append(cur)
        elif cur is not None:
            cur["lines"].append(s)
    out = []
    for a in articles:
        body = " ".join(a["lines"])
        if REPEALED_RE.search(body[:240]) and len(body) < 380:
            a["repealed"] = True
        out.append({"id": a["id"], "status": "repealed" if a["repealed"] else "inForce", "body": body})
    return out

# Collect all statutes across all 5 countries
statute_jobs = []
mx_cat = json.load(open(os.path.join(MX_DATA, "catalog.json"), encoding="utf-8"))
for it in mx_cat:
    p = os.path.join(MX_DATA, "txt", it["slug"] + ".txt")
    if os.path.exists(p):
        statute_jobs.append(("MX", it["slug"], it["title"], "txt", p, "diputados.gob.mx"))
for cc, slug, title, fmt, url in FOREIGN_SOURCES:
    p = os.path.join(RAW_DIR, f"{cc}_{slug}.{fmt}")
    if os.path.exists(p) and os.path.getsize(p) > 500:
        statute_jobs.append((cc, slug, title, fmt, p, url))

by_country = {c: {"statutes": 0, "articles": 0, "inForce": 0, "repealed": 0, "refsChecked": 0, "refsOk": 0, "refToRepealed": 0, "dangling": 0, "outdated": 0} for c in ("MX", "CL", "CO", "AR", "UY")}
all_faults = []
fault_counts = Counter()
kernel_certs = []
country_mods = {c: [] for c in ("MX", "CL", "CO", "AR", "UY")}
used_mods = set()

for cc, slug, title, fmt, path, src in statute_jobs:
    if fmt == "xml":
        try:
            arts = parse_chile_xml(path)
        except Exception as e:
            print("XML parse err", cc, slug, e)
            continue
    elif fmt == "html":
        arts = parse_plain_lines(html_to_lines(open(path, "rb").read()))
    else:
        lines = [ln.strip() for ln in open(path, encoding="utf-8", errors="ignore").read().splitlines() if ln.strip()]
        arts = parse_plain_lines(lines)

    if not arts:
        continue

    art_map = {}
    for a in arts:
        if a["id"] not in art_map:
            art_map[a["id"]] = a

    mod = lean_ident(cc, slug)
    if mod in used_mods:
        mod += "_2"
    used_mods.add(mod)
    country_mods[cc].append(mod)

    # Audit intra-law refs & outdated entities
    law_ref_rep = []
    law_dang = []
    for a in art_map.values():
        if a["status"] != "inForce":
            continue
        body = a["body"]
        for rm in INTRA_REF_RE.finditer(body):
            target = norm_art_id(rm.group(1))
            by_country[cc]["refsChecked"] += 1
            excerpt = body[max(0, rm.start()-30):min(len(body), rm.end()+50)].strip()
            if target not in art_map:
                f = {"country": cc, "law": slug, "title": title, "article": a["id"], "kind": "danglingArticle", "target": target, "excerpt": excerpt}
                all_faults.append(f); law_dang.append(f); fault_counts["danglingArticle"] += 1; by_country[cc]["dangling"] += 1
            elif art_map[target]["status"] == "repealed":
                f = {"country": cc, "law": slug, "title": title, "article": a["id"], "kind": "refToRepealed", "target": target, "excerpt": excerpt}
                all_faults.append(f); law_ref_rep.append(f); fault_counts["refToRepealed"] += 1; by_country[cc]["refToRepealed"] += 1
            else:
                by_country[cc]["refsOk"] += 1
        for kind, pat in OUTDATED_PATTERNS.get(cc, []):
            om = pat.search(body)
            if om:
                excerpt = body[max(0, om.start()-35):min(len(body), om.end()+45)].strip()
                all_faults.append({"country": cc, "law": slug, "title": title, "article": a["id"], "kind": kind, "target": om.group(0), "excerpt": excerpt})
                fault_counts[kind] += 1; by_country[cc]["outdated"] += 1

    # Write chunked Lean 4 module
    art_items = list(art_map.items())
    chunk_size = 250
    lean_lines = ["import LatamLaw.Kernel.Basic", "", "open LatamLaw", "", f"namespace LatamLaw.{cc}.{mod}", ""]
    cnames = []
    for ci in range(0, max(1, len(art_items)), chunk_size):
        cn = f"articles_{ci // chunk_size}"
        cnames.append(cn)
        lean_lines.append(f"private def {cn} : List Article := [")
        for aid, a in art_items[ci:ci+chunk_size]:
            st = "Status.repealed" if a["status"] == "repealed" else "Status.inForce"
            lean_lines.append(f'  {{ id := {lean_str(aid)}, status := {st} }},')
        lean_lines.append("]\n")
    lean_lines.extend([
        "def statute : Statute := {",
        f"  country := Country.{cc},",
        f"  slug := {lean_str(slug)},",
        f"  title := {lean_str(title)},",
        f"  source := {lean_str(src)},",
        f"  articles := {' ++ '.join(cnames)}",
        "}",
        "",
        f"end LatamLaw.{cc}.{mod}",
    ])
    open(os.path.join(ROOT, "LatamLaw", cc, f"{mod}.lean"), "w", encoding="utf-8").write("\n".join(lean_lines) + "\n")

    # Collect kernel-verified fault certs across ALL countries (prioritize non-MX so all 5 countries are represented!)
    cap_per_law = 5 if cc != "MX" else 2
    for f in (law_ref_rep + law_dang)[:cap_per_law]:
        if len(kernel_certs) < 60:
            kernel_certs.append((cc, mod, f))

    by_country[cc]["statutes"] += 1
    by_country[cc]["articles"] += len(art_map)
    by_country[cc]["inForce"] += sum(1 for a in art_map.values() if a["status"] == "inForce")
    by_country[cc]["repealed"] += sum(1 for a in art_map.values() if a["status"] == "repealed")

# Write per-country index files
for cc, mods in country_mods.items():
    open(os.path.join(ROOT, "LatamLaw", f"{cc}.lean"), "w", encoding="utf-8").write(
        "\n".join(f"import LatamLaw.{cc}.{m}" for m in mods) + "\n"
    )

# Write kernel-verified Faults/Verified.lean
cert_imports = sorted(set(f"import LatamLaw.{cc}.{m}" for cc, m, _ in kernel_certs))
vlines = ["import LatamLaw.Kernel.Basic"] + cert_imports + [
    "",
    "set_option maxRecDepth 80000",
    "set_option maxHeartbeats 6000000",
    "",
    "open LatamLaw",
    "",
    "namespace LatamLaw.Faults.Verified",
    ""
]
seen_thm = set()
for idx, (cc, mod, f) in enumerate(kernel_certs, 1):
    tname = f"fault_{idx}_{cc}_{re.sub(r'[^A-Za-z0-9]', '_', f['law'])}_{re.sub(r'[^A-Za-z0-9]', '_', f['article'])}_to_{re.sub(r'[^A-Za-z0-9]', '_', f['target'])}"
    if tname in seen_thm:
        continue
    seen_thm.add(tname)
    if f["kind"] == "refToRepealed":
        vlines.append(f"/-- [{cc}] {f['law']} Art. {f['article']} cites repealed Art. {f['target']}: {f['excerpt'][:90]} -/")
        vlines.append(f"theorem {tname} : LatamLaw.{cc}.{mod}.statute.isRepealed {lean_str(f['target'])} = true := by decide\n")
    elif f["kind"] == "danglingArticle":
        vlines.append(f"/-- [{cc}] {f['law']} Art. {f['article']} cites non-existent Art. {f['target']}: {f['excerpt'][:90]} -/")
        vlines.append(f"theorem {tname} : LatamLaw.{cc}.{mod}.statute.hasArticle {lean_str(f['target'])} = false := by decide\n")
vlines.append("end LatamLaw.Faults.Verified")
open(os.path.join(ROOT, "LatamLaw", "Faults", "Verified.lean"), "w", encoding="utf-8").write("\n".join(vlines) + "\n")

# Top-level LatamLaw.lean
open(os.path.join(ROOT, "LatamLaw.lean"), "w", encoding="utf-8").write(
"""import LatamLaw.Kernel.Basic
import LatamLaw.MX
import LatamLaw.CL
import LatamLaw.CO
import LatamLaw.AR
import LatamLaw.UY
import LatamLaw.Faults.Verified
import LatamLaw.Semantic.CrossBorderTax
"""
)

totals = {
    "countries": sum(1 for v in by_country.values() if v["statutes"] > 0),
    "statutes": sum(v["statutes"] for v in by_country.values()),
    "articles": sum(v["articles"] for v in by_country.values()),
    "inForce": sum(v["inForce"] for v in by_country.values()),
    "repealed": sum(v["repealed"] for v in by_country.values()),
    "refsChecked": sum(v["refsChecked"] for v in by_country.values()),
    "refsOk": sum(v["refsOk"] for v in by_country.values()),
    "kernelVerifiedFaultTheorems": len(seen_thm),
    "faultsByKind": dict(fault_counts.most_common()),
    "byCountry": by_country,
}
open(os.path.join(RES_DIR, "latam_summary.json"), "w", encoding="utf-8").write(json.dumps(totals, ensure_ascii=False, indent=2))
open(os.path.join(RES_DIR, "latam_faults.json"), "w", encoding="utf-8").write(json.dumps(all_faults, ensure_ascii=False, indent=2))
print("===LATAM_SUMMARY===")
print(json.dumps(totals, ensure_ascii=False, indent=2))
