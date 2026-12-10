#!/usr/bin/env python3
"""
Cross-Law (Inter-Statute) Citation Graph & Fault Verifier across ALL 319 Mexican Federal Laws.
Finds live articles in Statute A citing an article in Statute B (e.g. 'artículo 84 de la Ley del Impuesto sobre la Renta')
where Statute B's cited article is either EXPLICITLY REPEALED (derogado) or DOES NOT EXIST!
"""
import os, re, json

MX_DATA = os.path.expanduser("~/lean-mx-law/data")
LATAM_RES = os.path.expanduser("~/lean-latam-law/results")
os.makedirs(LATAM_RES, exist_ok=True)

ART_HDR_RE = re.compile(
    r"^\s*Art[ií]culo\s+(\d+[oº°]?(?:\s*(?:Bis|Ter|Qu[aá]ter))?(?:-[A-Z](?:\s*Bis)?)?)\s*[\.\-–:]?\s*(.*)$",
    re.I
)
REPEALED_RE = re.compile(r"(?:\bSe\s+deroga\b|\bArt[ií]culo\s+derogado\b|\bDerogado\s+DOF\b)", re.I)

# Major Mexican federal statutes frequently cited by name across other federal laws
TARGET_LAWS = [
    ("CPEUM", r"Constituci[óo]n\s+Pol[ií]tica\s+de\s+los\s+Estados\s+Unidos\s+Mexicanos"),
    ("CFF", r"C[óo]digo\s+Fiscal\s+de\s+la\s+Federaci[óo]n"),
    ("LISR", r"Ley\s+del\s+Impuesto\s+sobre\s+la\s+Renta"),
    ("LIVA", r"Ley\s+del\s+Impuesto\s+al\s+Valor\s+Agregado"),
    ("LFT", r"Ley\s+Federal\s+del\s+Trabajo"),
    ("CCF", r"C[óo]digo\s+Civil\s+Federal"),
    ("CCom", r"C[óo]digo\s+de\s+Comercio"),
    ("CPF", r"C[óo]digo\s+Penal\s+Federal"),
    ("CNPP", r"C[óo]digo\s+Nacional\s+de\s+Procedimientos\s+Penales"),
    ("LGSM", r"Ley\s+General\s+de\s+Sociedades\s+Mercantiles"),
    ("LSS", r"Ley\s+del\s+Seguro\s+Social"),
    ("LAmp", r"Ley\s+de\s+Amparo"),
    ("LIC", r"Ley\s+de\s+Instituciones\s+de\s+Cr[ée]dito"),
    ("LGS", r"Ley\s+General\s+de\s+Salud"),
    ("LIEPS", r"Ley\s+del\s+Impuesto\s+Especial\s+sobre\s+Producci[óo]n\s+y\s+Servicios"),
    ("LAdua", r"Ley\s+Aduanera"),
]

def norm_id(s):
    return re.sub(r"\s+", " ", re.sub(r"[oº°]", "", s).strip()).upper()

# Step 1: Parse article maps for all 319 Mexican federal laws
cat = json.load(open(os.path.join(MX_DATA, "catalog.json"), encoding="utf-8"))
law_maps = {}
law_bodies = {}

for it in cat:
    slug = it["slug"]
    p = os.path.join(MX_DATA, "txt", slug + ".txt")
    if not os.path.exists(p): continue
    lines = [ln.strip() for ln in open(p, encoding="utf-8", errors="ignore").read().splitlines() if ln.strip()]
    amap = {}
    bodies = []
    cur = None
    for s in lines:
        if re.match(r"^\s*(?:ART[ÍI]CULOS\s+)?TRANSITORIOS?\b", s, re.I) and len(s) < 40: break
        m = ART_HDR_RE.match(s)
        if m:
            rest = m.group(2).strip()
            if re.match(r"^(?:de\s+la|del|de\s+esta|de\s+este|a\s+que|y\s+el)\b", rest, re.I):
                if cur: cur["lines"].append(s)
                continue
            if cur: bodies.append(cur)
            cur = {"id": norm_id(m.group(1)), "lines": [s], "rep": bool(REPEALED_RE.search(rest))}
        elif cur:
            cur["lines"].append(s)
    if cur: bodies.append(cur)
    for a in bodies:
        body = " ".join(a["lines"])
        if REPEALED_RE.search(body[:220]) and len(body) < 350:
            a["rep"] = True
        st = "repealed" if a["rep"] else "inForce"
        if a["id"] not in amap:
            amap[a["id"]] = st
        a["status"] = st
        a["body"] = body
    law_maps[slug] = amap
    law_bodies[slug] = bodies

# Step 2: Build cross-law citation regexes
compiled_targets = [
    (tslug, re.compile(rf"\bart[ií]culo\s+(\d+[oº°]?(?:-[A-Z])?(?:\s+Bis)?)\s+(?:de\s+la\s+|del\s+){pat}\b", re.I))
    for tslug, pat in TARGET_LAWS
    if tslug in law_maps
]

checked = 0
ok = 0
ref_repealed = []
dangling = []

for src_slug, bodies in law_bodies.items():
    for a in bodies:
        if a["status"] != "inForce": continue
        body = a["body"]
        for tslug, rx in compiled_targets:
            if tslug == src_slug: continue
            for m in rx.finditer(body):
                tid = norm_id(m.group(1))
                checked += 1
                ex = body[max(0, m.start()-35):min(len(body), m.end()+55)].strip()
                tmap = law_maps[tslug]
                if tid not in tmap:
                    dangling.append({"fromLaw": src_slug, "fromArt": a["id"], "toLaw": tslug, "toArt": tid, "excerpt": ex})
                elif tmap[tid] == "repealed":
                    ref_repealed.append({"fromLaw": src_slug, "fromArt": a["id"], "toLaw": tslug, "toArt": tid, "excerpt": ex})
                else:
                    ok += 1

out = {
    "cross_law_refs_checked": checked,
    "cross_law_refs_ok": ok,
    "cross_law_ref_to_repealed": len(ref_repealed),
    "cross_law_dangling": len(dangling),
    "repealed_hits": ref_repealed,
    "dangling_hits": dangling,
}
open(os.path.join(LATAM_RES, "mx_cross_law_audit.json"), "w", encoding="utf-8").write(json.dumps(out, ensure_ascii=False, indent=2))
print(json.dumps({k: v for k, v in out.items() if not isinstance(v, list)}, indent=2))
print("=== TOP CROSS-LAW REFS TO REPEALED ARTICLES ===")
for h in ref_repealed[:12]:
    print(f"  {h['fromLaw']} Art.{h['fromArt']} -> {h['toLaw']} Art.{h['toArt']} (REPEALED) | {h['excerpt'][:110]}")
print("=== TOP CROSS-LAW DANGLING ARTICLES ===")
for h in dangling[:12]:
    print(f"  {h['fromLaw']} Art.{h['fromArt']} -> {h['toLaw']} Art.{h['toArt']} (MISSING) | {h['excerpt'][:110]}")
