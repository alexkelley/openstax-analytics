#!/usr/bin/env python3
"""
Extract raw tables from OpenStax CNXML book sources.

Reads seeds/book_registry.csv, finds (or sparse-clones) each book's source repo at the
commit pinned there (pinned_commit), parses the
collection file and every module it lists, and writes one newline-delimited JSON file
per raw table into data/raw/. No transformation beyond parsing: ordering, numbering
and metrics happen in dbt.

    python loader/extract.py                     # clone sources into data/src/
    python loader/extract.py --src path/to/osbooks-clone   # reuse an existing clone
    python loader/extract.py --books university-physics-volume-1

Raw tables (one row per ...):
    books           book
    chapters        chapter (with its unit, if the book has units)
    modules         module (preface, chapter introduction, section, appendix)
    glossary_terms  glossary definition in a module's end-of-module glossary
    term_mentions   <term> element in module body text
    exercises       exercise, with the review section or note it sits in and the problem's
                    text (used to match questions to topics; never committed or published)
    figures         figure
    links           cross-reference or external link
    module_text     module body text, without end-of-chapter review and summary blocks
                    (used to find where glossary terms are used; never committed)

Element ids are unique only within a module, so every child row is keyed by
(book_slug, module_id, element_id).
"""
import argparse
import copy
import csv
import json
import re
import subprocess
from pathlib import Path

from lxml import etree

CNX = "http://cnx.rice.edu/cnxml"
COL = "http://cnx.rice.edu/collxml"
MDML = "http://cnx.rice.edu/mdml"
NS = {"c": COL, "md": MDML, "x": CNX}

ROOT = Path(__file__).resolve().parent.parent
WORD = re.compile(r"\w+")
# Section classes that are end-of-chapter material rather than teaching text.
NON_BODY = ("review-",)
NON_BODY_EXACT = {"key-concepts", "key-equations", "summary"}


def ln(el):
    """Local name of an element, or None for comments / processing instructions."""
    return etree.QName(el).localname if isinstance(el.tag, str) else None


def text_of(el):
    return " ".join("".join(el.itertext()).split()) if el is not None else None


def words(el):
    return len(WORD.findall("".join(el.itertext()))) if el is not None else 0


def ensure_source(repo, src_override, commit):
    """Return a local path to the repo at the pinned commit, sparse-cloning only
    collections + module CNXML. A clone given with --src is used as it is; the dbt test
    assert_source_matches_pinned_commit fails if it is at another commit."""
    if src_override:
        return Path(src_override).expanduser()
    dest = ROOT / "data" / "src" / repo.split("/")[-1]
    if not dest.exists():
        dest.parent.mkdir(parents=True, exist_ok=True)
        subprocess.run(["git", "clone", "--depth", "1", "--filter=blob:none", "--no-checkout",
                        f"https://github.com/{repo}", str(dest)], check=True)
        subprocess.run(["git", "-C", str(dest), "sparse-checkout", "set", "--no-cone",
                        "/collections/", "/modules/*/index.cnxml", "/LICENSE"], check=True)
    if commit_of(dest) != commit or not (dest / "modules").exists():
        subprocess.run(["git", "-C", str(dest), "fetch", "--depth", "1", "--filter=blob:none",
                        "origin", commit], check=True)
        subprocess.run(["git", "-C", str(dest), "checkout", "--detach", commit], check=True)
    return dest


def commit_of(path):
    r = subprocess.run(["git", "-C", str(path), "rev-parse", "HEAD"], capture_output=True, text=True)
    return r.stdout.strip() or None


def commit_date_of(path):
    r = subprocess.run(["git", "-C", str(path), "log", "-1", "--format=%cs"], capture_output=True, text=True)
    return r.stdout.strip() or None


class Extractor:
    def __init__(self):
        self.rows = {t: [] for t in ["books", "chapters", "modules", "glossary_terms",
                                     "term_mentions", "exercises", "figures", "links", "module_text"]}

    def book(self, spec, src):
        slug = spec["book_slug"]
        col = etree.parse(str(src / spec["collection_file"])).getroot()
        meta = col.find("c:metadata", NS)
        lic = meta.find("md:license", NS)
        self.rows["books"].append(dict(
            book_slug=slug,
            book_title=meta.findtext("md:title", namespaces=NS),
            book_uuid=meta.findtext("md:uuid", namespaces=NS),
            language=meta.findtext("md:language", namespaces=NS),
            license_name=lic.text if lic is not None else None,
            license_url=lic.get("url") if lic is not None else None,
            source_repo=spec["source_repo"],
            source_commit=commit_of(src),
            source_commit_date=commit_date_of(src),
        ))
        chapter_no = 0
        seen_chapter = False
        appendix_no = 0
        for el in col.find("c:content", NS):
            name = ln(el)
            if name == "module":
                if seen_chapter:
                    appendix_no += 1
                    self.module(slug, src, el.get("document"), "appendix", None, appendix_no, el, 0)
                else:
                    self.module(slug, src, el.get("document"), "preface", None, None, el, 0)
            elif name == "subcollection":
                seen_chapter = True
                kids = [k for k in el.find("c:content", NS) if ln(k)]
                if any(ln(k) == "subcollection" for k in kids):  # a unit containing chapters
                    unit = el.findtext("md:title", namespaces=NS)
                    for k in kids:
                        if ln(k) == "subcollection":
                            chapter_no += 1
                            self.chapter(slug, src, k, chapter_no, unit)
                else:
                    chapter_no += 1
                    self.chapter(slug, src, el, chapter_no, None)

    def chapter(self, slug, src, sub, n, unit):
        self.rows["chapters"].append(dict(
            book_slug=slug, chapter_number=n,
            chapter_title=sub.findtext("md:title", namespaces=NS), unit_title=unit))
        section_no = 0
        for pos, m in enumerate(k for k in sub.find("c:content", NS) if ln(k) == "module"):
            mid = m.get("document")
            root = etree.parse(str(src / "modules" / mid / "index.cnxml")).getroot()
            if root.get("class") == "introduction" and pos == 0:
                self.module(slug, src, mid, "introduction", n, 0, m, pos, root)
            else:
                section_no += 1
                self.module(slug, src, mid, "section", n, section_no, m, pos, root)

    def module(self, slug, src, mid, role, chapter, number, colel, pos, root=None):
        if root is None:
            root = etree.parse(str(src / "modules" / mid / "index.cnxml")).getroot()
        content = root.find("x:content", NS)
        glossary = root.find("x:glossary", NS)
        self.rows["modules"].append(dict(
            book_slug=slug, module_id=mid, module_role=role, chapter_number=chapter,
            section_number=number, position_in_chapter=pos,
            module_title=root.findtext("x:title", namespaces=NS),
            module_uuid=root.findtext("x:metadata/md:uuid", namespaces=NS),
            word_count=words(content),
        ))
        body = copy.deepcopy(content)
        for sec in list(body.iter(f"{{{CNX}}}section")):
            cls = sec.get("class") or ""
            if cls.startswith(NON_BODY) or cls in NON_BODY_EXACT:
                sec.getparent().remove(sec)
        self.rows["module_text"].append(dict(
            book_slug=slug, module_id=mid, body_word_count=words(body), body_text=text_of(body)))
        order = 0
        for el in content.iter():
            name = ln(el)
            if name is None:
                continue
            order += 1
            ancestors = [a for a in el.iterancestors() if ln(a)]
            review_section = next((a.get("class") for a in ancestors
                                   if ln(a) == "section" and a.get("class")), None)
            note = next((a for a in ancestors if ln(a) == "note"), None)
            if name == "term":
                self.rows["term_mentions"].append(dict(
                    book_slug=slug, module_id=mid, element_id=el.get("id"), document_order=order,
                    term_text=text_of(el), section_class=review_section))
            elif name == "exercise":
                self.rows["exercises"].append(dict(
                    book_slug=slug, module_id=mid, exercise_id=el.get("id"), document_order=order,
                    section_class=review_section,
                    note_class=note.get("class") if note is not None else None,
                    note_id=note.get("id") if note is not None else None,
                    has_solution=el.find("x:solution", NS) is not None,
                    problem_word_count=words(el.find("x:problem", NS)),
                    problem_text=text_of(el.find("x:problem", NS))))
            elif name == "figure":
                self.rows["figures"].append(dict(
                    book_slug=slug, module_id=mid, figure_id=el.get("id"), document_order=order,
                    section_class=review_section,
                    has_caption=el.find("x:caption", NS) is not None,
                    has_title=el.find("x:title", NS) is not None))
            elif name == "link":
                self.rows["links"].append(dict(
                    book_slug=slug, module_id=mid, element_id=el.get("id"), document_order=order,
                    target_document=el.get("document"), target_id=el.get("target-id"),
                    url=el.get("url"), link_text=text_of(el)))
        if glossary is not None:
            for d in glossary.findall("x:definition", NS):
                self.rows["glossary_terms"].append(dict(
                    book_slug=slug, module_id=mid, definition_id=d.get("id"),
                    term_text=text_of(d.find("x:term", NS)),
                    meaning_text=text_of(d.find("x:meaning", NS))))

    def write(self, out):
        out.mkdir(parents=True, exist_ok=True)
        for table, rows in self.rows.items():
            with open(out / f"{table}.jsonl", "w") as f:
                for r in rows:
                    f.write(json.dumps(r, ensure_ascii=False) + "\n")
            print(f"{table:15} {len(rows):7,} rows")


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--src", help="existing local clone of the source repo (skips cloning)")
    ap.add_argument("--books", nargs="*", help="book slugs to extract (default: all in seeds/book_registry.csv)")
    ap.add_argument("--out", default=str(ROOT / "data" / "raw"))
    args = ap.parse_args()

    with open(ROOT / "seeds" / "book_registry.csv") as f:
        specs = [r for r in csv.DictReader(f) if not args.books or r["book_slug"] in args.books]
    ex = Extractor()
    for spec in specs:
        src = ensure_source(spec["source_repo"], args.src, spec["pinned_commit"])
        print(f"extracting {spec['book_slug']} from {src}")
        ex.book(spec, src)
    ex.write(Path(args.out))


if __name__ == "__main__":
    main()
