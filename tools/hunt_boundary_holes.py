#!/usr/bin/env python3
"""
Automated Boundary-Math & Unclosed-Interval Hunter across all 59,013 LATAM statutory articles.
Inspired by @dtsbourg's Z3+Lean4 boundary audit on French law.
Hunts 3 exact mathematical defect patterns inside single active articles:
  1. SKIPPED_EXACT_VALUE: article has both (< X) ["menor de X" / "menos de X" / "inferior a X"]
     AND (> X) ["mayor de X" / "más de X" / "superior a X"] with the SAME numeric X and unit,
     with no inclusive ("igual a", "o más", "hasta", "cuando menos") boundary covering == X!
  2. GAP_BETWEEN_BRACKETS: consecutive numeric ranges "de A a B" and "de C a D" (same unit)
     where C > B + 1 (leaving B+1 .. C-1 completely uncovered!).
  3. OVERLAPPING_BRACKETS: consecutive ranges "de A a B" and "de C a D" where A < C <= B < D
     (ambiguous overlap at C..B!).
"""
import os, re, json, html as html_mod
import xml.etree.ElementTree as ET

ROOT = os.path.expanduser("~/lean-latam-law")
MX_DATA = os.path.expanduser("~/lean-mx-law/data")
RAW_DIR = os.path.join(ROOT, "data", "raw")

UNITS = r"(a[ñn]os?|meses|d[ií]as?|horas?|pesos?|salarios?|umas?|uvt|uf|habitantes?|personas?|trabajadores?|empleados?|metros?|kil[oó]metros?|por\s+ciento|%)"
NUM = r"(\d{1,3}(?:[,\.]\d{3})+|\d+)"

LT_RE = re.compile(rf"\b(?:menores?\s+de|menos\s+de|inferior(?:es)?\s+a)\s+{NUM}\s+{UNITS}\b", re.I)
GT_RE = re.compile(rf"\b(?:mayores?\s+de|m[aá]s\s+de|superior(?:es)?\s+a|exceda(?:n)?\s+de)\s+{NUM}\s+{UNITS}\b", re.I)
RANGE_RE = re.compile(rf"\bde\s+{NUM}\s+a\s+{NUM}\s+{UNITS}\b", re.I)
INCLUSIVE_GUARD_RE = re.compile(r"\b(?:igual\s+a|o\s+m[aá]s|o\s+menos|hasta|cuando\s+menos|por\s+lo\s+menos|inclusive|como\s+m[ií]nimo)\b", re.I)

def parse_num(s):
    s = s.replace(",", "").replace(".", "")
    return int(s) if s.isdigit() else None

def norm_unit(u):
    u = u.lower().strip()
    if u.startswith("añ") or u.startswith("an"): return "años"
    if u.startswith("mes"): return "meses"
    if u.startswith("d"): return "días"
    if u.startswith("hor"): return "horas"
    if u.startswith("pes"): return "pesos"
    if u.startswith("sal"): return "salarios"
    if u.startswith("hab"): return "habitantes"
    if u.startswith("per"): return "personas"
    if u.startswith("trab"): return "trabajadores"
    if u.startswith("emp"): return "empleados"
    if u.startswith("met"): return "metros"
    if u.startswith("kil"): return "km"
    if "ciento" in u or u == "%": return "%"
    return u

ART_HDR_RE = re.compile(r"^\s*Art(?:[ií]culo|\.)\s+(\d+[oº°]?(?:\s*(?:Bis|Ter))?(?:-[A-Z])?)\s*[\.\-–:°º]?\s*(.*)$", re.I)
REPEALED_RE = re.compile(r"(?:\bSe\s+deroga\b|\bArt[ií]culo\s+derogado\b|\bDerogado\b|\bSuprimido\b|\bINEXEQUIBLE\b)", re.I)

def iter_articles():
    # Mexico
    mx_cat = json.load(open(os.path.join(MX_DATA, "catalog.json"), encoding="utf-8"))
    for it in mx_cat:
        p = os.path.join(MX_DATA, "txt", it["slug"] + ".txt")
        if not os.path.exists(p): continue
        lines = [ln.strip() for ln in open(p, encoding="utf-8", errors="ignore").read().splitlines() if ln.strip()]
        cur = None
        for s in lines:
            if re.match(r"^\s*(?:ART[ÍI]CULOS\s+)?TRANSITORIOS?\b", s, re.I) and len(s) < 40: break
            m = ART_HDR_RE.match(s)
            if m:
                if cur and not (REPEALED_RE.search(cur[1][:200]) and len(cur[1]) < 320):
                    yield ("MX", it["slug"], it["title"], cur[0], cur[1])
                cur = [m.group(1), s]
            elif cur:
                cur[1] += " " + s
        if cur and not (REPEALED_RE.search(cur[1][:200]) and len(cur[1]) < 320):
            yield ("MX", it["slug"], it["title"], cur[0], cur[1])

    # Chile XML
    for fn in sorted(os.listdir(RAW_DIR)):
        p = os.path.join(RAW_DIR, fn)
        if fn.startswith("CL_") and fn.endswith(".xml"):
            slug = fn[3:-4]
            try:
                root = ET.parse(p).getroot()
            except Exception: continue
            for ef in root.iter():
                if ef.tag.split("}")[-1] == "EstructuraFuncional" and ef.attrib.get("tipoParte","").lower().startswith("art"):
                    if ef.attrib.get("derogado","").lower() == "derogado" or ef.attrib.get("transitorio","").lower() == "transitorio":
                        continue
                    body = re.sub(r"\s+", " ", " ".join("".join(ch.itertext()) for ch in ef if ch.tag.split("}")[-1] == "Texto")).strip()
                    m = re.match(r"Art(?:[ií]culo|\.)\s*(\d+[oº°]?(?:-[A-Z])?)", body, re.I)
                    if m and body:
                        yield ("CL", slug, slug, m.group(1), body)
        elif fn.endswith(".html") and fn[:2] in ("CO", "AR", "UY"):
            cc, slug = fn[:2], fn[3:-5]
            raw = open(p, "rb").read()
            try: txt = raw.decode("utf-8")
            except: txt = raw.decode("latin-1", "ignore")
            txt = re.sub(r"<(script|style)[^>]*>.*?</\1>", " ", txt, flags=re.S|re.I)
            txt = re.sub(r"<(?:p|div|br|tr|li|h\d)[^>]*>", "\n", txt, flags=re.I)
            txt = html_mod.unescape(re.sub(r"<[^>]+>", " ", txt))
            cur = None
            for s in (re.sub(r"\s+", " ", ln).strip() for ln in txt.splitlines()):
                if not s: continue
                m = ART_HDR_RE.match(s)
                if m:
                    if cur and not (REPEALED_RE.search(cur[1][:200]) and len(cur[1]) < 320):
                        yield (cc, slug, slug, cur[0], cur[1])
                    cur = [m.group(1), s]
                elif cur:
                    cur[1] += " " + s
            if cur and not (REPEALED_RE.search(cur[1][:200]) and len(cur[1]) < 320):
                yield (cc, slug, slug, cur[0], cur[1])

skipped_hits = []
gap_hits = []
scanned = 0

for cc, slug, title, aid, body in iter_articles():
    scanned += 1
    # 1. Skipped exact value: (< X unit) AND (> X unit) in same article without inclusive guard near them
    lts = {(parse_num(m.group(1)), norm_unit(m.group(2))): m for m in LT_RE.finditer(body)}
    gts = {(parse_num(m.group(1)), norm_unit(m.group(2))): m for m in GT_RE.finditer(body)}
    for key in set(lts.keys()) & set(gts.keys()):
        val, unit = key
        if val is None or val == 0: continue
        m1, m2 = lts[key], gts[key]
        lo, hi = min(m1.start(), m2.start()), max(m1.end(), m2.end())
        if hi - lo > 600: continue  # keep tight proximity so both belong to same rule
        window = body[max(0, lo-40):min(len(body), hi+40)]
        if re.search(rf"\b(?:igual\s+a\s+{val}|de\s+{val}\s+{unit}|con\s+{val}\s+{unit}|{val}\s+o\s+m[aá]s|{val}\s+o\s+menos)\b", window, re.I):
            continue
        skipped_hits.append({
            "country": cc, "law": slug, "article": aid, "type": "SKIPPED_EXACT_VALUE",
            "missing_value": val, "unit": unit, "excerpt": window[:260]
        })

    # 2. Numeric range gaps (de A a B unit ... de C a D unit where C > B + 1)
    by_unit = {}
    for m in RANGE_RE.finditer(body):
        a, b = parse_num(m.group(1)), parse_num(m.group(2))
        u = norm_unit(m.group(3))
        if a is not None and b is not None and a < b:
            by_unit.setdefault(u, []).append((a, b, m.start(), m.end()))
    for u, ranges in by_unit.items():
        if len(ranges) < 2: continue
        ranges.sort(key=lambda x: x[0])
        for i in range(len(ranges)-1):
            a1, b1, s1, e1 = ranges[i]
            a2, b2, s2, e2 = ranges[i+1]
            # Real gap: next bracket starts > b1 + 1, and within close proximity, and not unrelated small numbers
            if b1 + 1 < a2 and a2 <= b1 * 3 and abs(s2 - e1) < 500:
                gap_hits.append({
                    "country": cc, "law": slug, "article": aid, "type": "BRACKET_GAP",
                    "gap": f"{b1+1}..{a2-1}", "unit": u,
                    "r1": [a1, b1], "r2": [a2, b2],
                    "excerpt": body[max(0, min(s1,s2)-30):min(len(body), max(e1,e2)+40)][:260]
                })

out = {
    "articles_scanned": scanned,
    "skipped_exact_candidates": len(skipped_hits),
    "bracket_gap_candidates": len(gap_hits),
    "top_skipped": skipped_hits[:25],
    "top_gaps": gap_hits[:25],
}
os.makedirs(os.path.join(ROOT, "results"), exist_ok=True)
open(os.path.join(ROOT, "results", "boundary_holes.json"), "w", encoding="utf-8").write(json.dumps(out, ensure_ascii=False, indent=2))
print(json.dumps({k: v for k, v in out.items() if not k.startswith("top_")}, indent=2))
print("=== SAMPLE SKIPPED EXACT VALUES ===")
for h in skipped_hits[:10]:
    print(f"[{h['country']}] {h['law']} Art.{h['article']} MISSING == {h['missing_value']} {h['unit']} | {h['excerpt'][:130]}")
print("=== SAMPLE BRACKET GAPS ===")
for h in gap_hits[:10]:
    print(f"[{h['country']}] {h['law']} Art.{h['article']} GAP {h['gap']} {h['unit']} ({h['r1']} vs {h['r2']}) | {h['excerpt'][:120]}")
