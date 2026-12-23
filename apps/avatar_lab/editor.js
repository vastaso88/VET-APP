import {createPlayer} from '#lab/player';
import {resolve, dogSchema, smallSchema, isSmall, smallTails, clamp, randomPet, markKey, resize, setTone} from '#lab/spec';
import {render} from '#lab/render';
import {controls, names, availableMarks} from '#lab/controls';
import {icon} from '#lab/icons';

const $ = id => document.getElementById(id);
const {cats, dogs, rabbits, rodents, schema} = JSON.parse($('catalog').textContent);
const schemas = new Map([['cat',schema],['dog',dogSchema(schema)],
  ['rabbit',smallSchema(schema,'rabbit')],['rodent',smallSchema(schema,'rodent')]]);
const validate = spec => resolve(spec, schemas.get(spec?.species) ?? schema);

function workspace(recipes) {
  const presets = recipes.map(validate);
  return {presets, state:{pet:presets[0], base:0}, historyBack:[], historyForward:[], slots:[0,1,2]};
}
const sessions = {cat:workspace(cats), dog:workspace(dogs), rabbit:workspace(rabbits), rodent:workspace(rodents)};
let session;
let tab = 'body', side = 'right', selected, zoom = 100;
let transaction, drag, toastTimer, pan;
let offset = {x: 0, y: 0};
const dialog = $('dialog');
const key = 'quokka.avatarLab.synthetic.1';

for (const el of document.querySelectorAll('[data-icon]')) {
  el.insertAdjacentHTML('afterbegin', icon(el.dataset.icon));
  if (el.title) el.setAttribute('aria-label', el.title);
}

const player = createPlayer();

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

function description(pet) {
  return `${names[pet.body]}, pelo ${names[pet.fur].toLowerCase()}, mantello ${(names[pet.coat.base] ?? pet.coat.base).toLowerCase()}`;
}
function portrait(pet, id, size) {
  return `<span class="ring" style="--diameter:${size}px">${render(pet,id,{portrait:true,size})}</span>`;
}
function switchSpecies(species) {
  if (transaction || session === sessions[species]) return;
  session = sessions[species];
  selected = null;
  magnify(100);
  for (const el of document.querySelectorAll('[data-species]'))
    el.ariaPressed = String(el.dataset.species === species);
  $('presets').innerHTML = session.presets.map((pet,i) =>
    `<button data-base="${i}">${portrait(pet,'preset'+i,72)}
    <span>${names[pet.body]}<small>Pelo ${names[pet.fur].toLowerCase()}</small></span>${icon('check')}</button>`).join('');
  const [body, face] = $('tabs').children;
  body.innerHTML = icon(species) + 'Corpo';
  face.innerHTML = icon(species === 'cat' ? 'face' : species+'Face') + 'Muso';
  refresh();
  if ($('workbench').hidden) compare();
}
for (const el of document.querySelectorAll('[data-species]'))
  el.onclick = () => switchSpecies(el.dataset.species);

function draw() {
  const {pet} = session.state;
  $('figure').setAttribute('aria-label', description(pet));
  $('figure').innerHTML = render(pet,'main',{guides:$('guides').ariaPressed === 'true'});
  if (!$('workbench').hidden) player.mount($('figure'),[pet]);
  $('portrait').innerHTML = portrait(pet,'inset',112);
  if (tab === 'marks') {
    for (const el of $('figure').querySelectorAll('[data-mark]')) {
      el.classList.toggle('selected',el.dataset.mark === selected);
    }
  }
  $('undo').disabled = !session.historyBack.length;
  $('redo').disabled = !session.historyForward.length;
}
function refresh() {
  const {pet, base} = session.state;
  if (!pet.coat.marks.some(m => markKey(m) === selected))
    selected = pet.coat.marks.length ? markKey(pet.coat.marks[0]) : null;
  for (const el of $('presets').children) el.ariaPressed = String(Number(el.dataset.base) === base);
  for (const el of $('tabs').children) el.ariaPressed = String(el.dataset.tab === tab);
  const focus = document.activeElement;
  const focusIndex = [...$('fields').querySelectorAll('button,input')].indexOf(focus);
  $('fields').innerHTML = tab === 'rig' ? player.fields() : controls(pet, tab, side, selected);
  if (focusIndex >= 0) $('fields').querySelectorAll('button,input')[focusIndex]?.focus({preventScroll:true});
  draw();
}
function record(previous) {
  if (JSON.stringify(previous) !== JSON.stringify(session.state)) {
    session.historyBack.push(previous);
    if (session.historyBack.length > 100) session.historyBack.shift();
    session.historyForward.length = 0;
  }
}
function setPet(pet, base = session.state.base) {
  const previous = session.state;
  session.state = {pet: validate(pet), base};
  record(previous);
  refresh();
}
function change(edit) {
  const pet = structuredClone(session.state.pet);
  edit(pet);
  setPet(pet);
}
function travel(from, to) {
  if (!from.length || transaction) return;
  to.push(session.state);
  session.state = from.pop();
  refresh();
}
$('undo').onclick = () => travel(session.historyBack, session.historyForward);
$('redo').onclick = () => travel(session.historyForward, session.historyBack);
$('reset').onclick = () => setPet(session.presets[session.state.base], session.state.base);
$('random').onclick = () => setPet(randomPet(session.presets));
$('presets').onclick = e => {
  const button = e.target.closest('button');
  if (button) {
    const i = Number(button.dataset.base);
    setPet(session.presets[i],i);
  }
};
$('tabs').onclick = e => {
  const button = e.target.closest('button');
  if (button) { tab = button.dataset.tab; refresh(); }
};
const chosen = (pet, id = selected) => pet.coat.marks.find(m => markKey(m) === id);

function selectField(field, value) {
  if (field==='coat.base' || field==='coat.accent' || field.endsWith('.tone')) {
    change(pet=>setTone(pet,field,value));
    return;
  }
  if (field === 'side') {
    if (tab === 'marks') {
      const current = chosen(session.state.pet);
      const next = markKey({...current,side:value});
      if (next !== selected && chosen(session.state.pet,next)) {
        announce('Questo segno è già presente sul lato scelto.');
        return;
      }
      const old = selected;
      selected = next;
      change(pet => { chosen(pet,old).side = value; });
    } else { side = value; refresh(); }
    return;
  }
  const pet = structuredClone(session.state.pet);
  const keys = field.split('.');
  const last = keys.pop();
  keys.reduce((obj,k) => obj[k],pet)[last] = value;
  if (field==='body' && isSmall(pet.species)) {
    const model=session.presets.find(item=>item.body===value);
    if (value===session.state.pet.body) return;
    pet.tail.shape=smallTails[value];
    if (pet.species==='rodent') {
      pet.head=model.head;
      pet.tail.tone=model.tail.tone;
      for(const side of ['left','right']) pet.ears[side].shape=model.ears[side].shape;
    }
  }
  if (pet.fur === 'short' && (['tufted','mane'].includes(pet.head) || pet.coat.bib === 'ruff')) {
    if (field === 'fur') {
      if (pet.head === 'mane') pet.head='full';
      if (pet.head === 'tufted') pet.head = 'round';
      if (pet.coat.bib === 'ruff') pet.coat.bib = 'slim';
      const notice = isSmall(pet.species) ? 'Con il pelo corto verranno rimossi la criniera o il collare di pelo, se presenti.' :
        pet.species === 'dog' ? 'Con il pelo corto la gorgiera diventerà un petto sottile.' :
        'Il pelo corto sostituirà i ciuffi con un muso rotondo e la gorgiera con un petto sottile, se presenti.';
      confirmChange(notice, () => setPet(pet));
    } else {
      pet.fur = 'long';
      confirmChange('Questa variante richiede il pelo lungo. Vuoi applicarlo?', () => setPet(pet));
    }
  } else setPet(pet);
}

$('fields').onclick = e => {
  const button = e.target.closest('button');
  if (!button) return;
  const data = button.dataset;
  if (data.mood) { player.setMood(Number(data.mood)); refresh(); }
  if (data.pose) player.showPose(data.pose);
  if (data.field) selectField(data.field,data.key);
  if (data.markKey) { selected = data.markKey; refresh(); }
  switch (data.action) {
    case 'call': player.call(); break;
    case 'restore': player.setOption('restore'); refresh(); break;
    case 'defaults': change(pet => { for (const k of ['height','width','head']) resize(pet,k,100); }); break;
    case 'add': modal('Aggiungi macchia',availableMarks(session.state.pet)); break;
    case 'remove': change(pet => { pet.coat.marks = pet.coat.marks.filter(m => markKey(m) !== selected); }); break;
    case 'center': change(pet => Object.assign(chosen(pet), {x:0,y:0})); break;
    case 'both': {
      const other = side === 'right' ? 'left' : 'right';
      const pet = structuredClone(session.state.pet);
      pet.eyes[other] = pet.eyes[side];
      pet.ears[other] = {...pet.ears[side]};
      confirmChange(`Copia orecchio e iride sulla parte ${names[other].toLowerCase()} del ${names[pet.species].toLowerCase()}?`,
        () => setPet(pet), `<div class="pair">${portrait(session.state.pet,'before',112)} → ${portrait(pet,'after',112)}</div>`);
    }
  }
};
$('content').onclick = e => {
  const id = e.target.closest('button')?.dataset.new;
  if (!id) return;
  const [shape, side] = id.split(':');
  selected = id;
  change(pet => pet.coat.marks.push({shape,side,x:0,y:0,scale:100}));
  dialog.close();
};

// Keep one immutable baseline per continuous gesture, including pointer capture.
function begin() {
  transaction = session.state;
  session.state = structuredClone(session.state);
}
function end(cancel = false) {
  if (!transaction) return;
  if (cancel) session.state = transaction;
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
  if (tab === 'marks') chosen(session.state.pet)[prop] = n;
  else resize(session.state.pet,prop,n);
  updateSlider(input,n);
  draw();
};
$('fields').onchange = e => {
  if (e.target.dataset.color) selectField(e.target.dataset.color,e.target.value);
  else if (e.target.dataset.inspect) player.setOption(e.target.dataset.inspect,e.target.checked);
  else if (e.target.id === 'notch') change(pet => { pet.ears[side].notch = e.target.checked; });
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
  player.pause();
  const inverse = mark.parentElement.getScreenCTM().inverse();
  // Paw marks are authored in a reflected parent, with x positive screen-right.
  // A head rotating past 90° still has a positive determinant.
  const mirror = inverse.a*inverse.d-inverse.b*inverse.c < 0 ? -1 : 1;
  drag = {id:e.pointerId, x:e.clientX, y:e.clientY, inverse,
    dx:Number(mark.dataset.width)*mirror/100, dy:Number(mark.dataset.height)/100};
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
  const previous = chosen(transaction.pet), current = chosen(session.state.pet);
  const delta = new DOMPoint(e.clientX-drag.x,e.clientY-drag.y,0,0).matrixTransform(drag.inverse);
  for (const axis of ['x','y']) {
    current[axis] = clamp(previous[axis] + Math.round(delta[axis] / drag['d'+axis]),-10,10);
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
  if (full) $('stage').append($('player'));
  else $('stage').after($('player'));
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
    if (saved.length >= 30) return announce('Archivio pieno. Rimuovi un avatar o esporta il JSON.');
    store([...saved,session.state.pet]);
    announce(`${names[session.state.pet.species]} ${saved.length+1} salvato in questo browser.`);
  } catch {
    announce('Salvataggio locale non disponibile. Esporta il JSON.');
  }
};
function load(pet) {
  switchSpecies(pet.species);
  setPet(pet,session.presets.findIndex(p => p.body === pet.body));
  dialog.close();
  view(false);
}
function library() {
  let saved;
  try { saved = readSaved(); }
  catch { announce('Archivio non disponibile o formato incompatibile. Dati invariati.'); return; }
  const lines = saved.map((pet,i) => `<div class="row entry">
    <button data-load="${i}">${portrait(pet,'saved'+i,52)}${names[pet.species]} ${i+1} · ${names[pet.body]}</button>
    <button data-remove="${i}" title="Elimina avatar ${i+1}">${icon('trash')}</button></div>`);
  modal('Avatar salvati', lines.reverse().join('') +
    '<p>Solo configurazioni sintetiche, in questo browser. Usa Salva per aggiungere una copia.</p>');
  $('content').querySelectorAll('[data-load]').forEach(el => {
    el.onclick = () => load(saved[el.dataset.load]);
  });
  $('content').querySelectorAll('[data-remove]').forEach(el => {
    el.onclick = () => confirmChange('Eliminare questa copia dal browser?', () => {
      try {
        store(saved.filter((_,i) => i !== Number(el.dataset.remove)));
        for (const draft of Object.values(sessions)) draft.slots = [0,1,2];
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
  a.download = 'quokka-'+session.state.pet.body+'.'+extension;
  a.click();
  setTimeout(() => URL.revokeObjectURL(a.href),1000);
}
$('vector').onclick = () => download(render(session.state.pet, 'quokka'), 'image/svg+xml', 'svg');
$('files').onclick = () => {
  modal('Configurazione JSON', `
    <p>Esporta la bozza dell’editor oppure importa un cane, un gatto, un coniglio o un roditore.</p>
    <button class="primary" id="download">${icon('download')}Esporta JSON</button>
    <label class="outline">Importa da file<input id="file" type="file" accept=".json,application/json"></label>
    <textarea id="json" aria-label="Configurazione JSON" maxlength="16384" spellcheck="false"></textarea>
    <button class="outline" id="apply">Applica JSON</button>`);
  const json = JSON.stringify(validate(session.state.pet),null,2);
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

function compare() {
  let saved = [];
  try { saved = readSaved(); } catch { announce('Archivio locale non disponibile.'); }
  const groups = [session,...Object.values(sessions).filter(group=>group!==session)];
  const builtins = groups.flatMap(group=>[...group.presets,group.state.pet]);
  const options = [...builtins,...saved];
  const labels = options.map((item, i) => {
    const species = names[item.species];
    if (i<builtins.length && i%(session.presets.length+1)===session.presets.length) return 'Bozza · ' + species;
    if (i >= builtins.length) return species + ' ' + (i-builtins.length+1);
    return species + ' · ' + names[item.body];
  });
  const displayed = [];
  $('board').innerHTML = session.slots.map((slot,i) => {
    const index = options[slot] ? slot : i;
    const pet = structuredClone(options[index]);
    if ($('uniform').checked) {
      pet.coat = {base:'ink',bib:'none',blaze:'none',marks:[]};
      if (pet.species !== 'cat') pet.ears.left.tone = pet.ears.right.tone = 'ink';
      Object.assign(pet.tail,{tone:'ink',tip:'solid'});
    }
    displayed.push(pet);
    const picker = labels.map((label,j) =>
      `<option value="${j}" ${index === j ? 'selected' : ''}>${label}</option>`).join('');
    const sizes = [30.6,36,40,48,52,72,112].map((size,j) =>
      `<div>${portrait(pet,'ring'+i+'-'+j,size)}<small>${size.toLocaleString('it')}</small></div>`).join('');
    return `<article><select aria-label="Avatar ${i+1}" data-slot="${i}" ${$('hide').checked ? 'hidden' : ''}>${picker}</select>
      <div class="study">${render(pet,'study'+i)}</div><div class="sizes">${sizes}</div></article>`;
  }).join('');
  player.mount($('board'),displayed);
}
$('board').onchange = e => { session.slots[e.target.dataset.slot] = Number(e.target.value); compare(); };
$('uniform').onchange = $('hide').onchange = compare;
function view(comparing) {
  $('edit').ariaPressed = String(!comparing);
  $('compare').ariaPressed = String(comparing);
  $('workbench').hidden = comparing;
  $('comparison').hidden = !comparing;
  $('save').hidden = comparing;
  if (comparing) {
    $('board').before($('player'));
    compare();
  } else {
    $('board').replaceChildren();
    $('stage').after($('player'));
    draw();
  }
}
$('edit').onclick = () => view(false);
$('compare').onclick = () => view(true);
const initial=location.hash.slice(1) || document.body.dataset.initial;
switchSpecies(schemas.has(initial) ? initial : 'dog');
