"""Draft a MyST page from Phil Spector's LaTeX notes.

    pixi run python tools/tex2myst.py "Page Title" a.tex [b.tex ...] > page.md

Prose goes through pandoc. Each verbatim block becomes R code cells: prompts are
stripped, pasted output is dropped (the build regenerates it), and a new cell
starts wherever the transcript showed output. The result is a draft: check it
against the source, especially blocks without prompts and figures.
"""
import re
import subprocess
import sys

HEADER = """---
title: {}
kernelspec:
  name: ir
  display_name: R
---

"""


def cells(block):
    lines = block.strip("\n").split("\n")
    if not any(re.match(r" ?>( |$)", l) for l in lines):
        return ["\n".join(lines).rstrip()]
    out, cur, after_output = [], [], False
    for l in lines:
        m = re.match(r" ?([>+]) ?(.*)", l)
        if not m or (m[1] == "+" and (after_output or not cur)):
            after_output = True
            continue
        if after_output and cur:
            out.append("\n".join(cur))
            cur = []
        after_output = False
        if m[2].strip():
            cur.append(m[2].rstrip())
    return out + ["\n".join(cur)] if cur else out


def convert(paths):
    tex = "\n\n".join(open(p, encoding="latin-1").read() for p in paths)
    blocks = []

    def stash(m):
        blocks.append(m[1].replace("\r", "").expandtabs(8))
        return f"\n\nVERBATIMBLOCK{len(blocks) - 1}END\n\n"

    tex = re.sub(r"\\begin\{verbatim\}(.*?)\\end\{verbatim\}", stash, tex, flags=re.S)
    # pandoc loses the column break after \verb+...+ in a table
    tex = re.sub(r"\\verb\+(%\w)\+&", lambda m: "\\texttt{\\" + m[1] + "}&", tex)
    tex = re.sub(r"(?<=\d)%", r"\\%", tex)  # unescaped "4.5%" is a TeX comment
    md = subprocess.run(
        ["pandoc", "-f", "latex", "-t", "commonmark_x-attributes-smart", "--wrap=none",
         "--shift-heading-level-by=1"],
        input=tex, text=True, capture_output=True, check=True).stdout

    md = md.replace("`<!-- -->`{=html}", "")

    def restore(m):
        text = "\n\n".join(f"```{{code-cell}} r\n{c}\n```" for c in cells(blocks[int(m[2])]))
        # inside a list item the whole cell has to be indented
        return "\n".join(m[1] + l if l else l for l in text.split("\n"))

    return re.sub(r"^( *)VERBATIMBLOCK(\d+)END", restore, md, flags=re.M)


if __name__ == "__main__":
    print(HEADER.format(sys.argv[1]) + convert(sys.argv[2:]), end="")
