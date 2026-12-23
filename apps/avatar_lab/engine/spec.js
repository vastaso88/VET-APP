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
  } else if (schema.type === 'string' && schema.pattern) {
    if (typeof value !== 'string' || !new RegExp(schema.pattern).test(value)) fail('Colore non valido');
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

function proportionSchema(source,version) {
  const percent = {type:'integer', minimum:90, maximum:110};
  const proportions = {type:'object', additionalProperties:false, required:Object.keys(standard),
    properties:{height:percent,width:percent,head:percent}};
  return {...source, required:[...source.required,'proportions'],
    properties:{...source.properties, schemaVersion:{const:version}, proportions}};
}

export function colorSchema(source) {
  const schema=proportionSchema(structuredClone(source),3);
  const {species,coat,ears,tail}=schema.properties;
  schema.title='Quokka · Avatar v3 · '+species.const;
  const tone={type:'string',pattern:'^(ink|paper|#[0-9a-fA-F]{6})$'};
  coat.properties.base=tail.properties.tone=tone;
  if (species.const!=='cat') for (const side of sides) ears.properties[side].properties.tone=tone;
  coat.required.push('accent');
  coat.properties.accent={type:'string',pattern:'^(auto|ink|paper|#[0-9a-fA-F]{6})$'};
  return schema;
}

export const smallParts = {
  rabbit:{bodies:['dwarf','lop','lion'],heads:['button','full','mane'],ears:['spoon','lance','pendant']},
  rodent:{bodies:['hamster','cavy','mouse'],heads:['pouch','fine'],ears:['cup','petal','disc']}
};
export const smallTails = {dwarf:'cotton',lop:'cotton',lion:'cotton',hamster:'nub',cavy:'absent',mouse:'thread'};
export const isSmall = species => Object.hasOwn(smallParts,species);

export function smallSchema(source,species) {
  const schema=dogSchema(source);
  const fields=schema.properties, catalog=smallParts[species];
  fields.species.const=species;
  fields.catalogVersion.const=species+'.1';
  fields.body.enum=catalog.bodies;
  fields.head.enum=catalog.heads;
  for (const side of sides) fields.ears.properties[side].properties.shape.enum=catalog.ears;
  fields.tail.properties.shape.enum=[...new Set(catalog.bodies.map(body=>smallTails[body]))];
  return colorSchema(schema);
}

export function setTone(pet,field,value) {
  if (value.startsWith('#') || field==='coat.accent') {
    pet.schemaVersion=3;
    pet.proportions ??= {...standard};
    pet.coat.accent ??= 'auto';
  }
  if (field==='coat.base' && pet.schemaVersion===3) {
    // Preserve independently coloured parts. Legacy two-colour recipes keep
    // their original editing behaviour until the first custom colour.
    for (const part of [pet.tail,...Object.values(pet.ears)]) {
      if (part.tone===pet.coat.base) part.tone=value;
    }
  }
  const keys=field.split('.');
  const last=keys.pop();
  keys.reduce((obj,k)=>obj[k],pet)[last]=value;
}

export function resolve(value, schema) {
  let definition = schema;
  if (schema.properties.schemaVersion.const === 3) definition=schema;
  else if (value?.schemaVersion === 2) definition=proportionSchema(schema,2);
  else if (value?.schemaVersion === 3) definition=colorSchema(schema);
  const spec = readField(value, definition, 'Avatar');
  const {marks, bib} = spec.coat;
  if (isSmall(spec.species) && spec.tail.shape!==smallTails[spec.body])
    throw new Error('Composizione · Coda incompatibile con la corporatura');
  if (new Set(marks.map(markKey)).size !== marks.length)
    throw new Error('Composizione · Segno già presente su questo lato');
  if (spec.fur === 'short' && (bib === 'ruff' || ['tufted','mane'].includes(spec.head)))
    throw new Error('Composizione · Gorgiera e guance a ciuffi richiedono il pelo lungo');
  marks.sort((a, b) => markKey(a) < markKey(b) ? -1 : 1);
  return spec;
}

export function resize(spec, key, value) {
  spec.proportions = {...standard, ...spec.proportions, [key]: value};
  if (spec.schemaVersion===3) return;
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
  const small=isSmall(pet.species);
  if (!small) pet.body = pick(presets).body;
  pet.fur = pick(['long', 'short']);
  if (small) {
    const choices=smallParts[pet.species];
    pet.head=pick(choices.heads.filter(h=>h!=='mane' || pet.fur==='long'));
    const shape=pick(choices.ears);
    for(const side of sides) Object.assign(pet.ears[side],{shape,notch:random()<.08});
    setTone(pet,'coat.base',pick(['#b5ada4','#593b31','#dba569','#767c82','#926149','ink','paper']));
    pet.coat.accent='auto';
  } else pet.head = dog ? pick(dogParts.heads) : pick(pet.fur === 'long' ? ['round', 'tufted', 'wedge'] : ['round', 'wedge']);
  pet.coat.bib = pick(pet.fur === 'long' ? ['ruff', 'slim', 'none'] : ['slim', 'none']);
  if (!small) pet.coat.base = pick(['paper', 'ink']);
  pet.coat.blaze = pick(['none', 'thin', 'wide']);
  pet.coat.marks = [];
  const dogEar = dog && pick(dogParts.ears);
  for (const side of sides) {
    pet.eyes[side] = pick(['sage', 'deep_sage']);
    if (!small) pet.ears[side] = dog
      ? {shape: dogEar, notch: random() < .08, tone: pick([pet.coat.base, 'ink'])}
      : {shape: pick(['round', 'high', 'short']), notch: random() < .15};
    for (const shape of shapes) {
      if (random() < .3) pet.coat.marks.push({shape, side, x: pick([-6,0,6]), y: 0, scale: pick([90,100,110])});
    }
  }
  if (!small) pet.tail = structuredClone(pick(presets).tail);
  return pet;
}
