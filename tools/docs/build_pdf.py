"""Build build/documentacion.pdf from docs/documentacion.md (fpdf2 + Pillow).

Setup: python -m pip install fpdf2 pillow
Run:   python tools/docs/build_pdf.py [--input docs/documentacion.md] [--output build/documentacion.pdf]

Supports the Markdown subset used by the documentation: headings, paragraphs,
bullet and numbered lists, pipe tables (with <br> line breaks), images with a
"*Figura N.*" caption, fenced code, **bold**, *italics*, `code` and links.
Everything before "## Índice" becomes the cover page; the "Índice" section is
replaced by a generated table of contents with page numbers and links.
"""
from argparse import ArgumentParser
from io import BytesIO
from pathlib import Path
import logging
import re
import sys

from fpdf import FPDF
from fpdf.enums import TableHeadingsDisplay, XPos, YPos
from fpdf.fonts import FontFace
from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
FONT_DIRS = [Path("C:/Windows/Fonts"), Path("/usr/share/fonts/truetype/dejavu"), Path("/Library/Fonts")]
BODY_FONTS = [  # (regular, bold, italic, bold italic)
    ("segoeui.ttf", "segoeuib.ttf", "segoeuii.ttf", "segoeuiz.ttf"),
    ("arial.ttf", "arialbd.ttf", "ariali.ttf", "arialbi.ttf"),
    ("DejaVuSans.ttf", "DejaVuSans-Bold.ttf", "DejaVuSans-Oblique.ttf", "DejaVuSans-BoldOblique.ttf"),
]
MONO_FONTS = ["consola.ttf", "cour.ttf", "DejaVuSansMono.ttf"]
TITLE_FONT = ROOT / "assets/fonts/bangers_regular.ttf"
INK = (34, 30, 28)
ACCENT = (150, 40, 32)
MUTED = (110, 104, 98)
HEAD_FILL = (240, 226, 196)
ROW_FILL = (250, 246, 238)
IMAGE_WIDTH_MM = 150.0  # About 600 px at 100 dpi.
IMAGE_PIXELS = 1200


def find_font(name: str) -> Path | None:
    for folder in FONT_DIRS:
        if (folder / name).exists():
            return folder / name
    return None


# ------------------------------------------------------------------ parsing
LIST_RE = re.compile(r"^(\s*)([-*]|\d+\.)\s+(.*)$")
IMAGE_RE = re.compile(r"^!\[([^\]]*)\]\(([^)]+)\)\s*$")


def split_row(line: str) -> list[str]:
    cells = line.strip().strip("|").split("|")
    return [cell.strip() for cell in cells]


def parse(text: str) -> list[tuple]:
    lines = text.splitlines()
    blocks: list[tuple] = []
    i = 0
    while i < len(lines):
        line = lines[i]
        stripped = line.strip()
        if not stripped:
            i += 1
            continue
        if stripped.startswith("```"):
            body = []
            i += 1
            while i < len(lines) and not lines[i].strip().startswith("```"):
                body.append(lines[i].strip())
                i += 1
            blocks.append(("code", "\n".join(body)))
            i += 1
            continue
        heading = re.match(r"^(#{1,4})\s+(.*)$", stripped)
        if heading:
            blocks.append(("h", len(heading.group(1)), heading.group(2).strip()))
            i += 1
            continue
        if stripped == "---":
            blocks.append(("hr",))
            i += 1
            continue
        image = IMAGE_RE.match(stripped)
        if image:
            blocks.append(("img", image.group(1), image.group(2)))
            i += 1
            continue
        if stripped.startswith("|"):
            rows = []
            while i < len(lines) and lines[i].strip().startswith("|"):
                rows.append(lines[i].strip())
                i += 1
            header = split_row(rows[0])
            aligns = ["RIGHT" if c.endswith(":") and not c.startswith(":") else "LEFT" for c in split_row(rows[1])]
            body = [split_row(r) for r in rows[2:]]
            blocks.append(("table", header, aligns, body))
            continue
        if LIST_RE.match(line):
            items = []
            while i < len(lines) and (LIST_RE.match(lines[i]) or (lines[i].startswith("  ") and lines[i].strip()
                                                                   and not lines[i].strip().startswith("```"))):
                match = LIST_RE.match(lines[i])
                if match:
                    level = len(match.group(1).replace("\t", "  ")) // 2
                    items.append([level, match.group(2), match.group(3)])
                else:  # Continuation line of the previous item.
                    items[-1][2] += " " + lines[i].strip()
                i += 1
            blocks.append(("list", items))
            continue
        if stripped.startswith(">"):
            body = []
            while i < len(lines) and lines[i].strip().startswith(">"):
                body.append(lines[i].strip().lstrip(">").strip())
                i += 1
            blocks.append(("quote", " ".join(body)))
            continue
        para = [stripped]
        i += 1
        while i < len(lines) and lines[i].strip() and not re.match(r"^(#|\||!\[|```|>)", lines[i].strip()) \
                and not LIST_RE.match(lines[i]):
            para.append(lines[i].strip())
            i += 1
        text_block = " ".join(para)
        indent = line.startswith("   ")
        if re.match(r"^\*Figura \d+", text_block):
            blocks.append(("caption", text_block.strip("*")))
        else:
            blocks.append(("p", text_block, indent))
    return blocks


# ------------------------------------------------------------------ inline Markdown → fpdf2 markdown
MARKERS = ("**", "__", "--", "~~")
INLINE_RE = re.compile(r"(`[^`]+`)|(\*\*.+?\*\*)|(\*[^*\s][^*]*\*)|(\[[^\]]+\]\([^)]+\))")


def escape(text: str) -> str:
    # A single backslash before ordinary text is printed as is (Windows paths stay intact).
    for marker in MARKERS:
        text = text.replace(marker, "\\" + marker)
    return text


def inline(text: str) -> str:
    text = text.replace("<br>", "\n").replace("<br/>", "\n")
    out = []
    pos = 0
    for match in INLINE_RE.finditer(text):
        out.append(escape(text[pos:match.start()]))
        token = match.group(0)
        if match.group(1):
            out.append(escape(token[1:-1]))
        elif match.group(2):
            out.append("**" + inline_plain(token[2:-2]) + "**")
        elif match.group(3):
            out.append("__" + inline_plain(token[1:-1]) + "__")
        else:
            label, url = re.match(r"\[([^\]]+)\]\(([^)]+)\)", token).groups()
            out.append(escape(label) if url.startswith("#") else "[%s](%s)" % (escape(label), url))
        pos = match.end()
    out.append(escape(text[pos:]))
    return "".join(out).strip()


def inline_plain(text: str) -> str:
    return escape(re.sub(r"`([^`]+)`", r"\1", text))


def plain(text: str) -> str:
    text = re.sub(r"\[([^\]]+)\]\([^)]+\)", r"\1", text)
    return re.sub(r"[*`]", "", text).replace("<br>", " ").strip()


# ------------------------------------------------------------------ PDF
class DocPDF(FPDF):
    def __init__(self) -> None:
        super().__init__(orientation="P", unit="mm", format="A4")
        self.set_margins(18, 18, 18)
        self.set_auto_page_break(True, margin=18)
        self.cover = True
        body = next((fonts for fonts in BODY_FONTS if all(find_font(f) for f in fonts)), None)
        if body is None:
            sys.exit("No readable TTF font found (Segoe UI, Arial or DejaVu Sans).")
        for style, name in zip(("", "B", "I", "BI"), body):
            self.add_font("body", style, str(find_font(name)))
        mono = next((find_font(f) for f in MONO_FONTS if find_font(f)), None)
        self.add_font("mono", "", str(mono or find_font(body[0])))
        self.has_title_font = TITLE_FONT.exists()
        if self.has_title_font:
            self.add_font("title", "", str(TITLE_FONT))
        self.set_text_color(*INK)

    def header(self) -> None:
        if self.cover:
            return
        self.set_font("body", "", 8)
        self.set_text_color(*MUTED)
        self.set_y(8)
        self.cell(0, 5, "Brochacho · Documentación técnica del videojuego", align="R")
        self.set_text_color(*INK)
        self.set_y(18)

    def footer(self) -> None:
        if self.cover:
            return
        self.set_y(-12)
        self.set_font("body", "", 8)
        self.set_text_color(*MUTED)
        self.cell(0, 5, "Página %d de {nb}" % self.page_no(), align="C")
        self.set_text_color(*INK)


def image_bytes(path: Path) -> tuple[BytesIO, float]:
    with Image.open(path) as source:
        image = source.convert("RGB")
    if image.width > IMAGE_PIXELS:
        image = image.resize((IMAGE_PIXELS, round(image.height * IMAGE_PIXELS / image.width)), Image.LANCZOS)
    data = BytesIO()
    image.save(data, "JPEG", quality=85, optimize=True)
    data.seek(0)
    return data, image.height / image.width


def render_toc(pdf: DocPDF, outline: list) -> None:
    pdf.set_xy(pdf.l_margin, pdf.t_margin)
    pdf.set_font("body", "B", 20)
    pdf.set_text_color(*ACCENT)
    pdf.cell(0, 12, "Índice", new_x=XPos.LMARGIN, new_y=YPos.NEXT)
    pdf.set_text_color(*INK)
    pdf.ln(2)
    for section in outline:
        level = section.level
        pdf.set_font("body", "B" if level == 0 else "", 10.5 if level == 0 else 9.5)
        indent = 6 * level
        height = 6 if level == 0 else 5.2
        page = str(section.page_number)
        link = pdf.add_link(page=section.page_number)
        width = pdf.epw - indent
        name_w = pdf.get_string_width(section.name) + 2
        page_w = 12
        dots = "." * max(0, int((width - name_w - page_w - 2) / pdf.get_string_width(".")))
        pdf.set_x(pdf.l_margin + indent)
        pdf.cell(name_w, height, section.name, link=link)
        pdf.set_text_color(*MUTED)
        pdf.cell(width - name_w - page_w, height, dots, link=link)
        pdf.set_text_color(*INK)
        pdf.cell(page_w, height, page, align="R", link=link, new_x=XPos.LMARGIN, new_y=YPos.NEXT)


def column_widths(pdf: FPDF, header: list[str], body: list[list[str]], size: float) -> list[float]:
    """Widths in mm: proportional to the text, but never narrower than the longest word."""
    if len(header) == 2 and header[0] == "Campo":
        return [0.27 * pdf.epw, 0.73 * pdf.epw]
    pdf.set_font("body", "B", size)
    weights, minimums = [], []
    for col in range(len(header)):
        cells = [plain(header[col])] + [plain(row[col]) if col < len(row) else "" for row in body]
        longest = max(len(c) for c in cells)
        average = sum(len(c) for c in cells) / len(cells)
        weights.append(max(1.0, min(55.0, 0.4 * longest + 0.6 * average)))
        word = max(pdf.get_string_width(w) for c in cells for w in (c.split() or [""]))
        minimums.append(word + 2 * 1.8 + 1.5)  # Cell padding plus a small margin.
    widths = [0.0] * len(header)
    fixed: set[int] = set()
    while True:
        free = pdf.epw - sum(minimums[i] for i in fixed)
        share = sum(weights[i] for i in range(len(header)) if i not in fixed)
        narrow = set()
        for i in range(len(header)):
            widths[i] = minimums[i] if i in fixed else weights[i] / share * free
            if i not in fixed and widths[i] < minimums[i]:
                narrow.add(i)
        if not narrow or len(fixed | narrow) == len(header):
            return widths
        fixed |= narrow


class Builder:
    def __init__(self, source: Path) -> None:
        self.source = source
        self.pdf = DocPDF()
        self.pdf.alias_nb_pages()
        self.blocks = parse(source.read_text(encoding="utf-8"))

    def build(self, output: Path) -> None:
        index = next((i for i, b in enumerate(self.blocks) if b[0] == "h" and b[2] == "Índice"), 0)
        self.render_cover(self.blocks[:index])
        skip = False
        toc_entries = sum(1 for b in self.blocks[index:] if b[0] == "h" and b[1] in (2, 3))
        for position, block in enumerate(self.blocks):
            if position < index:
                continue
            if block[0] == "h" and block[1] <= 2:
                skip = False
                if block[2] == "Índice":
                    skip = True
                    self.pdf.add_page()
                    self.pdf.insert_toc_placeholder(render_toc, pages=max(1, -(-(toc_entries + 3) // 44)))
                    continue
            if skip:
                continue
            following = self.blocks[position + 1] if position + 1 < len(self.blocks) else None
            card = block[0] == "h" and block[2].startswith("PR-") and following and following[0] == "table"
            if card and self.pdf.get_y() > self.pdf.t_margin + 1 and self.breaks_page([block, following]):
                self.pdf.add_page()  # Keep a test card on one page when it fits on a fresh one.
            self.render(block)
        output.parent.mkdir(parents=True, exist_ok=True)
        self.pdf.output(str(output))

    def breaks_page(self, blocks: list[tuple]) -> bool:
        real = self.pdf
        with real.offset_rendering() as recorder:
            self.pdf = recorder
            try:
                for block in blocks:
                    self.render(block)
            finally:
                self.pdf = real
        return recorder.page_break_triggered

    # -------------------------------------------------------------- cover
    def render_cover(self, blocks: list[tuple]) -> None:
        pdf = self.pdf
        pdf.cover = True
        pdf.add_page()
        pdf.set_y(30)
        for block in blocks:
            kind = block[0]
            if kind == "h" and block[1] == 1:
                if pdf.has_title_font:
                    pdf.set_font("title", "", 54)
                else:
                    pdf.set_font("body", "B", 44)
                pdf.set_text_color(*ACCENT)
                pdf.cell(0, 22, block[2].upper(), align="C", new_x=XPos.LMARGIN, new_y=YPos.NEXT)
                pdf.set_text_color(*INK)
            elif kind == "img":
                data, ratio = image_bytes(self.resolve(block[2]))
                width = 165.0
                pdf.ln(4)
                pdf.image(data, x=(pdf.w - width) / 2, w=width, h=width * ratio)
                pdf.ln(8)
            elif kind == "p":
                bold_only = block[1].startswith("**") and block[1].endswith("**") and block[1].count("**") == 2
                pdf.set_font("body", "B" if bold_only else "", 15 if bold_only else 11.5)
                pdf.multi_cell(0, 8 if bold_only else 6.5, inline(block[1]), markdown=True, align="C",
                               new_x=XPos.LMARGIN, new_y=YPos.NEXT)
                pdf.ln(1.5)
        pdf.cover = False

    # -------------------------------------------------------------- blocks
    def resolve(self, ref: str) -> Path:
        path = (self.source.parent / ref).resolve()
        if not path.exists():
            sys.exit(f"Missing image: {ref} ({path})")
        return path

    def space_left(self) -> float:
        return self.pdf.h - self.pdf.b_margin - self.pdf.get_y()

    def render(self, block: tuple) -> None:
        pdf = self.pdf
        kind = block[0]
        if kind == "h":
            level, text = block[1], plain(block[2])
            if level <= 2:
                # Start main sections on a new page unless most of the page is still free.
                if pdf.page_no() > 1 and pdf.get_y() > pdf.t_margin + 1 and self.space_left() < 0.55 * pdf.eph:
                    pdf.add_page()
                elif pdf.get_y() > pdf.t_margin + 1:
                    pdf.ln(4)
                pdf.start_section(text, level=0)
                pdf.set_font("body", "B", 19)
                pdf.set_text_color(*ACCENT)
                pdf.multi_cell(0, 10, text, new_x=XPos.LMARGIN, new_y=YPos.NEXT)
                pdf.set_draw_color(*ACCENT)
                pdf.set_line_width(0.5)
                pdf.line(pdf.l_margin, pdf.get_y() + 1, pdf.w - pdf.r_margin, pdf.get_y() + 1)
                pdf.set_text_color(*INK)
                pdf.ln(5)
            else:
                # Keep a heading with the start of its content.
                if self.space_left() < 30:
                    pdf.add_page()
                pdf.ln(3)
                pdf.start_section(text, level=1)
                pdf.set_font("body", "B", 13 if level == 3 else 11.5)
                pdf.set_text_color(*ACCENT)
                pdf.multi_cell(0, 7, text, new_x=XPos.LMARGIN, new_y=YPos.NEXT)
                pdf.set_text_color(*INK)
                pdf.ln(1.5)
        elif kind == "p":
            pdf.set_font("body", "", 10.5)
            if block[2]:
                pdf.set_x(pdf.l_margin + 8)
            pdf.multi_cell(0, 5.6, inline(block[1]), markdown=True, new_x=XPos.LMARGIN, new_y=YPos.NEXT)
            pdf.ln(2.2)
        elif kind == "list":
            pdf.set_font("body", "", 10.5)
            counters: dict[int, int] = {}
            for level, marker, text in block[1]:
                indent = 4 + 6 * level
                bullet = marker if marker[0].isdigit() else ("•" if level == 0 else "–")
                checkbox = re.match(r"^\[( |x)\]\s+(.*)$", text)
                if checkbox:
                    bullet = "[x]" if checkbox.group(1) == "x" else "[  ]"
                    text = checkbox.group(2)
                counters[level] = counters.get(level, 0) + 1
                pdf.set_x(pdf.l_margin + indent)
                bullet_w = 8 if len(bullet) > 1 else 5
                pdf.cell(bullet_w, 5.6, bullet)
                pdf.multi_cell(pdf.epw - indent - bullet_w, 5.6, inline(text), markdown=True,
                               new_x=XPos.LMARGIN, new_y=YPos.NEXT)
                pdf.ln(0.8)
            pdf.ln(1.8)
        elif kind == "table":
            self.render_table(block[1], block[2], block[3])
        elif kind == "img":
            data, ratio = image_bytes(self.resolve(block[2]))
            width = min(IMAGE_WIDTH_MM, pdf.epw)
            height = width * ratio
            if self.space_left() < height + 14:
                pdf.add_page()
            pdf.ln(1)
            pdf.image(data, x=(pdf.w - width) / 2, w=width, h=height)
            pdf.ln(1.5)
        elif kind == "caption":
            pdf.set_font("body", "I", 9)
            pdf.set_text_color(*MUTED)
            pdf.multi_cell(0, 4.6, inline_plain(block[1]), markdown=True, align="C",
                           new_x=XPos.LMARGIN, new_y=YPos.NEXT)
            pdf.set_text_color(*INK)
            pdf.ln(4)
        elif kind == "code":
            pdf.set_font("mono", "", 9.5)
            pdf.set_fill_color(238, 234, 226)
            pdf.set_x(pdf.l_margin + 8)
            pdf.multi_cell(pdf.epw - 8, 5.2, block[1], fill=True, border=0, padding=2,
                           new_x=XPos.LMARGIN, new_y=YPos.NEXT)
            pdf.ln(2.5)
        elif kind == "quote":
            pdf.set_font("body", "I", 10)
            pdf.set_x(pdf.l_margin + 6)
            pdf.multi_cell(pdf.epw - 6, 5.4, inline(block[1]), markdown=True, new_x=XPos.LMARGIN, new_y=YPos.NEXT)
            pdf.ln(2)
        elif kind == "hr":
            pdf.ln(2)

    def render_table(self, header: list[str], aligns: list[str], body: list[list[str]]) -> None:
        pdf = self.pdf
        card = len(header) == 2 and header[0] == "Campo"
        size = 9 if card or len(header) < 5 else 8.2
        pdf.set_font("body", "", size)
        pdf.set_draw_color(190, 176, 150)
        pdf.set_line_width(0.2)
        widths = column_widths(pdf, header, body, size)
        pdf.set_font("body", "", size)
        if self.space_left() < 25:
            pdf.add_page()
        with pdf.table(
            col_widths=widths,
            width=pdf.epw,
            text_align=tuple(aligns),
            markdown=True,
            line_height=size * 0.5 + 0.6,
            padding=(1.4, 1.8),
            headings_style=FontFace(emphasis="BOLD", fill_color=HEAD_FILL, color=INK),
            cell_fill_color=ROW_FILL,
            cell_fill_mode="ROWS",
            repeat_headings=TableHeadingsDisplay.ON_TOP_OF_EVERY_PAGE,
        ) as table:
            heading = table.row()
            for text in header:
                heading.cell(inline(text))
            for row in body:
                cells = table.row()
                for col in range(len(header)):
                    cells.cell(inline(row[col]) if col < len(row) else "")
        pdf.ln(3)


def main() -> None:
    parser = ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--input", default=str(ROOT / "docs/documentacion.md"))
    parser.add_argument("--output", default=str(ROOT / "build/documentacion.pdf"))
    args = parser.parse_args()
    logging.getLogger("fontTools").setLevel(logging.ERROR)  # Silence font-subsetting notices.
    output = Path(args.output)
    Builder(Path(args.input).resolve()).build(output)
    print(f"PDF: {output} ({output.stat().st_size / 1024:.0f} KiB)")


if __name__ == "__main__":
    main()
