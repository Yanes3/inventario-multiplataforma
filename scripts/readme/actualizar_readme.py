#!/usr/bin/env python3
"""Regenera las secciones automáticas del README.md.

Cada sección automática está delimitada por marcadores:
    <!-- AUTO:<nombre>:inicio --> ... <!-- AUTO:<nombre>:fin -->
Lo que está fuera de los marcadores es manual y no se toca.

Fuentes:
- GitHub (milestones, issues de decisión pendientes, contribuidores) vía API REST.
  Token: variable GITHUB_TOKEN / GH_TOKEN, o `gh auth token` en local.
- docs/STACK-TECNOLOGICO.md (stack y estructura de carpetas)
- docs/adr/*.md (decisiones)
- docs/*.md (índice de documentación)

Solo usa la librería estándar de Python. Uso: python3 scripts/readme/actualizar_readme.py
"""
from __future__ import annotations

import json
import os
import re
import subprocess
import sys
import urllib.request
from pathlib import Path

RAIZ = Path(__file__).resolve().parents[2]
README = RAIZ / "README.md"
DOCS = RAIZ / "docs"
REPO = os.environ.get("GITHUB_REPOSITORY", "stockia-co/inventario-multiplataforma")
API = "https://api.github.com"


# ---------------------------------------------------------------- GitHub API
def _token() -> str | None:
    tok = os.environ.get("GITHUB_TOKEN") or os.environ.get("GH_TOKEN")
    if tok:
        return tok
    try:
        return subprocess.run(["gh", "auth", "token"], capture_output=True, text=True, check=True).stdout.strip()
    except Exception:
        return None


TOKEN = _token()


def gh(ruta: str) -> list | dict:
    """GET paginado a la API de GitHub."""
    resultados: list = []
    url = f"{API}{ruta}{'&' if '?' in ruta else '?'}per_page=100"
    while url:
        req = urllib.request.Request(url, headers={"Accept": "application/vnd.github+json", "User-Agent": "actualizar-readme"})
        if TOKEN:
            req.add_header("Authorization", f"Bearer {TOKEN}")
        with urllib.request.urlopen(req, timeout=30) as resp:
            datos = json.load(resp)
            enlace = resp.headers.get("Link", "")
        if isinstance(datos, dict):
            return datos
        resultados.extend(datos)
        sig = re.search(r'<([^>]+)>;\s*rel="next"', enlace)
        url = sig.group(1) if sig else None
    return resultados


# ---------------------------------------------------------------- utilidades
def barra(pct: int, ancho: int = 10) -> str:
    llenos = round(pct * ancho / 100)
    return "█" * llenos + "░" * (ancho - llenos) + f" {pct}%"


def seccion_de(md: str, encabezado: str) -> str:
    """Devuelve el contenido bajo un encabezado ## hasta el siguiente ##."""
    m = re.search(rf"^##\s+{re.escape(encabezado)}\s*$(.*?)(?=^##\s|\Z)", md, flags=re.M | re.S)
    return m.group(1).strip() if m else ""


def links_desde_docs(texto: str) -> str:
    """Ajusta links relativos de docs/ para que funcionen desde la raíz."""
    return re.sub(r"\]\((?!https?://|#|docs/)([^)]+)\)", r"](docs/\1)", texto)


# ---------------------------------------------------------------- secciones
def sec_estado() -> str:
    hitos = sorted(gh(f"/repos/{REPO}/milestones?state=all"), key=lambda m: m["title"])
    filas = ["| Fase | Avance | Abiertas | Cerradas |", "|---|---|---|---|"]
    for m in hitos:
        total = m["open_issues"] + m["closed_issues"]
        pct = round(m["closed_issues"] * 100 / total) if total else 0
        avance = barra(pct) if total else "sin tareas aún"
        filas.append(f"| [{m['title']}]({m['html_url']}) | {avance} | {m['open_issues']} | {m['closed_issues']} |")
    return "\n".join(filas) + f"\n\nTablero completo: [issues](https://github.com/{REPO}/issues) · [milestones](https://github.com/{REPO}/milestones)"


def sec_decisiones() -> str:
    filas = ["| ADR | Decisión | Estado |", "|---|---|---|"]
    for f in sorted((DOCS / "adr").glob("[0-9]*.md")):
        txt = f.read_text(encoding="utf-8")
        titulo = re.search(r"^#\s+(.+)$", txt, re.M)
        titulo = titulo.group(1) if titulo else f.stem
        num, _, nombre = titulo.partition(":")
        estado = re.search(r"\*\*Estado:\*\*\s*([^\n(]+)", txt)
        filas.append(f"| [{num.replace('ADR-', '').strip()}](docs/adr/{f.name}) | {nombre.strip() or titulo} | {estado.group(1).strip() if estado else '—'} |")
    pendientes = [i for i in gh(f"/repos/{REPO}/issues?state=open&labels=tipo:decision") if "pull_request" not in i]
    pendientes = [i for i in pendientes if i["title"].lower().startswith("decidir")]
    salida = "\n".join(filas)
    if pendientes:
        salida += f"\n\n**Pendientes ({len(pendientes)}):**\n\n"
        salida += "\n".join(f"- [#{i['number']}]({i['html_url']}) {i['title'].removeprefix('Decidir: ')}" for i in sorted(pendientes, key=lambda i: i["number"]))
    return salida


def sec_stack() -> str:
    md = (DOCS / "STACK-TECNOLOGICO.md").read_text(encoding="utf-8")
    tabla = re.search(r"^\|.*?(?=\n\s*\n|\n##|\Z)", md, flags=re.M | re.S)
    return links_desde_docs(tabla.group(0).strip()) if tabla else "_Ver `docs/STACK-TECNOLOGICO.md`._"


def sec_estructura() -> str:
    md = (DOCS / "STACK-TECNOLOGICO.md").read_text(encoding="utf-8")
    bloque = seccion_de(md, "Estructura de carpetas prevista")
    return bloque or "_Ver `docs/STACK-TECNOLOGICO.md`._"


def sec_docs() -> str:
    lineas = []
    for f in sorted(DOCS.glob("*.md")):
        primera = re.search(r"^#\s+(.+)$", f.read_text(encoding="utf-8"), re.M)
        lineas.append(f"- [`docs/{f.name}`](docs/{f.name}): {primera.group(1) if primera else f.stem}")
    lineas.append("- [`docs/adr/`](docs/adr/): registros de decisiones de arquitectura (ADR)")
    lineas.append("- [`CLAUDE.md`](CLAUDE.md): índice para agentes de IA")
    return "\n".join(lineas)


def sec_equipo() -> str:
    contrib = [c for c in gh(f"/repos/{REPO}/contributors") if c.get("type") != "Bot" and not c["login"].endswith("[bot]")]
    if not contrib:
        return "_Aún no hay aportes registrados._"
    total = sum(c["contributions"] for c in contrib)
    filas = ["| Integrante | Commits | Participación |", "|---|---|---|"]
    for c in contrib:
        pct = round(c["contributions"] * 100 / total)
        filas.append(f"| [@{c['login']}]({c['html_url']}) | {c['contributions']} | {barra(pct)} |")
    return "\n".join(filas) + "\n\n> El trabajo colaborativo vale el 40% de la nota: los aportes deben estar repartidos entre todos los integrantes."


SECCIONES = {
    "estado": sec_estado,
    "decisiones": sec_decisiones,
    "stack": sec_stack,
    "estructura": sec_estructura,
    "docs": sec_docs,
    "equipo": sec_equipo,
}


def main() -> int:
    texto = README.read_text(encoding="utf-8")
    original = texto
    for nombre, fn in SECCIONES.items():
        patron = re.compile(rf"(<!-- AUTO:{nombre}:inicio -->)(.*?)(<!-- AUTO:{nombre}:fin -->)", re.S)
        if not patron.search(texto):
            print(f"aviso: no hay marcadores para '{nombre}'", file=sys.stderr)
            continue
        try:
            contenido = fn()
        except Exception as e:  # una fuente caída no debe romper el resto
            print(f"aviso: sección '{nombre}' sin actualizar: {e}", file=sys.stderr)
            continue
        texto = patron.sub(lambda m: f"{m.group(1)}\n{contenido}\n{m.group(3)}", texto)
    if texto != original:
        README.write_text(texto, encoding="utf-8")
        print("README.md actualizado")
    else:
        print("README.md sin cambios")
    return 0


if __name__ == "__main__":
    sys.exit(main())
