#!/usr/bin/env python3
"""Check real outlines, portable shaping and licenses in both distribution formats."""
from __future__ import annotations

import argparse
import hashlib
import io
import json
from pathlib import Path
import unicodedata

from fontTools.ttLib import TTFont
from PIL import ImageFont
import uharfbuzz as hb

from build_serif_family import STYLES as SERIF
from build_sans_family import STYLES as SANS
from font_metrics_audit import load_charset
from versioning import version_tag

REQUIRED = (
    "".join(chr(i) for i in range(32, 127))
    + "ΑΒΓΔΕΖΗΘΙΚΛΜΝΞΟΠΡΣΤΥΦΧΨΩαβγδεζηθικλμνξοπρςστυφχψω"
    + "ΆΈΉΊΌΎΏΪΫάέήίόύώϊϋΐΰӒӓӦӧӰӱӸӹҤҥ₽№§±≤≥∫≡℃℉"
)
TEST = "#~`^αΩβ"
SPACING = {0x20, 0xA0, 0x2002, 0x2003, 0x2007, 0x2009, 0x200A, 0x200B, 0x202F, 0x2060}


def shape(font: hb.Font, string: str) -> list[tuple[int, int, int, int]]:
    buf = hb.Buffer()
    buf.add_str(string)
    buf.guess_segment_properties()
    hb.shape(font, buf)
    return [(g.codepoint, p.x_advance, p.x_offset, p.y_offset)
            for g, p in zip(buf.glyph_infos, buf.glyph_positions)]


def check(path: Path, charset: set[int], version: str, family: str) -> dict:
    with TTFont(path, recalcTimestamp=False) as f:
        cmap = f.getBestCmap()
        assert set(cmap) == charset and set(map(ord, REQUIRED)) <= charset, path.name
        assert f["OS/2"].fsType == 0 and f["name"].getDebugName(5) == "Version " + version
        assert f["name"].getDebugName(16) == "Tishte " + family
        assert "Open Font License, Version 1.1" in f["name"].getDebugName(13)
        for author in (["2026 The Tinos"] if family == "Serif" else ["2020 The Arimo", "2026 The Arimo"]):
            assert author + " Project Authors" in f["name"].getDebugName(0)
        for cp in charset - SPACING:
            glyph = cmap[cp]
            assert glyph != ".notdef" and f["glyf"][glyph].numberOfContours, (path.name, hex(cp))
        f.flavor = None
        stream = io.BytesIO()
        f.save(stream)
        font = hb.Font(hb.Face(stream.getvalue()))
        raster = ImageFont.truetype(io.BytesIO(stream.getvalue()), size=36)
        for ch in set(REQUIRED) - {" "}:
            result = shape(font, ch)
            assert len(result) == 1 and result[0][0] == f.getGlyphID(cmap[ord(ch)]) > 0, (path.name, ch)
            assert raster.getmask(ch).getbbox(), (path.name, ch)
            assert result == shape(font, unicodedata.normalize("NFD", ch)), (path.name, ch)
        return {"file": path.name, "sha256": hashlib.sha256(path.read_bytes()).hexdigest(),
                "codepoints": len(cmap), "glyphs": {ch: cmap[ord(ch)] for ch in TEST},
                "embed_fsType": f["OS/2"].fsType, "passed": True}


def main() -> None:
    if not __debug__:
        raise RuntimeError("Run without -O so assertions are active")
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--version", default="1.200")
    version = parser.parse_args().version
    root = Path(__file__).resolve().parents[1]
    charset = set(load_charset(root / "data/document-charset.txt"))
    tag = version_tag(version)
    checked = []
    for family, styles in (("Serif", SERIF), ("Sans", SANS)):
        for style in styles:
            stem = f"Tishte{family}-{style.key}-{tag}"
            for suffix in (f"{stem}.ttf", f"web/{stem}.woff2"):
                checked.append(check(root / "build" / suffix, charset, version, family))
    target = root / "artifacts/reports" / f"document-symbols-{tag}.json"
    target.parent.mkdir(exist_ok=True, parents=True)
    target.write_text(json.dumps({"version": version, "files": checked, "passed": True},
                                    ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(f"{len(checked)} files, {len(charset)} codepoints each. ASCII, Greek, Mari, symbols and embedding passed.")


if __name__ == "__main__":
    main()
