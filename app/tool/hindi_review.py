# /// script
# requires-python = ">=3.11"
# dependencies = ["openpyxl>=3.1"]
# ///
"""Gives every Hindi text of an app to a native reader as a spreadsheet and takes the corrections back.

    uv run tool/hindi_review.py out patient hindi.xlsx
    uv run tool/hindi_review.py back patient hindi.xlsx

A text that says different things (one tablet, two tablets) becomes one row for each, so the reader never sees code. On the way back a
correction that lost a word in { } is refused, and so is one for a text that has changed since.
"""

import json
import logging
import re
import sys
from collections import Counter
from dataclasses import dataclass
from pathlib import Path

from openpyxl import Workbook, load_workbook
from openpyxl.formatting.rule import FormulaRule
from openpyxl.styles import Alignment, Border, Font, PatternFill, Side
from openpyxl.worksheet.datavalidation import DataValidation
from openpyxl.worksheet.worksheet import Worksheet

log = logging.getLogger("hindi")
ROOT = Path(__file__).resolve().parent.parent
CATALOGUE = ROOT / "packages/emd_core/lib/src/measures/catalogue.dart"
TERMS = ROOT / "HINDI.md"
PIECES = [ROOT / f"packages/emd_body3d/lib/src/{name}_hi.dart" for name in ("names", "details")]

FIRST, NEXT, LAST = "1 First", "2 Next", "3 Last"
COLUMNS = [
    ("No", 6),
    ("Where", 26),
    ("English", 48),
    ("Hindi now", 48),
    ("OK or Change", 14),
    ("Better Hindi", 48),
    ("Note", 30),
    ("Key", 34),
]
VERDICT, BETTER, NOTE, KEY = 5, 6, 7, 8
TERM_COLUMNS = [
    ("English", 24),
    ("Hindi now", 26),
    ("We do not use", 26),
    ("Where it matters", 44),
    ("OK or Change", 14),
    ("Better Hindi", 26),
    ("Note", 34),
]

# What can harm somebody when it is misunderstood comes first: help, consent, medicines, readings, money.
MUST = re.compile(
    r"^(emergency|medicalId|call112|abhaConsent|abhaEmergency|consent|privacy(Notice|Stop|Switch|Sign)|startCollect"
    r"|family(Consent|Covers|Ask|Say|Stop|Shared)|medicine|dose|homeDose|log|measure|pay|recordsShare|deleteMeans|worksOffline|offline)"
)
SOONEST = ("emergency", "medicalId", "call112", "dose", "medicine", "homeDose")
LATER = re.compile(r"^(research|insurance|help|privacy(Ai|Rule|Artefact|Terms|Officer)|reminders|brief|profile|speciality|country|abha|piece:)")
# The same for staff: what a patient reads or signs, medicines, results and the ward first, offices last.
STAFF_MUST = re.compile(r"^(linkPages|consult|day|nurse|lab|pharmacy|patients|allergy)")
STAFF_LATER = re.compile(r"^(owner|setup|store|chain|console|hospital|billing|tab|role)")

Way = tuple[tuple[str, str, str], ...]


@dataclass(frozen=True)
class Text:
    key: str
    where: str
    english: str
    hindi: str


# ---- texts with choices: {n, plural, =1{…} other{…}} ----


def _closing(text: str, start: int) -> int:
    depth = 0
    for i in range(start, len(text)):
        depth += {"{": 1, "}": -1}.get(text[i], 0)
        if depth == 0:
            return i
    raise ValueError(f"a bracket is open in: {text}")


def _choice(text: str) -> tuple[int, int, str, str, dict[str, str]] | None:
    """The first choice in a text: where it starts and ends, its name, its kind and what it says in each case."""
    at = re.search(r"\{(\w+),\s*(plural|select),\s*", text)
    if not at:
        return None
    end, cases, i = _closing(text, at.start()), {}, at.end()
    while i < end:
        case = re.compile(r"\s*([=\w]+)\s*\{").match(text, i)
        if not case:
            break
        close = _closing(text, case.end() - 1)
        cases[case[1]] = text[case.end() : close]
        i = close + 1
    return at.start(), end + 1, at[1], at[2], cases


def flatten(text: str) -> dict[Way, str]:
    """Every sentence that a text can be, by the choices that lead to it."""
    found = _choice(text)
    if not found:
        return {(): text}
    start, end, name, kind, cases = found
    return {
        ((name, kind, case), *rest): sentence
        for case, words in cases.items()
        for rest, sentence in flatten(text[:start] + words + text[end:]).items()
    }


def build(sentences: dict[Way, str]) -> str:
    """The text with its choices again."""
    if () in sentences:
        return sentences[()]
    name, kind, _ = next(iter(sentences))[0]
    cases: dict[str, dict[Way, str]] = {}
    for path, sentence in sentences.items():
        cases.setdefault(path[0][2], {})[path[1:]] = sentence
    return "{" + f"{name}, {kind}, " + " ".join(f"{case}{{{build(rest)}}}" for case, rest in cases.items()) + "}"


def _english_for(path: Way, english: dict[Way, str]) -> str:
    """What the English text says in the same case. A case that English does not know is its "other"."""
    want = {name: case for name, _, case in path}

    def fits(there: Way) -> int:
        score = 0
        for name, _, case in there:
            if case == want.get(name):
                score += 2
            elif case != "other":
                return -1
        return score

    return english[max(english, key=fits)]


# ---- the words files ----


def _words(app: str, language: str) -> dict[Path, dict[str, object]]:
    files = sorted((ROOT / "apps" / app / "lib").rglob(f"words_{language}.arb"))
    return {f: json.loads(f.read_text(encoding="utf-8")) for f in files}


def _screens(app: str) -> dict[str, str]:
    """The screen or part that uses a key, in plain words."""
    found: dict[str, str] = {}
    for file in sorted((ROOT / "apps" / app / "lib").rglob("*.dart"), key=lambda f: (not f.stem.endswith("_screen"), f)):
        if "l10n" in file.parts:
            continue
        name = file.stem.removesuffix("_screen").replace("_", " ")
        for key in set(re.findall(r"\.(\w+)", file.read_text(encoding="utf-8"))):
            found.setdefault(key, name)
    return found


def _way_name(way: Way) -> str:
    return "".join(f"#{name}={case.removeprefix('=')}" for name, _, case in way)


def app_texts(app: str) -> list[Text]:
    screens, texts = _screens(app), []
    for (file, hindi), english in zip(_words(app, "hi").items(), _words(app, "en").values(), strict=True):
        feature = file.parent.name
        for key, text in hindi.items():
            if key.startswith("@"):
                continue
            same, screen = flatten(str(english[key])), screens.get(key, "")
            where = feature if screen in ("", feature) else f"{feature}: {screen}"
            for way, sentence in flatten(str(text)).items():
                if re.search("[ऀ-ॿ]", sentence):
                    texts.append(Text(key + _way_name(way), where.capitalize(), _english_for(way, same), sentence))
    return texts


def measure_texts() -> list[Text]:
    pairs = dict.fromkeys(re.findall(r"Named\('([^']+)', '([^']+)'\)", CATALOGUE.read_text(encoding="utf-8")))
    return [Text(f"measure:{en.replace(' ', '_')}", "Track: names of readings", en, hi) for en, hi in pairs if re.search("[ऀ-ॿ]", hi)]


def piece_texts() -> list[Text]:
    """What one can touch in the 3D body map, down to a single rib."""
    names = re.findall(r"""^  (?:'([^']+)'|"([^"]+)"): '([^']+)',$""", "\n".join(p.read_text(encoding="utf-8") for p in PIECES), re.MULTILINE)
    return [Text(f"piece:{(a or b).replace(' ', '_')}", "Body map: names of parts", a or b, hi) for a, b, hi in names]


def terms() -> list[list[str]]:
    rows = [
        [c.strip() for c in line.strip().strip("|").split("|")]
        for line in TERMS.read_text(encoding="utf-8").splitlines()
        if line.startswith("|")
    ]
    return rows[2:]


def part_of(text: Text, app: str) -> str:
    must, later = (STAFF_MUST, STAFF_LATER) if app == "provider" else (MUST, LATER)
    if must.match(text.key):
        return FIRST
    return LAST if later.match(text.key) else NEXT


def _once(texts: list[Text], app: str) -> list[Text]:
    """The same words in several places are one row, where they matter most, with all their keys."""
    rows: dict[tuple[str, str], Text] = {}
    for t in sorted(texts, key=lambda t: (part_of(t, app), not t.key.startswith(SOONEST[:3]), not t.key.startswith(SOONEST))):
        first = rows.get((t.english, t.hindi))
        rows[t.english, t.hindi] = Text(f"{first.key} {t.key}", first.where, t.english, t.hindi) if first else t
    return list(rows.values())


# ---- the sheet ----

FONT, THIN = "Arial", Side(style="thin", color="D9D9DE")
HEAD, FILL = PatternFill("solid", fgColor="E9E9EE"), PatternFill("solid", fgColor="FFF9DB")


def _fit_width(sheet: Worksheet) -> None:
    sheet.page_setup.orientation, sheet.page_setup.fitToHeight = "landscape", 0
    sheet.sheet_properties.pageSetUpPr.fitToPage = True


def _table(sheet: Worksheet, columns: list[tuple[str, int]], rows: list[list[object]], fill_in: set[int], verdict: int) -> None:
    sheet.append([name for name, _ in columns])
    for row in rows:
        sheet.append(row)
    for i, (_, width) in enumerate(columns, 1):
        letter = sheet.cell(1, i).column_letter
        sheet.column_dimensions[letter].width = width
        for cell in sheet[letter]:
            cell.font = Font(name=FONT, size=11, bold=cell.row == 1)
            cell.alignment = Alignment(wrap_text=True, vertical="top")
            cell.border = Border(bottom=THIN)
            if cell.row == 1:
                cell.fill = HEAD
            elif i in fill_in:
                cell.fill = FILL
    last, letter = max(len(rows) + 1, 2), sheet.cell(1, verdict).column_letter
    choice = DataValidation(type="list", formula1='"OK,Change"', allow_blank=True)
    choice.add(f"{letter}2:{letter}{last}")
    sheet.add_data_validation(choice)
    for word, colour in (("OK", "DDF3E4"), ("Change", "FCE4D6")):
        rule = FormulaRule(formula=[f'${letter}2="{word}"'], fill=PatternFill("solid", bgColor=colour))
        sheet.conditional_formatting.add(f"{letter}2:{letter}{last}", rule)
    sheet.freeze_panes, sheet.auto_filter.ref = "A2", f"A1:{sheet.cell(1, len(columns)).column_letter}{last}"
    sheet.print_title_rows = "1:1"
    _fit_width(sheet)


def _read_me(sheet: Worksheet, app: str, counts: dict[str, int]) -> None:
    staff = app == "provider"
    first = "visit, prescription, ward, lab, pharmacy, the pages for patients" if staff else "SOS, consent, medicines, readings, payments"
    reader = "a nurse or a helper at the front desk" if staff else "your parents"
    lines = [
        (f"Hindi texts of the {'staff apps' if staff else f'{app} app'}", 16),
        ("This is a draft made with a computer. Nobody who speaks Hindi as a first language has checked it.", 11),
        ("", 11),
        ("What to do", 13),
        (
            "1. Start with the sheet Terms: one Hindi word for each thing. If you change a word there, we change it in every text. You need not correct it in each row.",
            11,
        ),
        (
            f"2. Then 1 First ({first}), 2 Next, 3 Last. Every sheet you finish helps, also if you stop after the first.",
            11,
        ),
        (
            "3. Write only in the yellow columns. OK when the text is right. Change when it is wrong, with your text in Better Hindi. A reason in Note helps but is not needed.",
            11,
        ),
        (
            "4. Words in { } such as {name} or {n} are filled in by the app: a name, a number, a time. Leave them as they are. You may move them inside the sentence.",
            11,
        ),
        ("5. Keep it short, polite (आप) and as people speak. Common English words such as रिपोर्ट may stay.", 11),
        (f"6. Most important question: would {reader} understand it at once, and understand it correctly?", 11),
        ("", 11),
        ("An example", 13),
    ]
    for words, size in lines:
        sheet.append([words])
        sheet.cell(sheet.max_row, 1).font = Font(name=FONT, size=size, bold=size > 11)
    example = [
        ["English", "Hindi now", "OK or Change", "Better Hindi", "Note"],
        ["{n} doses left", "{n} खुराक शेष", "Change", "{n} खुराक बची", "शेष is too formal"],
    ]
    for row in example:
        sheet.append(row)
    top = sheet.max_row - 1
    sheet.append([])
    sheet.append(["How far you are"])
    sheet.cell(sheet.max_row, 1).font = Font(name=FONT, size=13, bold=True)
    sheet.append(["Sheet", "Rows", "Done", "To change", "Part done"])
    progress = sheet.max_row
    for name, count in counts.items():
        r, column = sheet.max_row + 1, "E"
        cells = f"'{name}'!${column}$2:${column}${count + 1}"
        sheet.append([name, f"=ROWS({cells})", f"=COUNTA({cells})", f'=COUNTIF({cells},"Change")', f"=C{r}/B{r}"])
        sheet.cell(r, 5).number_format = "0%"
    for row in (top, top + 1, *range(progress, sheet.max_row + 1)):
        for cell in sheet[row][:5]:
            cell.font = Font(name=FONT, size=11, bold=row in (top, progress))
            cell.border = Border(bottom=THIN)
            cell.alignment = Alignment(wrap_text=True, vertical="top", horizontal="left")
            if row in (top, progress):
                cell.fill = HEAD
    for letter, width in zip("ABCDE", (34, 34, 16, 34, 30), strict=True):
        sheet.column_dimensions[letter].width = width
    for row in range(1, top - 1):
        sheet.merge_cells(start_row=row, end_row=row, start_column=1, end_column=5)
        sheet.cell(row, 1).alignment = Alignment(wrap_text=True, vertical="top")
        if len(str(sheet.cell(row, 1).value or "")) > 125:
            sheet.row_dimensions[row].height = 30
    sheet.sheet_view.showGridLines = False
    _fit_width(sheet)


def write(app: str, out: Path) -> None:
    texts = _once(app_texts(app) + (measure_texts() + piece_texts() if app == "patient" else []), app)
    parts = {name: [t for t in texts if part_of(t, app) == name] for name in (FIRST, NEXT, LAST)}
    book, words = Workbook(), terms()
    _read_me(book.active, app, {"Terms": len(words)} | {name: len(rows) for name, rows in parts.items()})
    book.active.title = "Read me"
    _table(book.create_sheet("Terms"), TERM_COLUMNS, [[*row, None, None, None] for row in words], {5, 6, 7}, 5)
    for name, rows in parts.items():
        table = [[i, t.where, t.english, t.hindi, None, None, None, t.key] for i, t in enumerate(rows, 1)]
        _table(book.create_sheet(name), COLUMNS, table, {VERDICT, BETTER, NOTE}, VERDICT)
        book[name].print_area = f"A1:G{len(rows) + 1}"
        for cell in book[name]["H"][1:]:
            cell.font, cell.alignment = Font(name=FONT, size=8, color="8A8A92"), Alignment(vertical="top")
    book.save(out)
    log.info("%s: %s texts, %s", out, len(texts), ", ".join(f"{len(r)} in {n}" for n, r in parts.items()))


# ---- the way back ----


def _placeholders(text: str) -> Counter[str]:
    return Counter(re.findall(r"\{\w+\}", text))


def _corrections(book: Path) -> tuple[dict[str, tuple[str, str]], int]:
    """What the reader wrote, by key: the Hindi they saw and the better one. And how many rows they looked at."""
    changes, seen = {}, 0
    sheets = load_workbook(book, data_only=True)
    for row in sheets["Terms"].iter_rows(min_row=2, values_only=True):
        if row[5] or row[6]:
            log.info("Term, by hand in HINDI.md and every text: %s | %s -> %s | %s", row[0], row[1], row[5] or "", row[6] or "")
    for name in (FIRST, NEXT, LAST):
        for row in sheets[name].iter_rows(min_row=2, values_only=True):
            verdict, better, note, keys = row[VERDICT - 1], row[BETTER - 1], row[NOTE - 1], row[KEY - 1]
            seen += bool(verdict)
            if better and str(better).strip() != row[3]:
                changes |= {key: (row[3], str(better).strip()) for key in keys.split()}
            elif verdict == "Change" or note:
                log.info("No new text, only a note: %s | %s | %s", keys, row[3], note or "")
    return changes, seen


def _refused(key: str, now: str | None, seen: str, better: str) -> bool:
    if now is None:
        log.warning("Refused, the text is gone: %s", key)
    elif now != seen:
        log.warning("Refused, changed since the sheet was made: %s | %s", key, now)
    elif _placeholders(now) != _placeholders(better) or better.count("{") != better.count("}"):
        log.warning("Refused, the words in { } are not the same: %s | %s -> %s", key, now, better)
    else:
        return False
    return True


def back(app: str, book: Path) -> bool:
    changes, seen = _corrections(book)
    done = 0
    for file, words in _words(app, "hi").items():
        before = done
        for key, text in words.items():
            if key.startswith("@"):
                continue
            sentences = flatten(str(text))
            for path in sentences:
                full = key + _way_name(path)
                if full in changes and not _refused(full, sentences[path], *changes[full]):
                    sentences[path] = changes[full][1]
                    done += 1
                if full in changes:
                    del changes[full]
            if sentences != flatten(str(text)):
                words[key] = build(sentences)
        if done > before:
            file.write_text(json.dumps(words, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    catalogue = CATALOGUE.read_text(encoding="utf-8")
    for key in [k for k in changes if k.startswith("measure:")]:
        seen_words, better = changes[key]
        old = f"Named('{key.removeprefix('measure:').replace('_', ' ')}', '{seen_words}')"
        if old in catalogue and "'" not in better:
            catalogue = catalogue.replace(old, old.replace(f"'{seen_words}'", f"'{better}'"))
            del changes[key]
            done += 1
    CATALOGUE.write_text(catalogue, encoding="utf-8")
    for file in PIECES:
        pieces = file.read_text(encoding="utf-8")
        for key in [k for k in changes if k.startswith("piece:")]:
            seen_words, better = changes[key]
            old = re.search(rf"""^  (['"]){re.escape(key.removeprefix("piece:").replace("_", " "))}\1: '{re.escape(seen_words)}',$""", pieces, re.MULTILINE)
            if old and "'" not in better:
                pieces = pieces.replace(old[0], old[0].replace(f"'{seen_words}'", f"'{better}'"))
                del changes[key]
                done += 1
        file.write_text(pieces, encoding="utf-8")
    for key in changes:
        log.warning("Refused, not found: %s", key)
    log.info("%s rows looked at, %s texts corrected. Now: dart run tool/words.dart %s", seen, done, app)
    return not changes


def main(args: list[str]) -> int:
    logging.basicConfig(level=logging.INFO, format="%(message)s")
    if len(args) != 3 or args[0] not in ("out", "back"):
        log.error(__doc__)
        return 2
    what, app, book = args[0], args[1], Path(args[2])
    if not (ROOT / "apps" / app).is_dir():
        log.error("There is no app %s", app)
        return 2
    try:
        if what == "out":
            write(app, book)
            return 0
        return 0 if back(app, book) else 1
    except (OSError, ValueError, KeyError) as e:
        log.error("Could not finish: %s", e)
        return 1


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
