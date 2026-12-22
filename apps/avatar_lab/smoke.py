"""Browser acceptance checks for the built, local-only Avatar Lab."""

import json
import shutil
from pathlib import Path

from playwright.sync_api import Page, sync_playwright  # type: ignore[import-not-found]

ROOT = Path(__file__).resolve().parent
OUT = ROOT / ".local"
CATS = json.loads((ROOT / "../../docs/design/avatars/esempi/gatti.json").read_text())
URL = "http://127.0.0.1:4173/"


def editor(page: Page) -> None:
    click = page.click
    page.screenshot(path=OUT / "editor.png", full_page=True)
    # Construct B from A without selecting B.
    for field, value in [
        ("body", "compact"),
        ("tail.shape", "curved"),
        ("head", "round"),
        ("ears.right.shape", "round"),
        ("ears.left.shape", "round"),
        ("coat.base", "paper"),
        ("coat.bib", "none"),
        ("coat.blaze", "none"),
        ("tail.tip", "solid"),
    ]:
        if field == "head":
            click('[data-tab="face"]')
        if field == "ears.left.shape":
            click('[data-key="left"]')
        if field == "coat.base":
            click('[data-tab="coat"]')
        click(f'[data-field="{field}"][data-key="{value}"]')
    click('[data-tab="marks"]')
    for _ in range(2):
        click('[data-action="remove"]')
    for mark in CATS[1]["coat"]["marks"]:
        click('[data-action="add"]')
        click(f'[data-new="{mark["shape"]}:{mark["side"]}"]')
        for prop, base in [("x", 0), ("y", 0), ("scale", 100)]:
            delta = mark[prop] - base
            for _ in range(abs(delta)):
                page.press(f'[data-range="{prop}"]', "ArrowLeft" if delta < 0 else "ArrowRight")
    click("#files")
    with page.expect_download() as downloaded:
        click("#download")
    assert json.loads(downloaded.value.path().read_text()) == CATS[1]
    page.fill("#json", json.dumps(dict(CATS[1], unknown=True)))
    click("#apply")
    assert "estranee" in page.inner_text("#error")
    click("#close")
    with page.expect_download() as vector:
        click("#vector")
    assert vector.value.path().read_text() == (OUT / "compact.svg").read_text().replace(
        "compact-", "quokka-"
    )
    click("#save")
    page.reload()
    click("#library")
    click("[data-load]")
    click("#files")
    assert json.loads(page.input_value("#json")) == CATS[1]
    page.set_input_files("#file", downloaded.value.path())
    page.wait_for_selector("#dialog", state="hidden")
    click('[data-tab="marks"]')

    def screen_x(selector: str) -> float:
        return float(page.locator(selector).evaluate("g => g.getScreenCTM().e"))

    for parent in ["#figure", "#portrait"]:
        patch = screen_x(parent + ' [data-mark="eye_patch:right"]')
        assert patch < screen_x(parent + ' [data-part="muzzle"]')
    assert screen_x('#figure [data-mark="flank_oval:left"]') > screen_x(
        '#figure [data-part="muzzle"]'
    )
    assert not page.locator('#portrait [data-mark="flank_oval:left"]').count()

    patch = page.locator('#figure [data-mark="eye_patch:right"]')
    x, y = patch.evaluate("g => {const m=g.getScreenCTM();return [m.e,m.f-30]}")
    page.mouse.move(x, y)
    page.mouse.down()
    page.mouse.move(x + 24, y + 24, steps=8)
    page.mouse.up()
    assert page.input_value('[data-range="x"]') == "10"
    click("#undo")
    assert page.input_value('[data-range="x"]') == "-2"
    assert page.input_value('[data-range="y"]') == "0"
    click("#redo")
    assert page.input_value('[data-range="y"]') == "10"
    click("#undo")
    click('[data-key="left"]')
    assert screen_x('#figure [data-mark="eye_patch:left"]') > screen_x(
        '#figure [data-part="muzzle"]'
    )
    click("#undo")
    click('[data-tab="body"]')
    page.press('[data-range="height"]', "End")
    click("#files")
    assert json.loads(page.input_value("#json"))["proportions"]["height"] == 110
    click("#close")
    click('[data-base="2"]')
    click('[data-key="short"]')
    click("#cancel")
    assert page.get_attribute('[data-key="long"]', "aria-pressed") == "true"
    click('[data-key="short"]')
    click("#accept")
    click("#undo")
    click("#random")
    click("#undo")
    click("#files")
    assert json.loads(page.input_value("#json")) == CATS[2]
    click("#close")


def compare(page: Page) -> None:
    page.click("#compare")
    assert page.locator(".study > svg").count() == 3
    assert page.locator(".sizes .ring").count() == 21
    for ring in page.locator("article:first-child .ring").all():
        side = float(ring.locator("..").inner_text().replace(",", "."))
        assert (
            abs(ring.locator("svg").evaluate("s=>s.getBoundingClientRect().width") - side + 6)
            < 0.02
        )
    assert page.evaluate("""() => {
        const ids = [...document.querySelectorAll('[id]')].map(e=>e.id);
        return new Set(ids).size === ids.length;
    }""")
    page.check("#hide")
    # Lay the anonymous plate out at the dossier's 3:2 aspect ratio.
    page.locator("#board").evaluate(
        "el => el.style.cssText='width:1200px;height:800px;align-content:center'"
    )
    page.locator("#board").evaluate("""el => {
        const {x,y} = el.getBoundingClientRect();
        el.style.translate = (Math.round(x)-x)+'px '+(Math.round(y)-y)+'px';
    }""")
    for theme in ["chiaro", "scuro"]:
        page.locator("#board").screenshot(path=OUT / f"{theme}.png")
        page.click("#theme")
    page.check("#uniform")
    assert not page.locator("#board [data-mark]").count()
    page.locator("#board").screenshot(path=OUT / "sagome.png")
    page.locator("#board").evaluate("el => el.removeAttribute('style')")
    page.uncheck("#hide")
    page.uncheck("#uniform")
    page.select_option("[data-slot='0']", "4")
    assert page.locator('article:first-child .study [data-mark="eye_patch:right"]').count() == 1
    page.click("#edit")
    page.click("#library")
    page.click("[data-remove]")
    page.click("#accept")
    assert page.locator("[data-load]").count() == 0
    page.click("#close")


def responsive(page: Page) -> None:
    for width in [320, 339, 390, 430, 768, 1024]:
        page.set_viewport_size({"width": width, "height": 844})
        for tab in ["body", "face", "coat", "marks"]:
            page.locator(f'[data-tab="{tab}"]').evaluate("el=>el.click()")
            assert page.evaluate("document.body.scrollWidth <= innerWidth"), (width, tab)
        page.click("#compare")
        assert page.evaluate("document.body.scrollWidth <= innerWidth"), width
        page.click("#edit")


def main() -> None:
    with sync_playwright() as pw:
        browser = pw.chromium.launch(executable_path=shutil.which("chromium"))
        page = browser.new_page(viewport={"width": 1440, "height": 920})
        page.set_default_timeout(4000)
        errors: list[str] = []
        page.on("pageerror", lambda exc: errors.append(str(exc)[:160]))
        page.on(
            "console", lambda msg: errors.append(msg.text[:160]) if msg.type == "error" else None
        )
        page.route(
            "**/*", lambda route: route.continue_() if route.request.url == URL else route.abort()
        )
        page.goto(URL)
        page.wait_for_selector("#figure svg")
        page.evaluate("document.fonts.ready")
        assert page.evaluate("document.fonts.check('600 30px Fraunces')")
        editor(page)
        compare(page)
        responsive(page)
        page.context.set_offline(True)
        page.goto("about:blank")
        page.set_content((OUT / "index.html").read_text())
        page.click('[data-base="2"]')
        assert (page.get_attribute("#figure", "aria-label") or "").startswith("Robusto")
        assert not errors, errors[:4]
        browser.close()
        print("OK • A → B, JSON, storage, drag, undo/redo, anatomical sides, themes and sizes")


if __name__ == "__main__":
    main()
