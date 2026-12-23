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


def moving_bounds(page: Page) -> None:
    result = page.evaluate("""async () => {
    const {render} = await import('#lab/render');
    const {bindRig} = await import('#lab/rig');
    const {sample} = await import('#lab/motion');
    const {cats,dogs} = JSON.parse(document.getElementById('catalog').textContent);
    const tmp = document.createElement('div');
    tmp.style = 'position:fixed;top:0;width:512px;height:512px';
    document.body.append(tmp);
    let count=0, minTop=512, minRight=512, maxTailY=0;
    const frames = [0,.38,.82,1.42,1.93,2.63,3.96,4.78,5.57,6.45,7.88,8.35,10.8];
    for(const pets of [cats,dogs]) for(const pet of pets)
    for(const {head} of pets) for(const {ears} of pets) for(const height of [90,110]) {
      const model = {...pet,head,ears,fur:'long',proportions:{height,width:110,head:110}};
      tmp.innerHTML = render(model,'test');
      const svg = tmp.firstChild, frame = svg.viewBox.baseVal;
      const apply = bindRig(svg,model);
      const nodes = [...tmp.querySelectorAll('[data-part^="ear."],[data-part="tail.base"]')]
        .map(n => n.querySelector('clipPath + path'));
      const paws = tmp.querySelectorAll('[data-part^="paw."]');
      const rest = nodes[0].getAttribute('d');
      for(const t of frames) {
        apply(sample('idle',t,model.species));
        const inv = svg.getCTM().inverse();
        for(const [i,node] of nodes.entries()) {
          const box = node.getBBox(), matrix = inv.multiply(node.getCTM());
          for(const x of [box.x,box.x+box.width]) for(const y of [box.y,box.y+box.height]){
            const pt = new DOMPoint(x,y).matrixTransform(matrix);
            minTop = Math.min(pt.y-frame.y,minTop);
            minRight = Math.min(frame.x+frame.width-pt.x,minRight);
            if(i===0) maxTailY = Math.max(pt.y,maxTailY);
          }
        }
        for(const paw of paws) {
          if(Math.abs(inv.multiply(paw.getCTM()).f-464) > .001) throw Error('Paw contact lost');
        }
        const mask = nodes[0].previousElementSibling.firstChild;
        if(mask.getAttribute('d')!==nodes[0].getAttribute('d')) throw Error('Tail mask drift');
        count++;
      }
      if(rest!==nodes[0].getAttribute('d')) throw Error('Loop seam');
    }
    tmp.remove();
    return {count,minTop,minRight,maxTailY};
 }""")
    print("Sampled animation bounds", result)
    assert result["count"] == 1404
    assert min(result["minTop"], result["minRight"]) > 0
    assert result["maxTailY"] <= 464


def motion(page: Page) -> None:
    def seek(seconds: float) -> None:
        page.locator("#timeline").evaluate(
            "(el,t) => {el.value=t; el.dispatchEvent(new Event('input'))}", seconds
        )

    assert page.get_attribute("#play", "aria-label") == "Riproduci"
    assert page.input_value("#timeline") == "0"
    page.select_option("#clip", "tilt")
    seek(0.72)
    head = page.locator('#figure [data-part="head"]')
    tilted = head.get_attribute("transform") or ""
    assert "rotate(13 " in tilted
    page.click("#next")
    assert abs(float(page.input_value("#timeline")) - 0.753) < 0.001
    page.click("#previous")
    assert tilted == head.get_attribute("transform")
    page.click('[data-tab="rig"]')
    for key in ["bones", "anchors", "pivots"]:
        page.check(f'[data-inspect="{key}"]')
    assert page.locator("#figure [data-overlay] circle").count() >= 20
    page.uncheck('[data-inspect="tail"]')
    assert page.locator('#figure [data-part="tail.base"]').is_hidden()
    page.check('[data-inspect="tail"]')
    page.screenshot(path=OUT / "rig.png", full_page=True)
    page.click("#compare")
    page.select_option("[data-slot='2']", label="Gatto · Slanciato")
    transforms = page.locator('.study [data-part="head"]').evaluate_all(
        'els=>els.map(e=>e.getAttribute("transform"))'
    )
    assert transforms[:2] == [tilted, tilted]
    assert "rotate(10 " in transforms[2]
    assert page.locator(".sizes [data-overlay]").count() == 0
    page.screenshot(path=OUT / "rig-confronto.png", full_page=True)
    page.click("#edit")
    page.click('[data-action="restore"]')
    assert page.locator("[data-overlay]").count() == 0
    page.click("#expand")
    page.select_option("#clip", "blink")
    assert page.get_attribute("#loop", "aria-pressed") == "false"
    page.select_option("#speed", ".5")
    page.click("#play")
    page.wait_for_function("document.querySelector('#timeline').value === '0.18'")
    assert page.get_attribute("#play", "aria-label") == "Riproduci"
    page.keyboard.press("Escape")
    assert page.locator("#canvas > #player").count() == 1
    page.select_option("#clip", "idle")
    assert page.get_attribute("#loop", "aria-pressed") == "true"
    page.select_option("#speed", "2")
    seek(10.77)
    page.click("#play")
    page.wait_for_function("document.querySelector('#timeline').valueAsNumber < 2")
    page.click("#play")
    assert float(page.input_value("#timeline")) < 2

    # Exercise real-time playback separately from reduced-motion snapshots.
    page.emulate_media(reduced_motion="no-preference")
    page.reload()
    page.wait_for_function("document.querySelector('#timeline').valueAsNumber > 0.1")
    assert page.get_attribute("#auto", "aria-pressed") == "true"
    assert page.is_disabled("#loop")
    recent: list[str] = []
    for _ in range(5):
        current = page.input_value("#clip")
        assert current not in recent[-3:] and current != "life"
        recent.append(current)
        page.eval_on_selector(
            "#timeline", "t=>{t.value=t.max-.06;t.dispatchEvent(new Event('input'))}"
        )
        page.click("#play")
        page.wait_for_function("key=>document.querySelector('#clip').value!==key", arg=current)
    page.click("[data-tab=rig]")
    page.click("[data-mood='2']")
    page.click("[data-action=call]")
    assert page.input_value("#clip") == "watch"
    page.click("#files")
    paused = page.input_value("#timeline")
    page.evaluate("new Promise(r => requestAnimationFrame(() => requestAnimationFrame(r)))")
    assert paused == page.input_value("#timeline")
    page.click("#close")
    page.wait_for_function("(t) => document.querySelector('#timeline').value !== t", arg=paused)
    page.select_option("#clip", "listen")
    assert page.get_attribute("#auto", "aria-pressed") == "false"
    assert page.is_enabled("#loop")
    page.wait_for_function("document.querySelector('#timeline').valueAsNumber > 0.1")
    page.emulate_media(reduced_motion="reduce")
    page.wait_for_selector('#play[aria-label="Riproduci"]')
    # Advance a deterministic clock across a simulated 60-second tab suspension.
    times = page.evaluate("""() => {
      const byId = id => document.getElementById(id);
      let tick;
      window.requestAnimationFrame = fn => { tick = fn; return 1; };
      window.cancelAnimationFrame = () => { tick = null; };
      function hidden(value) {
        Object.defineProperty(document,'hidden',{value,configurable:true});
        document.dispatchEvent(new Event('visibilitychange'));
      }
      const elapsed = () => byId('timeline').valueAsNumber;
      byId('clip').value = 'breathe';
      byId('clip').dispatchEvent(new Event('change'));
      byId('speed').value = '.5';
      byId('play').click();
      tick(0);
      tick(600);
      const before = elapsed();
      hidden(true);
      if (tick) throw Error('Background clock still scheduled');
      hidden(false);
      tick(60600);
      const resumed = elapsed();
      tick(61000);
      return [before,resumed,elapsed()];
    }""")
    assert times == [0.3, 0.3, 0.5]
    page.reload()


def activities(page: Page) -> None:
    def seek(t: float) -> None:
        page.locator("#timeline").evaluate(
            "(el,v)=>{ el.value=v; el.dispatchEvent(new Event('input')) }", t
        )

    page.click('[data-tab="rig"]')
    for pose in ["stand", "crouch", "down", "sleep", "awake", "bow", "sit"]:
        page.click(f'[data-pose="{pose}"]')
        assert page.get_attribute("#play", "aria-label") == "Riproduci"
        assert page.locator("#figure svg[data-profile]").count() == 1
        assert page.locator('#figure [data-part^="hock."]').count() == 2
    page.check('[data-inspect="bones"]')
    page.check('[data-inspect="pivots"]')
    page.click('[data-clip="walk"]')
    assert page.get_attribute("#play", "aria-label") == "Pausa"
    seek(0.62)
    page.screenshot(path=OUT / "camminata.png", full_page=True)
    page.uncheck('[data-inspect="legs"]')
    assert page.locator('#figure [data-part="hindPaw.L"]').is_hidden()
    page.click('[data-action="restore"]')
    page.click("#compare")
    page.click('[data-clip="roll"]')
    seek(2.52)
    assert page.locator(".study svg[data-profile]").count() == 3
    assert page.locator(".sizes svg[data-profile]").count() == 0
    for species in ["dog", "cat"]:
        page.click(f'#comparison [data-species="{species}"]')
        page.locator("#board").screenshot(path=OUT / f"rotolamento-{species}.png")
        assert page.input_value("#timeline") == "2.52"
    page.click("#edit")
    page.click('[data-clip="cuddle"]')
    page.click("#sound")
    assert page.get_attribute("#sound", "aria-pressed") == "true"
    page.click("#sound")
    assert page.get_attribute("#sound", "aria-pressed") == "false"
    seek(1.55)
    page.click('#canvas [data-species="dog"]')
    assert page.is_hidden("#sound")
    assert page.inner_text('[data-clip="cuddle"]') == "Coccole"
    page.select_option("#clip", "play")
    seek(1.8)
    assert page.locator('#figure [data-part="ball"]').is_visible()
    page.select_option("#clip", "idle")
    assert page.locator("#figure [data-profile]").count() == 0
    assert page.locator('#figure [data-part="head"]').count() == 1
    assert page.locator('#figure [data-mark^="sock:"]').count() == 2
    assert page.evaluate("""() => {
        const ids = [...document.querySelectorAll('[id]')].map(e=>e.id);
        return new Set(ids).size === ids.length;
    }""")
    page.reload()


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


def colors(page: Page) -> None:
    for species in ["cat", "dog"]:
        page.click(f'#canvas [data-species="{species}"]')
        page.click('[data-tab="coat"]')
        page.click('[data-field="coat.base"][title="Fulvo"]')
        page.eval_on_selector(
            '[data-color="coat.accent"]',
            """input=>{
            input.value='#f2dcbc';
            input.dispatchEvent(new Event('change',{bubbles:true}));
        }""",
        )
        page.click('[data-field="tail.tone"][title="Cacao"]')
        page.click("#undo")
        page.click("#redo")
        page.click('[data-tab="body"]')
        page.press('[data-range="width"]', "ArrowRight")
        page.click('[data-action="defaults"]')
        page.click("#files")
        data = json.loads(page.input_value("#json"))
        assert data["schemaVersion"] == 3 and data["proportions"]["width"] == 100
        assert data["coat"]["base"] == "#c56e37" and data["coat"]["accent"] == "#f2dcbc"
        assert data["tail"]["tone"] == "#593b31"
        page.click("#close")
        page.click("#save")
        page.click("#reset")
        page.click("#library")
        page.click("[data-load]")
        page.click("[data-tab=coat]")
        for key, t in [("run", 0.22), ("jump", 1.37), ("groom", 3.18)]:
            page.click(f'[data-clip="{key}"]')
            page.eval_on_selector(
                "#timeline", "(e,t)=>{e.value=t;e.dispatchEvent(new Event('input'))}", t
            )
            assert page.locator('#figure [fill="#c56e37"]').count() > 0
            assert page.locator('#figure [fill="#f2dcbc"]').count() > 0
            assert page.locator('#portrait [fill="#c56e37"]').count() > 0
            assert page.locator('#figure [fill="#593b31"]').count() > 0
            assert page.get_attribute("#auto", "aria-pressed") == "false"
            if key == "groom":
                page.screenshot(path=OUT / f"colore-{species}.png", full_page=True)
        page.evaluate("localStorage.clear()")
        page.reload()


def small_animals(page: Page) -> None:
    for species in ["rabbit", "rodent"]:
        page.click(f'#canvas [data-species="{species}"]')
        assert page.locator("#figure svg[data-small]").count() == 1
        assert page.inner_text('[data-clip="cuddle"]') == "Rosicchia"
        for index in range(3):
            page.click(f'[data-base="{index}"]')
            page.click("[data-tab=rig]")
            page.check("[data-inspect=bones]")
            page.check("[data-inspect=pivots]")
            pivots = [5, 4, 6][index] if species == "rodent" else 5
            assert page.locator("#figure [data-overlay] circle").count() == pivots
            for key, t in [("run", 0.21), ("jump", 1.37), ("groom", 2.4), ("cuddle", 1.55)]:
                page.select_option("#clip", key)
                page.eval_on_selector(
                    "#timeline", "(e,t)=>{e.value=t;e.dispatchEvent(new Event('input'))}", t
                )
                assert page.get_attribute("#sound", "hidden") is not None
                assert not page.locator("#figure svg").evaluate(
                    "svg=>/NaN|undefined|Infinity/.test(svg.outerHTML)"
                )
                if key == "cuddle":
                    assert page.get_attribute("#figure [data-sprig]", "opacity") == "1"
            page.click("[data-action=restore]")
            if species == "rodent" and index == 1:
                assert not page.locator('#figure [data-part="tail.base"]').count()
                page.click("[data-tab=coat]")
                assert not page.locator('[data-color="tail.tone"]').count()
        page.click("[data-tab=face]")
        page.click('[data-field="ears.right.tone"][title="Miele"]')
        page.click("[data-tab=coat]")
        page.click('[data-field="coat.base"][title="Fulvo"]')
        page.click("#save")
        page.click("#reset")
        page.click("#library")
        page.locator("[data-load]").first.click()
        page.click("#files")
        saved = json.loads(page.input_value("#json"))
        assert saved["species"] == species and saved["coat"]["base"] == "#c56e37"
        assert saved["ears"]["right"]["tone"] == "#dba569"
        page.click("#close")
        page.click("#compare")
        page.wait_for_function("!document.getElementById('message').textContent")
        page.locator("#board").screenshot(path=OUT / f"{species}.png")
        page.select_option("[data-slot='1']", label="Cane · Atletico")
        page.select_option("[data-slot='2']", label="Gatto · Robusto")
        page.select_option("#clip", "groom")
        assert page.locator(".study svg[data-small]").count() == 1
        assert page.locator(".study svg[data-profile]").count() == 2
        page.click("#edit")
        page.click("#random")
        page.click("#undo")
        page.click("#auto")
        page.wait_for_function("document.querySelector('#timeline').valueAsNumber > 0.1")
        page.click("#play")
        responsive(page)
        page.set_viewport_size({"width": 1440, "height": 920})
        page.reload()
    page.evaluate("localStorage.clear()")


def responsive(page: Page) -> None:
    for width in [320, 339, 390, 430, 768, 1024]:
        page.set_viewport_size({"width": width, "height": 844})
        for tab in ["body", "face", "coat", "marks", "rig"]:
            page.locator(f'[data-tab="{tab}"]').evaluate("el=>el.click()")
            assert page.evaluate("document.body.scrollWidth <= innerWidth"), (width, tab)
        page.select_option("#clip", "life")
        assert page.evaluate("document.body.scrollWidth <= innerWidth"), width
        page.click("#compare")
        assert page.evaluate("document.body.scrollWidth <= innerWidth"), width
        page.click("#edit")


def main() -> None:
    with sync_playwright() as pw:
        browser = pw.chromium.launch(executable_path=shutil.which("chromium"))
        page = browser.new_page(reduced_motion="reduce", viewport={"width": 1440, "height": 920})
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
        moving_bounds(page)
        motion(page)
        activities(page)
        dogs(page)
        colors(page)
        small_animals(page)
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
        page.select_option("#clip", "life")
        page.click("#play")
        page.wait_for_function("document.querySelector('#timeline').valueAsNumber > 0")
        page.goto("about:blank")
        page.set_content((OUT / "piccoli.html").read_text())
        page.wait_for_selector('#canvas [data-species="rabbit"][aria-pressed="true"]')
        page.click('#canvas [data-species="rodent"]')
        page.click('[data-clip="cuddle"]')
        page.wait_for_selector('#figure [data-sprig][opacity="1"]')
        assert not errors, errors[:4]
        browser.close()
        print("OK • four catalogs, JSON, storage, drag, undo/redo, anatomy, themes and sizes")


if __name__ == "__main__":
    main()
