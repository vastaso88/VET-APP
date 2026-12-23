import {standard, sides, shapes, markKey, dogParts, smallParts, isSmall} from '#lab/spec';
import {tails, heads} from '#lab/geometry';
import * as dogArt from '#lab/dog';
import {furColor, markColor} from '#lab/materials';
import {icon} from '#lab/icons';

export const names = {
  rabbit:'Coniglio', rodent:'Roditore', dwarf:'Nano', lop:'Ariete', lion:'Testa di leone',
  hamster:'Criceto', cavy:'Cavia', mouse:'Topo', button:'Corto', full:'Pieno', mane:'Criniera',
  pouch:'Guance piene', fine:'Affusolato', spoon:'Corte', lance:'Lunghe', pendant:'Pendenti',
  cup:'A coppa', petal:'Ripiegate', disc:'Tonde',
  dog:'Cane', cat:'Gatto',
  athletic: 'Atletico', low: 'Compatto', powerful: 'Massiccio',
  tapered: 'Allungato', broad: 'Largo', shepherd: 'A cuneo',
  drop: 'Pendulo', upright: 'Eretto', folded: 'Piegato',
  saber: 'A sciabola', curl: 'Arricciata', feather: 'Frangiata',
  slender: 'Slanciato', compact: 'Compatto', stocky: 'Robusto',
  short: 'Corto', long: 'Lungo', wedge: 'Affilato', round: 'Rotondo', tufted: 'A ciuffi',
  high: 'Alte', ink: 'Petrolio', paper: 'Carta', none: 'Assente', slim: 'Sottile',
  curved: 'Curva', plume: 'A piuma', solid: 'Unita', contrast: 'A contrasto',
  sage: 'Salvia', deep_sage: 'Salvia scuro', ruff: 'Gorgiera', thin: 'Sottile', wide: 'Larga',
  eye_patch: 'Occhio', half_muzzle: 'Guancia', flank_oval: 'Fianco', sock: 'Calzino',
  right: 'Destra', left: 'Sinistra'};
const silhouettes = {
  slender: 'M30 7L36 12H44L50 7V17Q50 22 47 24C47 39 57 42 57 54Q57 61 51 61H29Q23 61 23 54C23 42 33 39 33 24Q30 22 30 17Z',
  compact: 'M26 14L34 18H46L54 14V25Q54 30 50 32Q61 41 61 52Q61 61 52 61H28Q19 61 19 52Q19 41 30 32Q26 30 26 25Z',
  stocky: 'M24 10L32 14H48L56 10L57 23L61 29L54 28L58 34Q66 39 66 52Q66 61 55 61H25Q14 61 14 52Q14 39 22 34L26 28L19 29L23 23Z'
};
const dogSilhouettes = {
  athletic: 'M40 5 Q28 5 23 19 Q22 28 29 24 L33 19 C23 37 29 37 23 50 Q21 60 28 62 H52 Q59 60 57 50 C51 37 57 37 47 19 L51 24 Q58 28 57 19 Q52 5 40 5Z',
  low: 'M23 15L33 20H47L57 15Q60 22 55 27L52 35Q63 43 63 54Q64 62 55 62H25Q16 62 17 54Q17 43 28 35L25 27Q20 22 23 15Z',
  powerful: 'M40 9L54 6L62 15L55 26L61 33L58 32Q68 48 65 61H15Q12 48 22 32L19 33L25 26L18 15L26 6Z'
};
function sample(field, key) {
  function art(view, d) {
    return `<svg class="sample" aria-hidden="true" viewBox="${view}"><path fill="currentColor" d="${d}"/></svg>`;
  }
  if (field === 'body' && (silhouettes[key] || dogSilhouettes[key])) return art('0 0 80 68', silhouettes[key] ?? dogSilhouettes[key]);
  if (field === 'tail.shape') return art('-15 -175 220 225', (tails[key] ?? dogArt.tails[key]).path);
  if (field === 'head' && (heads[key] || dogArt.heads[key])) return art('-122 -95 244 190', heads[key] ?? dogArt.heads[key]);
  if (field === 'fur') return icon(key);
  if (['paper', 'ink', 'sage', 'deep_sage'].includes(key)) return `<i class="${key}"></i>`;
  return '';
}
function choice(title, field, keys, selected, labels = {}) {
  const visual = ['body','tail.shape','head'].includes(field) && !!sample(field,keys[0]);
  const items = keys.map(key =>
    `<button data-field="${field}" data-key="${key}" aria-pressed="${selected === key}">
      ${sample(field,key)}${labels[key] ?? names[key]}</button>`).join('');
  return `<fieldset><legend>${title}</legend><div class="choices ${visual ? 'visual' : ''}">${items}</div></fieldset>`;
}
const swatches = {
  ink:'Petrolio', paper:'Carta', '#29282b':'Nero', '#767c82':'Cenere', '#b5ada4':'Tortora',
  '#593b31':'Cacao', '#926149':'Castagna', '#c56e37':'Fulvo', '#dba569':'Miele', '#f3d9b2':'Crema'
};

function palette(title,field,tone,actual=furColor(tone)) {
  const sample=Object.keys(swatches).find(key=>key===tone.toLowerCase());
  const label=sample ? swatches[sample] : tone==='auto' ? 'Automatico' : tone.toUpperCase();
  const buttons=Object.entries(swatches).map(([key,name])=>
    `<button title="${name}" aria-label="${name}" data-field="${field}" data-key="${key}"
      aria-pressed="${key===sample}"><i style="background:${furColor(key)}"></i></button>`).join('');
  const auto=field==='coat.accent' ?
    `<button data-field="${field}" data-key="auto" aria-pressed="${tone==='auto'}">Automatico</button>` : '';
  return `<fieldset class="palette"><legend>${title}</legend><small>${label}</small>
    <div class="tones">${buttons}</div>
    <div class="picker">${auto}<label><input type="color" data-color="${field}" value="${actual}"
      aria-label="${title} personalizzato">Personalizza</label></div></fieldset>`;
}

function slider(label, id, n, min = 90, max = 110, suffix = '%') {
  return `<label class="slider">${label}
    <input type="range" min="${min}" max="${max}" value="${n}" data-range="${id}" aria-label="${label}">
    <span>${n}${suffix}</span></label>`;
}
function sidePicker(side, animal) {
  return choice('Lato anatomico del ' + animal, 'side', sides, side) +
    `<p>La sua destra è a sinistra sullo schermo.</p>`;
}

export function controls(pet, tab, side, selected) {
  const {coat, tail, species} = pet;
  const dog = species === 'dog';
  const parts=isSmall(species) ? smallParts[species] : dog ? dogParts : null;
  const animal = names[species].toLowerCase();
  if (tab === 'body') {
    const {height, width, head} = pet.proportions ?? standard;
    const build=choice(species==='rodent'?'Tipo di roditore':'Corporatura','body',parts?.bodies ?? Object.keys(silhouettes),pet.body);
    return build +
      choice('Pelo', 'fur', ['short','long'], pet.fur) +
      `<fieldset><legend>Proporzioni</legend><button data-action="defaults" title="Ripristina proporzioni">${icon('reset')}</button>
      ${slider('Altezza','height',height)}${slider('Larghezza','width',width)}${slider('Testa','head',head)}</fieldset>` +
      (isSmall(species) ? '' : choice('Forma della coda', 'tail.shape', dog ? dogParts.tails : Object.keys(tails), tail.shape));
  }
  if (tab === 'face') {
    return choice('Forma del muso', 'head', parts?.heads ?? Object.keys(heads), pet.head) +
      sidePicker(side, animal) +
      choice('Orecchio', 'ears.'+side+'.shape', parts?.ears ?? ['high','round','short'], pet.ears[side].shape,
        {high:'Alto', round:'Arrotondato'}) +
      `<label><input type="checkbox" id="notch" ${pet.ears[side].notch ? 'checked' : ''}> Tacca sul bordo</label>` +
      (parts ? palette('Colore dell’orecchio', 'ears.'+side+'.tone', pet.ears[side].tone) : '') +
      choice('Iride', 'eyes.'+side, ['sage','deep_sage'], pet.eyes[side]) +
      '<button class="outline" data-action="both">Applica a entrambi i lati…</button>';
  }
  if (tab === 'coat') {
    return palette('Colore di base', 'coat.base', coat.base) +
      palette('Macchie, petto e lista', 'coat.accent', coat.accent ?? 'auto', markColor(coat)) +
      choice('Petto', 'coat.bib', ['none','slim','ruff'], coat.bib) +
      choice('Lista frontale', 'coat.blaze', ['none','thin','wide'], coat.blaze) +
      (tail.shape==='absent' ? '' : palette('Colore della coda', 'tail.tone', tail.tone) +
      choice('Punta della coda', 'tail.tip', ['solid','contrast'], tail.tip));
  }
  const mark = coat.marks.find(m => markKey(m) === selected);
  const list = coat.marks.map(m =>
    `<button aria-pressed="${m === mark}" data-mark-key="${markKey(m)}">${names[m.shape]} · ${names[m.side]}</button>`).join('');
  return `<div class="row"><strong>Macchie (${coat.marks.length}/8)</strong>
    <button class="outline" data-action="add" ${coat.marks.length === 8 ? 'disabled' : ''}>${icon('plus')}Aggiungi</button></div>
    <div class="chips">${list}</div>` +
    (mark ? sidePicker(mark.side, animal) +
      `<fieldset><legend>Posizione</legend>
      ${slider('Orizzontale','x',mark.x,-10,10)}${slider('Verticale','y',mark.y,-10,10)}
      ${slider('Dimensione','scale',mark.scale,80,120)}</fieldset>
      <p>Trascina la macchia sulla figura o usa i cursori con le frecce della tastiera.
      ${['sock','flank_oval'].includes(mark.shape) ? 'Visibile solo a figura intera.' : ''}</p>
      <div class="row"><button class="outline" data-action="center">Centra</button>
      <button data-action="remove">${icon('trash')}Rimuovi</button></div>` :
      '<p>Aggiungi una macchia su un occhio, una guancia, un fianco o una zampa.</p>');
}

export function availableMarks(pet) {
  return `<p>La destra del ${names[pet.species].toLowerCase()} è a sinistra sullo schermo.</p>` + shapes.map(shape =>
    `<fieldset><legend>${names[shape]}</legend><div class="choices">` + sides.map(side => {
      const used = pet.coat.marks.some(m => m.shape === shape && m.side === side);
      return `<button data-new="${shape}:${side}" ${used ? 'disabled' : ''}>${names[side]} ${used ? '✓' : ''}</button>`;
    }).join('') + '</div></fieldset>').join('');
}
