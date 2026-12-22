"""Browser acceptance checks for the built, local-only Avatar Lab."""

import json
import shutil
from pathlib import Path

from playwright.sync_api import Page, sync_playwright  # type: ignore[import-not-found]

ROOT = Path(__file__).resolve().parent
OUT = ROOT / ".local"
CATS = json.loads((ROOT / "../../docs/design/avatars/esempi/gatti.json").read_text())
DOGS = json.loads((ROOT / "../../docs/design/avatars/esempi/cani.json").read_text())
URL = "http://127.0.0.1:4173/"


def check_canine_bounds(page: Page) -> None:
    # Transform actual ear and tail paths from their local frames into viewBox units.
    result = page.evaluate("""async () => {
    const {render} = await import('#lab/render');
    const dogs = JSON.parse(document.getElementById('catalog').textContent).dogs;
    const tmp = document.createElement('div');
    document.body.append(tmp);
    let count=0, minY=512, maxX=0;
    for(const pet of structuredClone(dogs)) {
      for(const {head} of dogs) for(const {ears} of dogs) for(const {tail} of dogs) {
        for(const height of [90,110]) for(const width of [90,110])
        for(const size of [90,110]) {
          const proportions = {height,width,head:size};
          tmp.innerHTML = render({...pet,head,ears,tail,proportions},'test');
          const svg=tmp.firstChild;
          const parts = '[data-part^="ear."],[data-part="tail.base"]';
          const nodes = tmp.querySelectorAll(parts);
          if(nodes.length !== 3) throw Error('Missing canine parts');
          for(const node of nodes) {
            const box=node.querySelector('clipPath + path').getBBox();
            const mx=svg.getScreenCTM().inverse().multiply(node.getScreenCTM());
            for(const x of [box.x,box.x+box.width]) for(const y of [box.y,box.y+box.height]){
              const pt = new DOMPoint(x,y).matrixTransform(mx);
              if(pt.x<1 || pt.y<1 || pt.x>511 || pt.y>511)
                throw Error(JSON.stringify({pt,head,height,size}));
              minY=Math.min(pt.y,minY); maxX=Math.max(maxX,pt.x);
            }
          }
          ++count;
        }
      }
    }
    tmp.remove();
    return {count,minY,maxX};
 }""")
    assert result["count"] == 648
    print("Canine limits", result)


def dogs(page: Page) -> None:
    click = page.click
    page.screenshot(path=OUT / "editor-cani.png", full_page=True)
    for i, recipe in enumerate(DOGS):
        click(f'[data-base="{i}"]')
        click("#files")
        assert json.loads(page.input_value("#json")) == recipe
        click("#close")
        with page.expect_download() as vector:
            click("#vector")
        body = recipe["body"]
        assert vector.value.path().read_text() == (OUT / f"{body}.svg").read_text().replace(
            body + "-", "quokka-"
        )

    click('[data-base="1"]')
    click('[data-tab="face"]')
    click('[data-field="ears.right.shape"][data-key="drop"]')
    click('[data-field="ears.right.tone"][data-key="paper"]')
    click('[data-tab="body"]')
    page.press('[data-range="width"]', "End")
    click("#files")
    with page.expect_download() as downloaded:
        click("#download")
    modified = json.loads(downloaded.value.path().read_text())
    assert modified["proportions"]["width"] == 110
    assert modified["ears"]["right"] == {"shape": "drop", "tone": "paper", "notch": True}
    assert modified["ears"]["left"] == DOGS[1]["ears"]["left"]
    page.fill("#json", json.dumps(dict(modified, catalogVersion="cat.1")))
    click("#apply")
    assert page.inner_text("#error")
    click("#close")
    click("#save")
    click('#canvas [data-species="cat"]')
    assert page.is_disabled("#undo")
    click('[data-base="2"]')
    click("#save")
    click('#canvas [data-species="dog"]')
    assert page.input_value('[data-range="width"]') == "110"
    click("#undo")
    assert page.input_value('[data-range="width"]') == "100"
    click("#redo")
    click('#canvas [data-species="cat"]')
    click("#files")
    assert json.loads(page.input_value("#json")) == CATS[2]
    page.set_input_files("#file", downloaded.value.path())
    page.wait_for_selector("#dialog", state="hidden")
    assert page.get_attribute('#canvas [data-species="dog"]', "aria-pressed") == "true"
    page.reload()
    click("#library")
    assert page.locator("[data-load]").count() == 2
    click('[data-load="0"]')
    click("#files")
    assert json.loads(page.input_value("#json")) == modified
    click("#close")
    click("#random")
    click("#files")
    assert json.loads(page.input_value("#json"))["species"] == "dog"
    click("#close")
    click("#undo")
    click("#compare")
    page.select_option("[data-slot='0']", label="Gatto · Slanciato")
    assert page.locator("article:first-child .study [data-part='whiskers.R']").count() == 1
    page.select_option("[data-slot='0']", label="Cane · Atletico")
    click('#comparison [data-species="cat"]')
    click('#comparison [data-species="dog"]')
    click("#edit")
    page.evaluate("localStorage.clear()")
    page.reload()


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


def plates(page: Page, prefix: str) -> None:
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
        page.locator("#board").screenshot(path=OUT / f"{prefix}{theme}.png")
        page.click("#theme")
    page.check("#uniform")
    assert not page.locator("#board [data-mark]").count()
    page.locator("#board").screenshot(path=OUT / f"{prefix}sagome.png")
    page.locator("#board").evaluate("el => el.removeAttribute('style')")
    page.uncheck("#hide")
    page.uncheck("#uniform")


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
    plates(page, "")
    page.click('#comparison [data-species="dog"]')
    plates(page, "cani-")
    page.click('#comparison [data-species="cat"]')
    page.select_option("[data-slot='0']", label="Gatto 1")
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
        check_canine_bounds(page)
        dogs(page)
        page.click('#canvas [data-species="cat"]')
        editor(page)
        compare(page)
        responsive(page)
        page.click('#canvas [data-species="dog"]')
        responsive(page)
        page.context.set_offline(True)
        page.goto("about:blank")
        page.set_content((OUT / "index.html").read_text())
        page.click('[data-base="2"]')
        assert (page.get_attribute("#figure", "aria-label") or "").startswith("Massiccio")
        page.click('#canvas [data-species="cat"]')
        page.click('[data-base="2"]')
        assert (page.get_attribute("#figure", "aria-label") or "").startswith("Robusto")
        assert not errors, errors[:4]
        browser.close()
        print("OK • dog + cat, JSON, storage, drag, undo/redo, anatomy, themes and sizes")


if __name__ == "__main__":
    main()
