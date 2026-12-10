#!/usr/bin/env python3
"""
Daily Mexican Federal Statute (DOF) Reform Linter — lean-latam-law v2.0

Pure Python stdlib + `pdftotext` (poppler-utils).

Workflow:
  1. Fetches https://www.diputados.gob.mx/LeyesBiblio/index.htm (latin-1).
  2. Compares each federal statute's `last_reform` date against
     `data/mx_reform_snapshot.json` (or lints `--test-slug <SLUG>` in dry-run mode).
  3. For every newly reformed (or explicitly requested) statute:
     - Downloads the official PDF from diputados.gob.mx
     - Extracts plain text via `pdftotext`
     - Parses active vs. repealed articles (excluding Transitorios)
     - Runs 3 static/formal lint checks:
         (a) Intra-law broken references (`danglingArticle` & `refToRepealed`)
         (b) Outdated statutory entities & currency (`Distrito Federal`, PGR, SECOFI, SMG)
         (c) Strict-inequality boundary-math holes (`< X` vs `> X`, skipping `== X`)
  4. Writes a clean Markdown audit report to `results/dof_lint_report.md`
     and exports GitHub Actions outputs when `GITHUB_OUTPUT` is set.
"""

from __future__ import annotations

import argparse
import datetime as dt
import html as html_mod
import json
import os
import re
import ssl
import subprocess
import sys
import tempfile
import urllib.request
from pathlib import Path

BASE_URL = "https://www.diputados.gob.mx/LeyesBiblio/"
INDEX_URL = BASE_URL + "index.htm"
USER_AGENT = "Mozilla/5.0 (compatible; LeanLatamLaw-DOFLinter/2.0)"

REPO_ROOT = Path(__file__).resolve().parent.parent
DEFAULT_SNAPSHOT = REPO_ROOT / "data" / "mx_reform_snapshot.json"
DEFAULT_REPORT = REPO_ROOT / "results" / "dof_lint_report.md"

# ---------------------------------------------------------------------------
# Statutory parsing & lint regexes (aligned with build_latam.py & hunt_boundary_v2.py)
# ---------------------------------------------------------------------------

ART_HDR_RE = re.compile(
    r"^\s*Art(?:[ií]culo|\.)\s+"
    r"(\d+[oº°]?(?:\s*(?:Bis|Ter|Qu[aá]ter|Quinquies|Sexies|Septies|Octies)(?:\s*\d+)?)?"
    r"(?:-[A-Z](?:\s*Bis)?)?)\s*[\.\-–:°º]?\s*(.*)$",
    re.I,
)
TRANS_RE = re.compile(r"^\s*(?:ART[ÍI]CULOS\s+)?TRANSITORIOS?\b", re.I)
REPEALED_RE = re.compile(
    r"(?:\bSe\s+deroga\b|\bArt[ií]culo\s+derogado\b|\bDerogado\b|\bSuprimido\b|\(Derogado\))",
    re.I,
)
INTRA_REF_RE = re.compile(
    r"\bart[ií]culo\s+(\d+(?:-[A-Z])?(?:\s+Bis)?)\s+"
    r"(?:de\s+esta\s+Ley|de\s+este\s+C[óo]digo|de\s+este\s+ordenamiento|de\s+la\s+presente\s+Ley|de\s+esta\s+Constituci[óo]n)\b",
    re.I,
)

OUTDATED_PATTERNS = [
    ("outdatedEntity", "Distrito Federal", re.compile(r"\bDistrito\s+Federal\b")),
    (
        "outdatedCurrency",
        "salario mínimo general vigente",
        re.compile(r"\b(?:veces\s+el\s+)?salario\s+m[ií]nimo\s+general\s+vigente\b", re.I),
    ),
    (
        "outdatedEntity",
        "Procuraduría General de la República",
        re.compile(r"\bProcuradur[ií]a\s+General\s+de\s+la\s+Rep[úu]blica\b"),
    ),
    (
        "outdatedEntity",
        "Secretaría de Comercio y Fomento Industrial",
        re.compile(r"\bSecretar[ií]a\s+de\s+Comercio\s+y\s+Fomento\s+Industrial\b"),
    ),
]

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
NUM_RE = rf"(\d{{1,3}}(?:[,\.]\d{{3}})+|\d+|(?:{WORD_NUM_ALT}))"
UNITS_RE = (
    r"(a[ñn]os?|mes(?:es)?|d[ií]as?|horas?|minutos?|"
    r"pesos?|salarios?(?:\s+m[ií]nimos?)?|umas?|udis?|"
    r"habitantes?|personas?|trabajadores?|empleados?|"
    r"metros?|kil[oó]metros?|toneladas?|hect[aá]reas?|"
    r"por\s+ciento|%|millones(?:\s+de\s+(?:pesos|udis))?)"
)

LT_RE = re.compile(
    rf"\b(?:menores?\s+de|menos\s+de|inferior(?:es)?\s+a)\s+\$?\s*{NUM_RE}\s+{UNITS_RE}\b",
    re.I,
)
GT_RE = re.compile(
    rf"\b(?:mayores?\s+de|m[aá]s\s+de|superior(?:es)?\s+a|exceda(?:n)?\s+de|supere(?:n)?(?:\s+de)?|rebase(?:n)?)\s+\$?\s*{NUM_RE}\s+{UNITS_RE}\b",
    re.I,
)


def make_ssl_context() -> ssl.SSLContext:
    ctx = ssl.create_default_context()
    ctx.check_hostname = False
    ctx.verify_mode = ssl.CERT_NONE
    return ctx


def fetch_bytes(url: str, timeout: int = 30) -> bytes:
    req = urllib.request.Request(url, headers={"User-Agent": USER_AGENT})
    with urllib.request.urlopen(req, context=make_ssl_context(), timeout=timeout) as resp:
        return resp.read()


def clean_html_text(snippet: str) -> str:
    txt = re.sub(r"<[^>]+>", " ", snippet)
    txt = html_mod.unescape(txt)
    txt = txt.replace("\xa0", " ")
    return re.sub(r"\s+", " ", txt).strip()


def fetch_diputados_index() -> dict[str, dict[str, str]]:
    """Fetch and parse https://www.diputados.gob.mx/LeyesBiblio/index.htm (latin-1)."""
    raw = fetch_bytes(INDEX_URL, timeout=30)
    page = raw.decode("latin-1", "ignore")

    statutes: dict[str, dict[str, str]] = {}
    for row in re.findall(r"<tr[^>]*>.*?</tr>", page, re.S | re.I):
        m_pdf = re.search(r'href\s*=\s*["\'](pdf/([^"\']+?)\.pdf)["\']', row, re.I)
        if not m_pdf:
            continue
        pdf_rel = m_pdf.group(1)
        slug = m_pdf.group(2).strip()
        tds = re.findall(r"<td[^>]*>(.*?)</td>", row, re.S | re.I)
        if len(tds) < 3:
            continue

        col_title = tds[1]
        col_reform = clean_html_text(tds[2])

        # Extract title (inside <a> if present, else full cell minus DOF metadata)
        m_link = re.search(r"<a[^>]*>(.*?)</a>", col_title, re.S | re.I)
        title = clean_html_text(m_link.group(1)) if m_link else clean_html_text(col_title)

        col_title_txt = clean_html_text(col_title)
        m_pub = re.search(r"DOF\s+\d{2}/\d{2}/\d{4}", col_title_txt)
        published_dof = m_pub.group(0) if m_pub else ""

        last_reform = col_reform if col_reform else (published_dof or "Sin reformas")
        statutes[slug] = {
            "slug": slug,
            "title": title,
            "published_dof": published_dof,
            "last_reform": last_reform,
            "pdf_url": BASE_URL + pdf_rel,
        }
    return statutes


def norm_art_id(raw_id: str) -> str:
    s = re.sub(r"[oº°]", "", raw_id).strip()
    s = re.sub(r"\s+", " ", s)
    return s.upper()


def parse_num(s: str) -> int | None:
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
    if u.startswith("uma"): return "uma"
    if u.startswith("udi"): return "udis"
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


def pdf_url_to_text(pdf_url: str) -> str:
    pdf_bytes = fetch_bytes(pdf_url, timeout=45)
    with tempfile.TemporaryDirectory() as tmpdir:
        pdf_path = Path(tmpdir) / "statute.pdf"
        txt_path = Path(tmpdir) / "statute.txt"
        pdf_path.write_bytes(pdf_bytes)
        res = subprocess.run(
            ["pdftotext", str(pdf_path), str(txt_path)],
            capture_output=True,
            text=True,
            check=False,
        )
        if res.returncode != 0:
            raise RuntimeError(f"pdftotext failed ({res.returncode}): {res.stderr.strip()}")
        return txt_path.read_text(encoding="utf-8", errors="ignore")


def parse_articles(plain_text: str) -> list[dict]:
    lines = [ln.strip() for ln in plain_text.splitlines() if ln.strip()]
    articles: list[dict] = []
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
            if re.match(
                r"^(?:de\s+la|del|de\s+esta|de\s+este|a\s+que|y\s+el|precedente|anterior)\b",
                rest,
                re.I,
            ):
                if cur:
                    cur["lines"].append(s)
                continue
            cur = {"id": aid, "lines": [s], "repealed": bool(REPEALED_RE.search(rest))}
            articles.append(cur)
        elif cur is not None:
            cur["lines"].append(s)

    out: list[dict] = []
    seen: set[str] = set()
    for a in articles:
        if a["id"] in seen:
            continue
        seen.add(a["id"])
        body = " ".join(a["lines"])
        if REPEALED_RE.search(body[:240]) and len(body) < 380:
            a["repealed"] = True
        out.append(
            {
                "id": a["id"],
                "status": "repealed" if a["repealed"] else "inForce",
                "body": body,
            }
        )
    return out


def lint_statute(meta: dict[str, str], prev_reform: str | None) -> dict:
    plain_text = pdf_url_to_text(meta["pdf_url"])
    articles = parse_articles(plain_text)
    art_map = {a["id"]: a for a in articles}

    in_force = [a for a in articles if a["status"] == "inForce"]
    repealed = [a for a in articles if a["status"] == "repealed"]

    dangling: list[dict] = []
    ref_to_repealed: list[dict] = []
    outdated: list[dict] = []
    boundary_holes: list[dict] = []
    refs_checked = 0

    for a in in_force:
        aid = a["id"]
        body = a["body"]

        # 1. Intra-law reference checks
        seen_targets: set[str] = set()
        for m in INTRA_REF_RE.finditer(body):
            target = norm_art_id(m.group(1))
            if target == aid or target in seen_targets:
                continue
            seen_targets.add(target)
            refs_checked += 1
            if target not in art_map:
                dangling.append(
                    {
                        "kind": "danglingArticle",
                        "source": aid,
                        "target": target,
                        "snippet": body[max(0, m.start() - 60):min(len(body), m.end() + 80)],
                    }
                )
            elif art_map[target]["status"] == "repealed":
                ref_to_repealed.append(
                    {
                        "kind": "refToRepealed",
                        "source": aid,
                        "target": target,
                        "snippet": body[max(0, m.start() - 60):min(len(body), m.end() + 80)],
                    }
                )

        # 2. Outdated entities & currency
        for kind, label, pat in OUTDATED_PATTERNS:
            m = pat.search(body)
            if m:
                outdated.append(
                    {
                        "kind": kind,
                        "article": aid,
                        "term": label,
                        "snippet": body[max(0, m.start() - 50):min(len(body), m.end() + 70)],
                    }
                )

        # 3. Strict-inequality boundary-math holes (< X vs > X, missing == X)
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

        seen_strict: set[tuple[int, str]] = set()
        for v1, u1, m1 in lts:
            for v2, u2, m2 in gts:
                if v1 == v2 and u1 == u2 and (v1, u1) not in seen_strict:
                    lo, hi = min(m1.start(), m2.start()), max(m1.end(), m2.end())
                    if hi - lo > 1600:
                        continue
                    window = body[max(0, lo - 100):min(len(body), hi + 120)]
                    if re.search(
                        rf"\b(?:igual(?:es)?\s+a\s+{v1}|de\s+{v1}\s+{u1}|con\s+{v1}\s+{u1}|"
                        rf"{v1}\s+o\s+m[aá]s|{v1}\s+o\s+menos|igual(?:es)?\s+o\s+(?:mayor|menor|superior|inferior))\b",
                        window,
                        re.I,
                    ):
                        continue
                    seen_strict.add((v1, u1))
                    boundary_holes.append(
                        {
                            "article": aid,
                            "missing_value": v1,
                            "unit": u1,
                            "low_phrase": m1.group(0),
                            "high_phrase": m2.group(0),
                            "snippet": window[:340],
                        }
                    )

    return {
        "slug": meta["slug"],
        "title": meta["title"],
        "prev_reform": prev_reform,
        "last_reform": meta["last_reform"],
        "pdf_url": meta["pdf_url"],
        "articles_total": len(articles),
        "articles_in_force": len(in_force),
        "articles_repealed": len(repealed),
        "refs_checked": refs_checked,
        "dangling": dangling,
        "ref_to_repealed": ref_to_repealed,
        "outdated": outdated,
        "boundary_holes": boundary_holes,
    }


def render_markdown(
    run_utc: str,
    mode: str,
    total_index_statutes: int,
    results: list[dict],
) -> str:
    lines: list[str] = []
    lines.append("# DOF Daily Reform Linter Report (`lean-latam-law v2.0`)")
    lines.append("")
    lines.append(f"- **Run (UTC):** `{run_utc}`")
    lines.append(f"- **Mode:** `{mode}`")
    lines.append(f"- **Official Index:** [{INDEX_URL}]({INDEX_URL}) (`{total_index_statutes}` federal statutes indexed)")
    lines.append(f"- **Statutes Linted:** `{len(results)}`")
    lines.append("")

    if not results:
        lines.append("No federal statute reform dates changed since the saved snapshot (`data/mx_reform_snapshot.json`).")
        lines.append("")
        return "\n".join(lines)

    lines.append("## Summary")
    lines.append("")
    lines.append("| Slug | Statute | Last Reform | Articles (Live/Rep) | Refs Checked | `danglingArticle` | `refToRepealed` | Outdated Entities | Boundary Holes (`< X` vs `> X`) |")
    lines.append("|---|---|---|---:|---:|---:|---:|---:|---:|")
    for r in results:
        lines.append(
            f"| `{r['slug']}` | {r['title']} | {r['last_reform']} | "
            f"{r['articles_in_force']}/{r['articles_repealed']} | {r['refs_checked']} | "
            f"{len(r['dangling'])} | {len(r['ref_to_repealed'])} | "
            f"{len(r['outdated'])} | {len(r['boundary_holes'])} |"
        )
    lines.append("")

    for r in results:
        lines.append(f"---")
        lines.append(f"## `{r['slug']}` — {r['title']}")
        lines.append("")
        prev = r["prev_reform"] or "N/A (dry-run / new)"
        lines.append(f"- **Previous snapshot reform:** `{prev}`")
        lines.append(f"- **Current DOF reform:** `{r['last_reform']}`")
        lines.append(f"- **Official PDF:** [{r['pdf_url']}]({r['pdf_url']})")
        lines.append(
            f"- **Parsed:** `{r['articles_total']}` articles "
            f"(`{r['articles_in_force']}` in force, `{r['articles_repealed']}` repealed), "
            f"`{r['refs_checked']}` intra-law references checked."
        )
        lines.append("")

        if r["ref_to_repealed"]:
            lines.append(f"### Broken References to Repealed Articles (`refToRepealed`: {len(r['ref_to_repealed'])})")
            for item in r["ref_to_repealed"][:25]:
                snip = item["snippet"].replace("\n", " ").strip()
                lines.append(f"- **Art. {item['source']} -> Art. {item['target']} (REPEALED):** `...{snip}...`")
            lines.append("")

        if r["dangling"]:
            lines.append(f"### Dangling Article References (`danglingArticle`: {len(r['dangling'])})")
            for item in r["dangling"][:25]:
                snip = item["snippet"].replace("\n", " ").strip()
                lines.append(f"- **Art. {item['source']} -> Art. {item['target']} (MISSING):** `...{snip}...`")
            lines.append("")

        if r["boundary_holes"]:
            lines.append(f"### Strict-Inequality Boundary-Hole Candidates (`< X` vs `> X`: {len(r['boundary_holes'])})")
            for item in r["boundary_holes"][:20]:
                snip = item["snippet"].replace("\n", " ").strip()
                lines.append(
                    f"- **Art. {item['article']} — missing `== {item['missing_value']} {item['unit']}`** "
                    f"(`{item['low_phrase']}` vs `{item['high_phrase']}`): `...{snip}...`"
                )
            lines.append("")

        if r["outdated"]:
            lines.append(f"### Outdated Statutory Entities / Currency ({len(r['outdated'])})")
            for item in r["outdated"][:20]:
                snip = item["snippet"].replace("\n", " ").strip()
                lines.append(f"- **Art. {item['article']} (`{item['kind']}` — {item['term']}):** `...{snip}...`")
            if len(r["outdated"]) > 20:
                lines.append(f"- *...and {len(r['outdated']) - 20} more outdated-entity occurrences.*")
            lines.append("")

        if not (r["ref_to_repealed"] or r["dangling"] or r["boundary_holes"] or r["outdated"]):
            lines.append("No intra-law broken references, boundary-hole candidates, or outdated entities detected.")
            lines.append("")

    return "\n".join(lines)


def write_github_outputs(results: list[dict]) -> None:
    gh_out = os.environ.get("GITHUB_OUTPUT")
    if not gh_out:
        return
    critical_defects = sum(
        len(r["dangling"]) + len(r["ref_to_repealed"]) + len(r["boundary_holes"])
        for r in results
    )
    reformed_slugs = ",".join(r["slug"] for r in results)
    with open(gh_out, "a", encoding="utf-8") as f:
        f.write(f"reformed_count={len(results)}\n")
        f.write(f"critical_defect_count={critical_defects}\n")
        f.write(f"has_defects={'true' if critical_defects > 0 else 'false'}\n")
        f.write(f"reformed_slugs={reformed_slugs}\n")


def save_snapshot(path: Path, run_utc: str, statutes: dict[str, dict[str, str]]) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    payload = {
        "fetched_at_utc": run_utc,
        "source_url": INDEX_URL,
        "statute_count": len(statutes),
        "statutes": statutes,
    }
    path.write_text(json.dumps(payload, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")


def main() -> int:
    parser = argparse.ArgumentParser(description="Daily Mexican DOF Reform Linter (lean-latam-law v2.0)")
    parser.add_argument(
        "--snapshot",
        type=Path,
        default=DEFAULT_SNAPSHOT,
        help="Path to reform-date snapshot JSON (default: data/mx_reform_snapshot.json)",
    )
    parser.add_argument(
        "--report",
        type=Path,
        default=DEFAULT_REPORT,
        help="Path to output Markdown report (default: results/dof_lint_report.md)",
    )
    parser.add_argument(
        "--init-snapshot",
        action="store_true",
        help="Fetch live diputados.gob.mx index and write baseline snapshot JSON, then exit.",
    )
    parser.add_argument(
        "--update-snapshot",
        action="store_true",
        help="Update snapshot JSON with live reform dates after linting changed statutes.",
    )
    parser.add_argument(
        "--test-slug",
        type=str,
        default="",
        help="Dry-run mode: lint specific comma-separated statute slug(s), e.g. LISR or LISR,CFF.",
    )
    args = parser.parse_args()

    run_utc = dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")
    print(f"[dof-linter] Fetching live index from {INDEX_URL} ...")
    live_statutes = fetch_diputados_index()
    print(f"[dof-linter] Indexed {len(live_statutes)} Mexican federal statutes.")

    if args.init_snapshot:
        save_snapshot(args.snapshot, run_utc, live_statutes)
        print(f"[dof-linter] Baseline snapshot saved to {args.snapshot} ({len(live_statutes)} statutes).")
        return 0

    prev_statutes: dict[str, dict[str, str]] = {}
    if args.snapshot.exists():
        snap = json.loads(args.snapshot.read_text(encoding="utf-8"))
        prev_statutes = snap.get("statutes", {})
    elif not args.test_slug:
        save_snapshot(args.snapshot, run_utc, live_statutes)
        print(f"[dof-linter] No prior snapshot found; initialized {args.snapshot}.")
        args.report.parent.mkdir(parents=True, exist_ok=True)
        args.report.write_text(
            render_markdown(run_utc, "init-snapshot", len(live_statutes), []),
            encoding="utf-8",
        )
        write_github_outputs([])
        return 0

    targets: list[tuple[dict[str, str], str | None]] = []
    if args.test_slug:
        mode = f"dry-run (--test-slug {args.test_slug})"
        for raw_slug in args.test_slug.split(","):
            slug = raw_slug.strip()
            if not slug:
                continue
            meta = live_statutes.get(slug)
            if not meta:
                # Case-insensitive fallback
                for k, v in live_statutes.items():
                    if k.lower() == slug.lower():
                        meta = v
                        break
            if not meta:
                print(f"[dof-linter] ERROR: slug '{slug}' not found on diputados.gob.mx", file=sys.stderr)
                return 2
            prev_ref = prev_statutes.get(meta["slug"], {}).get("last_reform")
            targets.append((meta, prev_ref))
    else:
        mode = "daily-diff"
        for slug, meta in sorted(live_statutes.items()):
            prev_ref = prev_statutes.get(slug, {}).get("last_reform")
            if prev_ref != meta["last_reform"]:
                targets.append((meta, prev_ref))

    print(f"[dof-linter] Mode={mode} | Statutes to lint: {len(targets)}")
    results: list[dict] = []
    for meta, prev_ref in targets:
        print(f"[dof-linter] Linting {meta['slug']} ({meta['last_reform']}) -> {meta['pdf_url']}")
        res = lint_statute(meta, prev_ref)
        results.append(res)
        print(
            f"  -> articles={res['articles_total']} (live={res['articles_in_force']}, rep={res['articles_repealed']}) "
            f"refs={res['refs_checked']} dangling={len(res['dangling'])} "
            f"refToRepealed={len(res['ref_to_repealed'])} outdated={len(res['outdated'])} "
            f"boundary_holes={len(res['boundary_holes'])}"
        )

    args.report.parent.mkdir(parents=True, exist_ok=True)
    md = render_markdown(run_utc, mode, len(live_statutes), results)
    args.report.write_text(md, encoding="utf-8")
    print(f"[dof-linter] Report written to {args.report}")

    if args.update_snapshot and not args.test_slug:
        save_snapshot(args.snapshot, run_utc, live_statutes)
        print(f"[dof-linter] Snapshot updated at {args.snapshot}")

    write_github_outputs(results)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
