export const standard = {height: 100, width: 100, head: 100};
export const sides = ['right', 'left'];
export const shapes = ['eye_patch', 'half_muzzle', 'flank_oval', 'sock'];
export const markKey = mark => mark.shape + ':' + mark.side;
export const clamp = (n, min, max) => Math.min(max, Math.max(min, n));

// Only the closed subset used by the local avatar schemas. Rebuild in schema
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

// Both catalogs use the same mark and proportion contract. Only replace
// species-specific enums on an independent copy of the bundled v1 schema.
export const dogParts = {
  bodies: ['athletic','low','powerful'],
  heads: ['tapered','broad','shepherd'],
  ears: ['drop','upright','folded'],
  tails: ['saber','curl','feather']
};

export function dogSchema(source) {
  const schema = structuredClone(source);
  const fields = schema.properties;
  schema.title = 'Quokka · Avatar di cane v1';
  fields.species.const = 'dog';
  fields.catalogVersion.const = 'dog.1';
  fields.body.enum = dogParts.bodies;
  fields.head.enum = dogParts.heads;
  fields.tail.properties.shape.enum = dogParts.tails;
  for (const side of sides) {
    const ear = fields.ears.properties[side];
    ear.properties.shape.enum = dogParts.ears;
    ear.properties.tone = fields.coat.properties.base;
    ear.required.push('tone');
  }
  return schema;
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

export function randomPet(presets, random = Math.random) {
  const pick = list => list[Math.floor(random() * list.length)];
  const pet = structuredClone(pick(presets));
  const dog = pet.species === 'dog';
  pet.body = pick(presets).body;
  pet.fur = pick(['long', 'short']);
  pet.head = dog ? pick(dogParts.heads) : pick(pet.fur === 'long' ? ['round', 'tufted', 'wedge'] : ['round', 'wedge']);
  pet.coat.bib = pick(pet.fur === 'long' ? ['ruff', 'slim', 'none'] : ['slim', 'none']);
  pet.coat.base = pick(['paper', 'ink']);
  pet.coat.blaze = pick(['none', 'thin', 'wide']);
  pet.coat.marks = [];
  const dogEar = dog && pick(dogParts.ears);
  for (const side of sides) {
    pet.eyes[side] = pick(['sage', 'deep_sage']);
    pet.ears[side] = dog
      ? {shape: dogEar, notch: random() < .08, tone: pick([pet.coat.base, 'ink'])}
      : {shape: pick(['round', 'high', 'short']), notch: random() < .15};
    for (const shape of shapes) {
      if (random() < .3) pet.coat.marks.push({shape, side, x: pick([-6,0,6]), y: 0, scale: pick([90,100,110])});
    }
  }
  pet.tail = structuredClone(pick(presets).tail);
  return pet;
}
