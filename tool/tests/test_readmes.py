# SPDX-License-Identifier: GPL-3.0-only
"""Keep the two README entry points usable as the app and releases change."""

from pathlib import Path
import re
import unittest
from urllib.parse import unquote, urlsplit


ROOT = Path(__file__).resolve().parents[2]
READMES = ("README.md", "README.zh-CN.md")
RELEASES = "https://github.com/W1nnnd/PerAnt/releases/"
LINK = re.compile(r'\]\(([^\s)]+)\)|\b(?:href|src)="([^"]+)"')


def targets(source):
    return {markdown or html for markdown, html in LINK.findall(source)}


def anchors(source):
    return {
        re.sub(r"[^\w -]", "", heading.lower()).replace(" ", "-")
        for heading in re.findall(r"^#{1,6} (.+)$", source, re.MULTILINE)
    }


class ReadmeTests(unittest.TestCase):
    def test_repository_links_and_anchors_exist(self):
        for name in (*READMES, "CONTRIBUTING.md"):
            doc = ROOT / name
            for target in sorted(targets(doc.read_text(encoding="utf-8"))):
                url = urlsplit(target)
                if url.scheme or url.netloc:
                    continue
                with self.subTest(doc=name, link=target):
                    path = doc.parent / unquote(url.path) if url.path else doc
                    self.assertTrue(path.exists(), f"Missing link target: {target}")
                    if url.fragment and path.suffix.lower() == ".md":
                        self.assertIn(
                            unquote(url.fragment), anchors(path.read_text(encoding="utf-8"))
                        )

    def test_languages_agree_on_releases_and_current_build(self):
        app = (ROOT / "apps/perant/pubspec.yaml").read_text(encoding="utf-8")
        version = re.search(r"^version: (.+)$", app, re.MULTILINE).group(1)
        apk = f"PerAnt-{version.split('+')[0]}-debug-arm64.apk"
        release_links = []
        for name, translation in zip(READMES, reversed(READMES)):
            source = (ROOT / name).read_text(encoding="utf-8")
            links = targets(source)
            release_links.append({link for link in links if link.startswith(RELEASES)})
            with self.subTest(doc=name):
                self.assertIn(translation, links)
                self.assertIn("CONTRIBUTING.md", links)
                self.assertIn(f"**{version}**", source)
                self.assertIn(f"adb install -r artifacts/apk/{apk}", source)
        self.assertTrue(release_links[0], "The README needs a public release link.")
        self.assertEqual(*release_links)
