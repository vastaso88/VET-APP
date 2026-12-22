export const standard = {height: 100, width: 100, head: 100};
export const sides = ['right', 'left'];
export const shapes = ['eye_patch', 'half_muzzle', 'flank_oval', 'sock'];
export const markKey = mark => mark.shape + ':' + mark.side;
export const clamp = (n, min, max) => Math.min(max, Math.max(min, n));

// Only the closed subset used by the local cat.1 schema. Rebuild in schema
// order so untrusted keys never travel into state, storage or templates.
function readField(value, schema, field) {
  function fail(reason) { throw new Error(field + ' · ' + reason); }
  if ('const' in schema) {
    if (value !== schema.const) fail('Versione o specie non supportata');
  } else if (schema.enum) {
    if (!schema.enum.includes(value)) fail('Scelta sconosciuta');
  } else if (schema.type === 'object') {
    if (!value || Array.isArray(value) || typeof value !== 'object') fail('Oggetto atteso');
    const out = {};
    for (const [k, child] of Object.entries(schema.properties)) {
      if (!Object.hasOwn(value, k)) fail('Manca ' + k);
      out[k] = readField(value[k], child, field + '.' + k);
    }
    if (Object.keys(value).length !== Object.keys(out).length) fail('Proprietà estranee');
    return out;
  } else if (schema.type === 'array') {
    if (!Array.isArray(value) || value.length > schema.maxItems) fail('Elenco non valido');
    const items = value.map((v, i) => readField(v, schema.items, field + '[' + i + ']'));
    if (schema.uniqueItems && new Set(items.map(item => JSON.stringify(item))).size !== items.length)
      fail('Segno ripetuto');
    return items;
  } else if (schema.type === 'integer') {
    if (!Number.isInteger(value) || value < schema.minimum || value > schema.maximum)
      fail('Intero tra ' + schema.minimum + ' e ' + schema.maximum);
  } else if (schema.type !== 'boolean' || typeof value !== 'boolean') fail('Valore non valido');
  return value;
}

export function resolve(value, schema) {
  let definition = schema;
  if (value?.schemaVersion === 2) {
    const percent = {type: 'integer', minimum: 90, maximum: 110};
    const proportions = {type: 'object', properties: {height: percent, width: percent, head: percent}};
    definition = {...schema, properties: {...schema.properties, schemaVersion: {const: 2}, proportions}};
  }
  const spec = readField(value, definition, 'Avatar');
  const {marks, bib} = spec.coat;
  if (new Set(marks.map(markKey)).size !== marks.length)
    throw new Error('Composizione · Segno già presente su questo lato');
  if (spec.fur === 'short' && (bib === 'ruff' || spec.head === 'tufted'))
    throw new Error('Composizione · Gorgiera e guance a ciuffi richiedono il pelo lungo');
  marks.sort((a, b) => markKey(a) < markKey(b) ? -1 : 1);
  return spec;
}

export function resize(spec, key, value) {
  spec.proportions = {...standard, ...spec.proportions, [key]: value};
  spec.schemaVersion = 2;
  if (Object.values(spec.proportions).every(v => v === 100)) {
    delete spec.proportions;
    spec.schemaVersion = 1;
  }
}

export function randomCat(presets, random = Math.random) {
  const pick = list => list[Math.floor(random() * list.length)];
  const cat = structuredClone(pick(presets));
  cat.body = pick(presets).body;
  cat.fur = pick(['long', 'short']);
  cat.head = pick(cat.fur === 'long' ? ['round', 'tufted', 'wedge'] : ['round', 'wedge']);
  cat.coat.bib = pick(cat.fur === 'long' ? ['ruff', 'slim', 'none'] : ['slim', 'none']);
  cat.coat.base = pick(['paper', 'ink']);
  cat.coat.blaze = pick(['none', 'thin', 'wide']);
  cat.coat.marks = [];
  for (const side of sides) {
    cat.eyes[side] = pick(['sage', 'deep_sage']);
    cat.ears[side] = {shape: pick(['round', 'high', 'short']), notch: random() < .15};
    for (const shape of shapes) {
      if (random() < .3) cat.coat.marks.push({shape, side, x: pick([-6,0,6]), y: 0, scale: pick([90,100,110])});
    }
  }
  cat.tail = structuredClone(pick(presets).tail);
  return cat;
}
