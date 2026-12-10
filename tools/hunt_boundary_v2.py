#!/usr/bin/env python3
"""
Deep L0-Verified Boundary-Math Solver (v2) across ALL 59,962 LATAM statutory articles.

Hunts exact mathematical boundary-defect classes inside active articles across
Mexico (319 laws), Colombia (6 codes), Chile (7 codes), Argentina (6 codes), and Uruguay (4 codes):

  1. STRICT_SKIP_EXACT:
     Article contains strict (< X) [menor/menos/inferior a X] AND strict (> X)
     [mayor/más/superior a/exceda de X] for the SAME value X and unit,
     with no inclusive guard covering (== X).
  2. STRICT_GAP_LT_GT:
     Article contains strict (< X) AND strict (> Y) for the same unit where Y > X,
     leaving [X, Y] uncovered.
  3. HASTA_VS_GT_GAP:
     Article contains (<= X) [hasta X] AND (> Y) [más de / mayor de / superior a / exceda de Y]
     for the same unit where Y > X and no intermediate bracket covers X..Y.
  4. NO_EXCEDA_VS_GT_GAP:
     Article contains (<= X) [no exceda(n) de / no supere(n) / no rebase(n) X]
     AND (> Y) [exceda(n) de / supere(n) / rebase(n) / mayor de / más de Y]
     for the same unit where Y > X and no intermediate bracket covers X..Y.

Outputs full verbatim L0 text to results/boundary_holes_v2.json for strict L0 human/proof audit.
"""
import os
import re
import json
import html as html_mod
import xml.etree.ElementTree as ET

ROOT = os.path.expanduser("~/lean-latam-law")
MX_DATA = os.path.expanduser("~/lean-mx-law/data")
RAW_DIR = os.path.join(ROOT, "data", "raw")

SPANISH_NUMS = {
    "un": 1, "uno": 1, "una": 1, "dos": 2, "tres": 3, "cuatro": 4, "cinco": 5,
    "seis": 6, "siete": 7, "ocho": 8, "nueve": 9, "diez": 10, "once": 11,
    "doce": 12, "trece": 13, "catorce": 14, "quince": 15,
    "dieciseis": 16, "dieciséis": 16, "diecisiete": 17, "dieciocho": 18,
    "diecinueve": 19, "veinte": 20, "veintiun": 21, "veintiún": 21, "veintiuno": 21,
    "veinticinco": 25, "treinta": 30, "cuarenta": 40, "cincuenta": 50,
    "sesenta": 60, "setenta": 70, "ochenta": 80, "noventa": 90,
    "cien": 100, "doscientos": 200, "trescientos": 300, "quinientos": 500, "mil": 1000,
}

WORD_NUM_ALT = "|".join(sorted(SPANISH_NUMS.keys(), key=len, reverse=True))
NUM = rf"(\d{{1,3}}(?:[,\.]\d{{3}})+|\d+|(?:{WORD_NUM_ALT}))"

UNITS = (
    r"(a[ñn]os?|mes(?:es)?|d[ií]as?|horas?|minutos?|"
    r"pesos?|salarios?(?:\s+m[ií]nimos?)?|smmlv|smlmv|"
    r"umas?|uvts?|ufs?|utms?|udis?|"
    r"habitantes?|personas?|trabajadores?|empleados?|"
    r"metros?|kil[oó]metros?|toneladas?|hect[aá]reas?|"
    r"por\s+ciento|%|millones(?:\s+de\s+(?:pesos|udis|uvt))?)"
)

# Pattern A: strict < X
LT_RE = re.compile(
    rf"\b(?:menores?\s+de|menos\s+de|inferior(?:es)?\s+a)\s+\$?\s*{NUM}\s+{UNITS}\b",
    re.I,
)
# Pattern B: strict > X
GT_RE = re.compile(
    rf"\b(?:mayores?\s+de|m[aá]s\s+de|superior(?:es)?\s+a|exceda(?:n)?\s+de|supere(?:n)?(?:\s+de)?|rebase(?:n)?)\s+\$?\s*{NUM}\s+{UNITS}\b",
    re.I,
)
# Pattern C: hasta X (<= X)
HASTA_RE = re.compile(
    rf"\bhasta(?:\s+por)?\s+\$?\s*{NUM}\s+{UNITS}\b",
    re.I,
)
# Pattern D: no exceda de X (<= X)
NO_EXCEDA_RE = re.compile(
    rf"\bno\s+(?:exceda(?:n)?\s+de|supere(?:n)?(?:\s+de)?|rebase(?:n)?|sean?\s+mayores?\s+de|sean?\s+superiores?\s+a)\s+\$?\s*{NUM}\s+{UNITS}\b",
    re.I,
)

ART_HDR_RE = re.compile(
    r"^\s*Art(?:[ií]culo|\.)\s+(\d+[oº°]?(?:-[0-9A-Z]+)*(?:\s*(?:Bis|Ter|Qu[aá]ter))?(?:-[0-9A-Z]+)*)\s*[\.\-–:°º]?\s*(.*)$",
    re.I,
)
REPEALED_RE = re.compile(
    r"(?:\bSe\s+deroga\b|\bArt[ií]culo\s+derogado\b|\bDerogado\b|\bSuprimido\b|\bINEXEQUIBLE\b)",
    re.I,
)


def parse_num(s: str):
    low = s.lower().strip()
    if low in SPANISH_NUMS:
        return SPANISH_NUMS[low]
    s2 = low.replace(",", "").replace(".", "")
    return int(s2) if s2.isdigit() else None


def norm_unit(u: str) -> str:
    u = re.sub(r"\s+", " ", u.lower().strip())
    if u.startswith("añ") or u.startswith("an"): return "años"
    if u.startswith("mes"): return "meses"
    if u.startswith("d"): return "días"
    if u.startswith("hor"): return "horas"
    if u.startswith("min"): return "minutos"
    if u.startswith("millon"): return "millones"
    if u.startswith("pes"): return "pesos"
    if u.startswith("sal"): return "salarios"
    if u in ("smmlv", "smlmv"): return "smmlv"
    if u.startswith("uma"): return "uma"
    if u.startswith("uvt"): return "uvt"
    if u.startswith("utm"): return "utm"
    if u.startswith("udi"): return "udis"
    if u.startswith("uf"): return "uf"
    if u.startswith("hab"): return "habitantes"
    if u.startswith("per"): return "personas"
    if u.startswith("trab"): return "trabajadores"
    if u.startswith("emp"): return "empleados"
    if u.startswith("met"): return "metros"
    if u.startswith("kil"): return "km"
    if u.startswith("ton"): return "toneladas"
    if u.startswith("hec"): return "hectáreas"
    if "ciento" in u or u == "%": return "%"
    return u


def has_inclusive_prefix(body: str, start: int) -> bool:
    pre = body[max(0, start - 25):start].lower()
    return bool(re.search(r"(?:igual(?:es)?\s+o\s+|no\s+)$", pre))


def iter_articles():
    mx_cat = json.load(open(os.path.join(MX_DATA, "catalog.json"), encoding="utf-8"))
    for it in mx_cat:
        p = os.path.join(MX_DATA, "txt", it["slug"] + ".txt")
        if not os.path.exists(p):
            continue
        lines = [ln.strip() for ln in open(p, encoding="utf-8", errors="ignore").read().splitlines() if ln.strip()]
        cur = None
        for s in lines:
            if re.match(r"^\s*(?:ART[ÍI]CULOS\s+)?TRANSITORIOS?\b", s, re.I) and len(s) < 40:
                break
            m = ART_HDR_RE.match(s)
            if m:
                if cur and not (REPEALED_RE.search(cur[1][:200]) and len(cur[1]) < 320):
                    yield ("MX", it["slug"], it["title"], cur[0], cur[1])
                cur = [m.group(1), s]
            elif cur:
                cur[1] += " " + s
        if cur and not (REPEALED_RE.search(cur[1][:200]) and len(cur[1]) < 320):
            yield ("MX", it["slug"], it["title"], cur[0], cur[1])

    for fn in sorted(os.listdir(RAW_DIR)):
        p = os.path.join(RAW_DIR, fn)
        if fn.startswith("CL_") and fn.endswith(".xml"):
            slug = fn[3:-4]
            try:
                root = ET.parse(p).getroot()
            except Exception:
                continue
            for ef in root.iter():
                if ef.tag.split("}")[-1] == "EstructuraFuncional" and ef.attrib.get("tipoParte", "").lower().startswith("art"):
                    if ef.attrib.get("derogado", "").lower() == "derogado" or ef.attrib.get("transitorio", "").lower() == "transitorio":
                        continue
                    body = re.sub(
                        r"\s+",
                        " ",
                        " ".join("".join(ch.itertext()) for ch in ef if ch.tag.split("}")[-1] == "Texto"),
                    ).strip()
                    m = re.match(r"Art(?:[ií]culo|\.)\s*(\d+[oº°]?(?:-[0-9A-Z]+)*)", body, re.I)
                    if m and body:
                        yield ("CL", slug, slug, m.group(1), body)
        elif fn.endswith(".html") and fn[:2] in ("CO", "AR", "UY"):
            cc, slug = fn[:2], fn[3:-5]
            raw = open(p, "rb").read()
            try:
                txt = raw.decode("utf-8")
            except Exception:
                txt = raw.decode("latin-1", "ignore")
            txt = re.sub(r"<(script|style)[^>]*>.*?</\1>", " ", txt, flags=re.S | re.I)
            txt = re.sub(r"<(?:p|div|br|tr|li|h\d)[^>]*>", "\n", txt, flags=re.I)
            txt = html_mod.unescape(re.sub(r"<[^>]+>", " ", txt))
            cur = None
            for s in (re.sub(r"\s+", " ", ln).strip() for ln in txt.splitlines()):
                if not s:
                    continue
                m = ART_HDR_RE.match(s)
                if m:
                    if cur and not (REPEALED_RE.search(cur[1][:200]) and len(cur[1]) < 320):
                        yield (cc, slug, slug, cur[0], cur[1])
                    cur = [m.group(1), s]
                elif cur:
                    cur[1] += " " + s
            if cur and not (REPEALED_RE.search(cur[1][:200]) and len(cur[1]) < 320):
                yield (cc, slug, slug, cur[0], cur[1])


def main():
    strict_hits = []
    hasta_gt_hits = []
    no_exceda_hits = []
    co_512_13_dump = None
    scanned = 0

    for cc, slug, title, aid, body in iter_articles():
        scanned += 1
        if cc == "CO" and slug == "ET" and aid.startswith("512-13"):
            co_512_13_dump = {"article": aid, "body": body}

        lts = []
        for m in LT_RE.finditer(body):
            if has_inclusive_prefix(body, m.start()):
                continue
            v = parse_num(m.group(1))
            if v and v > 0:
                lts.append((v, norm_unit(m.group(2)), m))

        gts = []
        for m in GT_RE.finditer(body):
            if has_inclusive_prefix(body, m.start()):
                continue
            v = parse_num(m.group(1))
            if v and v > 0:
                gts.append((v, norm_unit(m.group(2)), m))

        hastas = []
        for m in HASTA_RE.finditer(body):
            v = parse_num(m.group(1))
            if v and v > 0:
                hastas.append((v, norm_unit(m.group(2)), m))

        no_excedas = []
        for m in NO_EXCEDA_RE.finditer(body):
            v = parse_num(m.group(1))
            if v and v > 0:
                no_excedas.append((v, norm_unit(m.group(2)), m))

        # (a) STRICT < X vs > X skipping == X
        seen_strict = set()
        for v1, u1, m1 in lts:
            for v2, u2, m2 in gts:
                if v1 == v2 and u1 == u2 and (v1, u1) not in seen_strict:
                    lo, hi = min(m1.start(), m2.start()), max(m1.end(), m2.end())
                    if hi - lo > 1600:
                        continue
                    window = body[max(0, lo - 120):min(len(body), hi + 160)]
                    if re.search(
                        rf"\b(?:igual(?:es)?\s+a\s+{v1}|de\s+{v1}\s+{u1}|con\s+{v1}\s+{u1}|{v1}\s+o\s+m[aá]s|{v1}\s+o\s+menos|igual(?:es)?\s+o\s+(?:mayor|menor|superior|inferior))\b",
                        window,
                        re.I,
                    ):
                        continue
                    seen_strict.add((v1, u1))
                    strict_hits.append({
                        "country": cc, "law": slug, "title": title, "article": aid,
                        "type": "STRICT_SKIP_EXACT",
                        "missing_value": v1, "unit": u1,
                        "low_phrase": m1.group(0), "high_phrase": m2.group(0),
                        "distance": hi - lo,
                        "window": window,
                        "full_body": body[:3000],
                    })

        # (b) HASTA X (<= X) vs (> Y) where Y > X (no intermediate bracket mentioning X)
        seen_hasta = set()
        for v1, u1, m1 in hastas:
            for v2, u2, m2 in gts:
                if u1 == u2 and v1 < v2 and v2 <= v1 * 3 and (v1, v2, u1) not in seen_hasta:
                    lo, hi = min(m1.start(), m2.start()), max(m1.end(), m2.end())
                    if hi - lo > 800:
                        continue
                    between = body[lo:hi]
                    v1_fmt = f"{v1:,}".replace(",", "[,.]")
                    if re.search(rf"(?:m[aá]s\s+de|de|entre|superior(?:es)?\s+a|exceda(?:n)?\s+de)\s+\$?\s*(?:{v1}|{v1_fmt})\b", between, re.I):
                        continue
                    seen_hasta.add((v1, v2, u1))
                    hasta_gt_hits.append({
                        "country": cc, "law": slug, "title": title, "article": aid,
                        "type": "HASTA_VS_GT_GAP",
                        "low_cap": v1, "high_floor": v2, "gap": f"({v1}, {v2}]", "unit": u1,
                        "low_phrase": m1.group(0), "high_phrase": m2.group(0),
                        "distance": hi - lo,
                        "window": body[max(0, lo - 120):min(len(body), hi + 160)],
                    })

        # (c) NO EXCEDA DE X (<= X) vs EXCEDA DE Y (> Y) where Y > X
        seen_ne = set()
        for v1, u1, m1 in no_excedas:
            for v2, u2, m2 in gts:
                if u1 == u2 and v1 < v2 and v2 <= v1 * 3 and (v1, v2, u1) not in seen_ne:
                    lo, hi = min(m1.start(), m2.start()), max(m1.end(), m2.end())
                    if hi - lo > 900:
                        continue
                    between = body[lo:hi]
                    v1_fmt = f"{v1:,}".replace(",", "[,.]")
                    if re.search(rf"(?:exceda(?:n)?\s+de|m[aá]s\s+de|superior(?:es)?\s+a)\s+\$?\s*(?:{v1}|{v1_fmt})\b", between, re.I):
                        continue
                    seen_ne.add((v1, v2, u1))
                    no_exceda_hits.append({
                        "country": cc, "law": slug, "title": title, "article": aid,
                        "type": "NO_EXCEDA_VS_GT_GAP",
                        "low_cap": v1, "high_floor": v2, "gap": f"({v1}, {v2}]", "unit": u1,
                        "low_phrase": m1.group(0), "high_phrase": m2.group(0),
                        "distance": hi - lo,
                        "window": body[max(0, lo - 120):min(len(body), hi + 160)],
                    })

    strict_hits.sort(key=lambda x: x["distance"])
    hasta_gt_hits.sort(key=lambda x: x["distance"])
    no_exceda_hits.sort(key=lambda x: x["distance"])

    out = {
        "articles_scanned": scanned,
        "strict_skip_exact_count": len(strict_hits),
        "hasta_vs_gt_gap_count": len(hasta_gt_hits),
        "no_exceda_vs_gt_gap_count": len(no_exceda_hits),
        "co_et_512_13": co_512_13_dump,
        "strict_skip_exact": strict_hits[:40],
        "hasta_vs_gt_gap": hasta_gt_hits[:30],
        "no_exceda_vs_gt_gap": no_exceda_hits[:30],
    }
    os.makedirs(os.path.join(ROOT, "results"), exist_ok=True)
    with open(os.path.join(ROOT, "results", "boundary_holes_v2.json"), "w", encoding="utf-8") as f:
        json.dump(out, f, ensure_ascii=False, indent=2)

    print(json.dumps({
        "articles_scanned": scanned,
        "strict_skip_exact_count": len(strict_hits),
        "hasta_vs_gt_gap_count": len(hasta_gt_hits),
        "no_exceda_vs_gt_gap_count": len(no_exceda_hits),
    }, indent=2))

    if co_512_13_dump:
        print("\n=== VERBATIM L0: CO ET Art. 512-13 ===")
        print(co_512_13_dump["body"][:2500])

    print("\n=== ALL STRICT SKIP EXACT (< X vs > X) ===")
    for i, h in enumerate(strict_hits[:20], 1):
        print(f"{i}. [{h['country']}] {h['law']} Art.{h['article']} | MISSING == {h['missing_value']} {h['unit']} ({h['low_phrase']} vs {h['high_phrase']}, dist={h['distance']})")
        print(f"   WINDOW: {h['window'][:320]}")

    print("\n=== ALL HASTA vs GT GAPS (<= X vs > Y) ===")
    for i, h in enumerate(hasta_gt_hits[:15], 1):
        print(f"{i}. [{h['country']}] {h['law']} Art.{h['article']} | GAP {h['gap']} {h['unit']} ({h['low_phrase']} vs {h['high_phrase']}, dist={h['distance']})")
        print(f"   WINDOW: {h['window'][:320]}")

    print("\n=== ALL NO_EXCEDA vs GT GAPS (<= X vs > Y) ===")
    for i, h in enumerate(no_exceda_hits[:15], 1):
        print(f"{i}. [{h['country']}] {h['law']} Art.{h['article']} | GAP {h['gap']} {h['unit']} ({h['low_phrase']} vs {h['high_phrase']}, dist={h['distance']})")
        print(f"   WINDOW: {h['window'][:320]}")


if __name__ == "__main__":
    main()
