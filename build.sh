#!/bin/bash
# Builds the deployable site into docs/ (served by GitHub Pages).
# index.html is kept as a fragment (for the Claude artifact preview); this wraps it in a full HTML document.
set -euo pipefail
cd "$(dirname "$0")"

mkdir -p docs
cp favicon.svg logo-mark.svg logo-lockup.svg docs/
echo "www.warnie-kathy.com" > docs/CNAME
touch docs/.nojekyll

python3 -I - index.html docs/index.html <<'PY'
import sys
src, out = sys.argv[1], sys.argv[2]
html = open(src, encoding="utf-8").read()
cut = html.index("</style>") + len("</style>")
head, body = html[:cut], html[cut:]
head = "\n".join(l for l in head.splitlines() if 'name="claude:' not in l)
doc = f"""<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1, viewport-fit=cover">
<meta property="og:title" content="Warnie Kathy Studio">
<meta property="og:description" content="We design, build and run web apps, mobile apps and SaaS products. Singapore.">
<meta property="og:url" content="https://www.warnie-kathy.com/">
<style>html{{-webkit-text-size-adjust:100%}}body{{margin:0}}img{{max-width:100%}}[hidden]{{display:none!important}}</style>
{head}
</head>
<body>
{body.strip()}
</body>
</html>
"""
open(out, "w", encoding="utf-8").write(doc)
PY
echo "Built docs/"
