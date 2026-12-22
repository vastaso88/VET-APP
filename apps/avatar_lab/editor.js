import {resolve, clamp, randomCat, markKey, resize} from '#lab/spec';
import {render} from '#lab/render';
import {controls, names, availableMarks} from '#lab/controls';
import {icon} from '#lab/icons';

const $ = id => document.getElementById(id);
const {cats, schema} = JSON.parse($('catalog').textContent);
const validate = spec => resolve(spec, schema);
const presets = cats.map(validate);
const historyBack = [], historyForward = [];
let state = {cat: presets[0], base: 0};
let tab = 'body', side = 'right', selected, zoom = 100;
let transaction, drag, toastTimer, pan;
let offset = {x: 0, y: 0};
const dialog = $('dialog');
const key = 'quokka.avatarLab.synthetic.1';

for (const el of document.querySelectorAll('[data-icon]')) {
  el.insertAdjacentHTML('afterbegin', icon(el.dataset.icon));
  if (el.title) el.setAttribute('aria-label', el.title);
}

function announce(text) {
  clearTimeout(toastTimer);
  $('message').textContent = text;
  toastTimer = setTimeout(() => $('message').textContent = '', 3500);
}
function modal(title, body) {
  $('title').textContent = title;
  $('content').innerHTML = body;
  $('error').textContent = '';
  dialog.showModal();
}
$('close').onclick = () => dialog.close();
function confirmChange(text, action, preview = '') {
  modal('Conferma modifica', `${preview}<p>${text}</p>
    <div class="row"><button id="cancel">Annulla</button><button class="primary" id="accept">Conferma</button></div>`);
  $('cancel').onclick = () => dialog.close();
  $('accept').onclick = () => { dialog.close(); action(); };
}

function description(cat) {
  return `${names[cat.body]}, pelo ${names[cat.fur].toLowerCase()}, mantello ${names[cat.coat.base].toLowerCase()}`;
}
function portrait(cat, id, size) {
  return `<span class="ring" style="--diameter:${size}px">${render(cat,id,{portrait:true,size})}</span>`;
}
$('presets').innerHTML = presets.map((cat, i) =>
  `<button data-base="${i}">${portrait(cat,'preset'+i,72)}
  <span>${names[cat.body]}<small>Pelo ${names[cat.fur].toLowerCase()}</small></span>${icon('check')}</button>`).join('');

function draw() {
  const {cat} = state;
  $('figure').setAttribute('aria-label', description(cat));
  $('figure').innerHTML = render(cat,'main',{guides:$('guides').ariaPressed === 'true'});
  $('portrait').innerHTML = portrait(cat,'inset',112);
  if (tab === 'marks') {
    for (const el of $('figure').querySelectorAll('[data-mark]')) {
      el.classList.toggle('selected',el.dataset.mark === selected);
    }
  }
  $('undo').disabled = !historyBack.length;
  $('redo').disabled = !historyForward.length;
}
function refresh() {
  const {cat, base} = state;
  if (!cat.coat.marks.some(m => markKey(m) === selected))
    selected = cat.coat.marks.length ? markKey(cat.coat.marks[0]) : null;
  for (const el of $('presets').children) el.ariaPressed = String(Number(el.dataset.base) === base);
  for (const el of $('tabs').children) el.ariaPressed = String(el.dataset.tab === tab);
  const focus = document.activeElement;
  const focusIndex = [...$('fields').querySelectorAll('button,input')].indexOf(focus);
  $('fields').innerHTML = controls(cat, tab, side, selected);
  if (focusIndex >= 0) $('fields').querySelectorAll('button,input')[focusIndex]?.focus({preventScroll:true});
  draw();
}
function record(previous) {
  if (JSON.stringify(previous) !== JSON.stringify(state)) {
    historyBack.push(previous);
    if (historyBack.length > 100) historyBack.shift();
    historyForward.length = 0;
  }
}
function setCat(cat, base = state.base) {
  const previous = state;
  state = {cat: validate(cat), base};
  record(previous);
  refresh();
}
function change(edit) {
  const cat = structuredClone(state.cat);
  edit(cat);
  setCat(cat);
}
function travel(from, to) {
  if (!from.length || transaction) return;
  to.push(state);
  state = from.pop();
  refresh();
}
$('undo').onclick = () => travel(historyBack, historyForward);
$('redo').onclick = () => travel(historyForward, historyBack);
$('reset').onclick = () => setCat(presets[state.base], state.base);
$('random').onclick = () => setCat(randomCat(presets));
$('presets').onclick = e => {
  const button = e.target.closest('button');
  if (button) {
    const i = Number(button.dataset.base);
    setCat(presets[i],i);
  }
};
$('tabs').onclick = e => {
  const button = e.target.closest('button');
  if (button) { tab = button.dataset.tab; refresh(); }
};
const chosen = (cat, id = selected) => cat.coat.marks.find(m => markKey(m) === id);

function selectField(field, value) {
  if (field === 'side') {
    if (tab === 'marks') {
      const current = chosen(state.cat);
      const next = markKey({...current,side:value});
      if (next !== selected && chosen(state.cat,next)) {
        announce('Questo segno è già presente sul lato scelto.');
        return;
      }
      const old = selected;
      selected = next;
      change(cat => { chosen(cat,old).side = value; });
    } else { side = value; refresh(); }
    return;
  }
  const cat = structuredClone(state.cat);
  const keys = field.split('.');
  const last = keys.pop();
  keys.reduce((obj,k) => obj[k],cat)[last] = value;
  if (cat.fur === 'short' && (cat.head === 'tufted' || cat.coat.bib === 'ruff')) {
    if (field === 'fur') {
      if (cat.head === 'tufted') cat.head = 'round';
      if (cat.coat.bib === 'ruff') cat.coat.bib = 'slim';
      confirmChange('Il pelo corto richiede di sostituire i ciuffi con un muso rotondo e la gorgiera con un petto sottile, se presenti.', () => setCat(cat));
    } else {
      cat.fur = 'long';
      confirmChange('Questa variante richiede il pelo lungo. Vuoi applicarlo?', () => setCat(cat));
    }
  } else setCat(cat);
}

$('fields').onclick = e => {
  const button = e.target.closest('button');
  if (!button) return;
  const data = button.dataset;
  if (data.field) selectField(data.field,data.key);
  if (data.markKey) { selected = data.markKey; refresh(); }
  switch (data.action) {
    case 'defaults': change(cat => { delete cat.proportions; cat.schemaVersion = 1; }); break;
    case 'add': modal('Aggiungi macchia',availableMarks(state.cat)); break;
    case 'remove': change(cat => { cat.coat.marks = cat.coat.marks.filter(m => markKey(m) !== selected); }); break;
    case 'center': change(cat => Object.assign(chosen(cat), {x:0,y:0})); break;
    case 'both': {
      const other = side === 'right' ? 'left' : 'right';
      const cat = structuredClone(state.cat);
      cat.eyes[other] = cat.eyes[side];
      cat.ears[other] = {...cat.ears[side]};
      confirmChange(`Copia orecchio e iride sulla parte ${names[other].toLowerCase()} del gatto?`,
        () => setCat(cat), `<div class="pair">${portrait(state.cat,'before',112)} → ${portrait(cat,'after',112)}</div>`);
    }
  }
};
$('content').onclick = e => {
  const id = e.target.closest('button')?.dataset.new;
  if (!id) return;
  const [shape, side] = id.split(':');
  selected = id;
  change(cat => cat.coat.marks.push({shape,side,x:0,y:0,scale:100}));
  dialog.close();
};

// Keep one immutable baseline per continuous gesture, including pointer capture.
function begin() {
  transaction = state;
  state = structuredClone(state);
}
function end(cancel = false) {
  if (!transaction) return;
  if (cancel) state = transaction;
  else record(transaction);
  transaction = null;
  drag = null;
  draw();
}
function updateSlider(el,n) {
  el.value = n;
  el.nextElementSibling.textContent = n + '%';
}
$('fields').oninput = e => {
  const input = e.target, prop = input.dataset.range;
  if (!prop) return;
  if (!transaction) begin();
  const n = input.valueAsNumber;
  if (tab === 'marks') chosen(state.cat)[prop] = n;
  else resize(state.cat,prop,n);
  updateSlider(input,n);
  draw();
};
$('fields').onchange = e => {
  if (e.target.id === 'notch') change(cat => { cat.ears[side].notch = e.target.checked; });
  else end();
};
$('figure').onpointerdown = e => {
  if (!e.isPrimary || e.button !== 0 || transaction) return;
  const mark = e.target.closest('[data-mark]');
  if (!mark && zoom > 100) {
    pan = {id:e.pointerId, x:e.clientX-offset.x, y:e.clientY-offset.y};
    $('figure').setPointerCapture(e.pointerId);
    return;
  }
  if (!mark) {
    const part = e.target.closest('[data-part]')?.dataset.part;
    if (/^(eye|pupil|lid|ear|auricle)\.[LR]$/.test(part)) {
      side = part.endsWith('R') ? 'right' : 'left';
      tab = 'face';
      refresh();
    }
    return;
  }
  const matrix = mark.parentElement.getScreenCTM();
  drag = {id:e.pointerId, x:e.clientX, y:e.clientY,
    dx:Number(mark.dataset.width)*Math.abs(matrix.a)/100,
    dy:Number(mark.dataset.height)*Math.abs(matrix.d)/100};
  selected = mark.dataset.mark;
  tab = 'marks';
  $('figure').setPointerCapture(e.pointerId);
  begin();
  refresh();
};
$('figure').onpointermove = e => {
  if (pan?.id === e.pointerId) {
    const limit = Math.min($('figure').clientWidth, $('figure').clientHeight) * (zoom-100)/150;
    offset = {x:clamp(e.clientX-pan.x,-limit,limit), y:clamp(e.clientY-pan.y,-limit,limit)};
    $('figure').style.translate = offset.x+'px '+offset.y+'px';
    return;
  }
  if (e.pointerId !== drag?.id) return;
  const previous = chosen(transaction.cat), current = chosen(state.cat);
  for (const axis of ['x','y']) {
    const delta = (axis === 'x' ? e.clientX : e.clientY) - drag[axis];
    current[axis] = clamp(previous[axis] + Math.round(delta / drag['d'+axis]),-10,10);
    updateSlider($('fields').querySelector(`[data-range="${axis}"]`),current[axis]);
  }
  draw();
};
$('figure').onlostpointercapture = e => { pan = null; if (drag?.id === e.pointerId) end(); };
$('figure').onpointercancel = () => { if (drag) { end(true); refresh(); } };

function magnify(value) {
  zoom = clamp(value,75,150);
  offset = {x:0, y:0};
  $('figure').style.translate = 'none';
  $('figure').classList.toggle('magnified',zoom>100);
  $('figure').style.setProperty('--zoom',zoom/100);
  $('zoom').textContent = zoom+'%';
  $('minus').disabled = zoom === 75;
  $('plus').disabled = zoom === 150;
}
$('minus').onclick = () => magnify(zoom-25);
$('plus').onclick = () => magnify(zoom+25);
$('zoom').onclick = () => magnify(100);
$('guides').onclick = () => {
  $('guides').ariaPressed = String($('guides').ariaPressed !== 'true');
  draw();
};
$('expand').onclick = () => {
  const full = $('stage').classList.toggle('expanded');
  magnify(100);
  $('expand').innerHTML = icon(full ? 'close' : 'expand');
  $('expand').setAttribute('aria-label',full ? 'Riduci anteprima' : 'Espandi anteprima');
};
document.addEventListener('keydown', e => {
  if (dialog.open) return;
  if (e.key === 'Escape' && $('stage').classList.contains('expanded')) $('expand').click();
  if ((e.ctrlKey || e.metaKey) && e.key.toLowerCase() === 'z' && !$('workbench').hidden) {
    e.preventDefault();
    $(e.shiftKey ? 'redo' : 'undo').click();
  }
});
$('theme').onclick = () => {
  const dark = document.body.classList.toggle('dark');
  $('theme').innerHTML = icon(dark ? 'sun' : 'moon');
  $('theme').title = dark ? 'Tema chiaro' : 'Tema scuro';
  $('theme').setAttribute('aria-label',$('theme').title);
};

function readSaved() {
  const values = JSON.parse(localStorage.getItem(key) ?? '[]');
  if (!Array.isArray(values) || values.length > 30) throw new Error();
  return values.map(validate);
}
function store(values) {
  localStorage.setItem(key,JSON.stringify(values));
}
$('save').onclick = () => {
  try {
    const saved = readSaved();
    if (saved.length >= 30) return announce('Archivio pieno. Rimuovi un gatto o esporta il JSON.');
    store([...saved,state.cat]);
    announce(`Gatto ${saved.length+1} salvato in questo browser.`);
  } catch {
    announce('Salvataggio locale non disponibile. Esporta il JSON.');
  }
};
function load(cat) {
  setCat(cat,presets.findIndex(p => p.body === cat.body));
  dialog.close();
  view(false);
}
function library() {
  let saved;
  try { saved = readSaved(); }
  catch { announce('Archivio non disponibile o formato incompatibile. Dati invariati.'); return; }
  const lines = saved.map((cat,i) => `<div class="row entry">
    <button data-load="${i}">${portrait(cat,'saved'+i,52)}Gatto ${i+1} · ${names[cat.body]}</button>
    <button data-remove="${i}" title="Elimina gatto ${i+1}">${icon('trash')}</button></div>`);
  modal('Gatti salvati', lines.reverse().join('') +
    '<p>Solo configurazioni sintetiche, in questo browser. Usa Salva per aggiungere una copia.</p>');
  $('content').querySelectorAll('[data-load]').forEach(el => {
    el.onclick = () => load(saved[el.dataset.load]);
  });
  $('content').querySelectorAll('[data-remove]').forEach(el => {
    el.onclick = () => confirmChange('Eliminare questa copia dal browser?', () => {
      try {
        store(saved.filter((_,i) => i !== Number(el.dataset.remove)));
        library();
        if ($('workbench').hidden) compare();
      } catch { announce('Eliminazione non riuscita.'); }
    });
  });
}
$('library').onclick = library;
function download(text, type, extension) {
  const a = document.createElement('a');
  a.href = URL.createObjectURL(new Blob([text], {type}));
  a.download = 'quokka-'+state.cat.body+'.'+extension;
  a.click();
  setTimeout(() => URL.revokeObjectURL(a.href),1000);
}
$('vector').onclick = () => download(render(state.cat, 'quokka'), 'image/svg+xml', 'svg');
$('files').onclick = () => {
  modal('Configurazione JSON', `
    <p>Esporta la bozza dell’editor oppure importa un singolo gatto dal catalogo cat.1.</p>
    <button class="primary" id="download">${icon('download')}Esporta JSON</button>
    <label class="outline">Importa da file<input id="file" type="file" accept=".json,application/json"></label>
    <textarea id="json" aria-label="Configurazione JSON" maxlength="16384" spellcheck="false"></textarea>
    <button class="outline" id="apply">Applica JSON</button>`);
  const json = JSON.stringify(validate(state.cat),null,2);
  $('json').value = json;
  $('download').onclick = () => download(json, 'application/json', 'json');
  $('apply').onclick = () => {
    try { load(validate(JSON.parse($('json').value))); }
    catch (err) {
      $('error').textContent = err instanceof SyntaxError ? 'Sintassi JSON non valida.' : err.message;
    }
  };
  $('file').onchange = async e => {
    const file = e.target.files[0], area = $('json');
    if (!file) return;
    if (file.size > 16384) { $('error').textContent = 'File troppo grande (massimo 16 KiB).'; return; }
    try {
      area.value = await file.text();
      if (area.isConnected) $('apply').click();
    } catch { if (area.isConnected) $('error').textContent = 'File illeggibile.'; }
  };
};

const slots = [0,1,2];
function compare() {
  let saved = [];
  try { saved = readSaved(); } catch { announce('Archivio locale non disponibile.'); }
  const options = [...presets,state.cat,...saved];
  const labels = [...presets.map(c => names[c.body]),'Bozza editor',...saved.map((_,i) => 'Gatto '+(i+1))];
  $('board').innerHTML = slots.map((slot,i) => {
    const index = options[slot] ? slot : i;
    const cat = structuredClone(options[index]);
    if ($('uniform').checked) {
      cat.coat = {base:'ink',bib:'none',blaze:'none',marks:[]};
      Object.assign(cat.tail,{tone:'ink',tip:'solid'});
    }
    const picker = labels.map((label,j) =>
      `<option value="${j}" ${index === j ? 'selected' : ''}>${label}</option>`).join('');
    const sizes = [30.6,36,40,48,52,72,112].map((size,j) =>
      `<div>${portrait(cat,'ring'+i+'-'+j,size)}<small>${size.toLocaleString('it')}</small></div>`).join('');
    return `<article><select aria-label="Gatto ${i+1}" data-slot="${i}" ${$('hide').checked ? 'hidden' : ''}>${picker}</select>
      <div class="study">${render(cat,'study'+i)}</div><div class="sizes">${sizes}</div></article>`;
  }).join('');
}
$('board').onchange = e => { slots[e.target.dataset.slot] = Number(e.target.value); compare(); };
$('uniform').onchange = $('hide').onchange = compare;
function view(comparing) {
  $('edit').ariaPressed = String(!comparing);
  $('compare').ariaPressed = String(comparing);
  $('workbench').hidden = comparing;
  $('comparison').hidden = !comparing;
  $('save').hidden = comparing;
  if (comparing) compare();
  else $('board').replaceChildren();
}
$('edit').onclick = () => view(false);
$('compare').onclick = () => view(true);
refresh();
