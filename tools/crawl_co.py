#!/usr/bin/env python3
"""Crawl all paginated pages (_pr001.._pr095) of Colombia's 6 core codes from secretariasenado.gov.co."""
import os, urllib.request, ssl
from concurrent.futures import ThreadPoolExecutor

ctx = ssl.create_default_context()
ctx.check_hostname = False
ctx.verify_mode = ssl.CERT_NONE
HDR = {"User-Agent": "Mozilla/5.0 (compatible; LeanLatamLaw/0.1)"}
RAW = os.path.expanduser("~/lean-latam-law/data/raw")

CO_CODES = [
    ("CP91", "constitucion_politica_1991"),
    ("ET", "estatuto_tributario"),
    ("CC", "codigo_civil"),
    ("CCom", "codigo_comercio"),
    ("CST", "codigo_sustantivo_trabajo"),
    ("CP", "ley_0599_2000"),
]

def crawl_one(pair):
    slug, base = pair
    chunks = []
    urls = [f"http://www.secretariasenado.gov.co/senado/basedoc/{base}.html"]
    for i in range(1, 95):
        urls.append(f"http://www.secretariasenado.gov.co/senado/basedoc/{base}_pr{i:03d}.html")
    pages = 0
    for idx, u in enumerate(urls):
        try:
            req = urllib.request.Request(u, headers=HDR)
            with urllib.request.urlopen(req, context=ctx, timeout=10) as r:
                b = r.read()
                if len(b) < 2000 and idx > 0:
                    break
                chunks.append(b)
                pages += 1
        except Exception:
            if idx > 0:
                break
    out = os.path.join(RAW, f"CO_{slug}.html")
    with open(out, "wb") as f:
        f.write(b"\n".join(chunks))
    return (slug, pages, sum(len(c) for c in chunks))

with ThreadPoolExecutor(max_workers=6) as ex:
    for r in ex.map(crawl_one, CO_CODES):
        print("CO_CRAWL:", r)
