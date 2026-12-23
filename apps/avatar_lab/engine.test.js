import test from 'node:test';
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import {resolve, dogSchema, randomPet, resize, setTone, sides, shapes, markKey} from '#lab/spec';
import {render} from '#lab/render';
import {sit} from '#lab/anatomy';
import {regions} from '#lab/geometry';

const example = file => JSON.parse(readFileSync(new URL(
  '../../docs/design/avatars/esempi/' + file + '.json', import.meta.url)));
const schema = example('avatar.schema');
const cats = example('gatti');
const validate = spec => resolve(spec, schema);

test('DAT-01 • canonical round trip and stable rendering for the three source recipes', () => {
  assert.equal(cats.length,3);
  for (const cat of cats) {
    const restored = validate(JSON.parse(JSON.stringify(validate(cat))));
    assert.deepEqual(restored,cat);
    for (const portrait of [true,false]) {
      const image = render(cat,'sample',{portrait});
      assert.equal(image,render(restored,'sample',{portrait}));
      const ids = [...image.matchAll(/ id="([^"]+)"/g)].map(m => m[1]);
      assert.equal(ids.length,new Set(ids).size);
      for (const [,ref] of image.matchAll(/url\(#([^)]+)\)/g)) assert.ok(ids.includes(ref));
      assert.doesNotMatch(image,/NaN|undefined|<script|href=/);
    }
  }
});

test('DAT-02 • reject bad types, bounds, catalog, extra keys and identical markings', () => {
  for (const edit of [
    c => { delete c.head; }, c => { c.extra = ''; }, c => { c.catalogVersion = 'cat.2'; },
    c => { c.coat.base = '#123456'; }, c => { c.eyes.left = '<svg/>'; },
    c => { c.ears.left.notch = 1; }, c => { c.ears.left.extra = 'path'; },
    c => { c.coat.marks[0].x = -11; }, c => { c.coat.marks[0].y = .5; },
    c => { c.coat.marks[0].side = 'center'; }, c => { c.coat.marks[0].scale = 121; },
    c => { c.coat.marks.push({...c.coat.marks[0]}); }
  ]) {
    const copy = structuredClone(cats[0]);
    edit(copy);
    assert.throws(() => validate(copy), /Avatar/);
  }
  for (const bad of [cats,null,'',{},42]) assert.throws(() => validate(bad));
});

test('DAT-03 • reject semantic duplicates, short ruffs and short tufted faces', () => {
  const cat = structuredClone(cats[1]);
  cat.coat.marks.push({...cat.coat.marks[0],x:5});
  assert.throws(() => validate(cat), /Composizione/);
  assert.throws(() => validate({...cats[0],head:'tufted'}), /Composizione/);
  assert.throws(() => validate({...cats[0],coat:cats[2].coat}), /Composizione/);
});

test('Normalized order and eight unique patches, at both limits', () => {
  for (const sign of [-1,1]) {
    const cat = structuredClone(cats[0]);
    cat.coat.marks = sides.flatMap(side => shapes.map(shape =>
      ({side,shape,x:sign*10,y:sign*10,scale:100+sign*20})));
    const sorted = validate(cat);
    assert.deepEqual(sorted.coat.marks.map(markKey),cat.coat.marks.map(markKey).sort());
    assert.equal(render(sorted,'test').match(/data-mark=/g).length,8);
    cat.coat.marks.push(cat.coat.marks[0]);
    assert.throws(() => validate(cat));
  }
});

test('Proportions use v2, preserve paw contacts and can return to v1', () => {
  for (const original of cats) {
    const cat = structuredClone(original);
    for (const n of [90,110]) {
      for (const field of ['width','height','head']) resize(cat,field,n);
      assert.equal(validate(cat).schemaVersion,2);
      const {anchors:a} = sit(cat);
      for (const side of ['.R','.L']) {
        const chain = ['root','pelvis','chest','shoulder'+side,'paw'+side];
        assert.equal(chain.reduce((y,id) => y+a[id][1],0),464);
      }
    }
    for (const field of ['width','height','head']) resize(cat,field,100);
    assert.deepEqual(cat,original);
    resize(cat,'height',111);
    assert.throws(() => validate(cat),/height/);
    assert.throws(() => validate({...cat,schemaVersion:1}));
  }
});

test('Every seeded random recipe resolves with anchors and bounded, local paths', () => {
  let seed = 41;
  const next = () => (seed = seed*16807 % 2147483647) / 2147483647;
  for (let i=0; i<500; ++i) {
    const cat = validate(randomPet(cats,next));
    const rig = sit(cat);
    const image = render(cat,'test');
    for (const mark of cat.coat.marks) {
      assert.ok(regions(rig)[mark.shape].host);
      assert.ok(image.includes('data-mark="'+markKey(mark)+'"'));
    }
    assert.doesNotMatch(image,/NaN|undefined|Infinity/);
  }
});

const dogs = example('cani');
const canine = dogSchema(schema);
test('dog.1 • round trips, unique layered bodies, independent surfaces and species boundaries', () => {
  assert.equal(dogs.length,3);
  assert.deepEqual(schema, example('avatar.schema'));
  const outlines = new Set();
  for (const recipe of dogs) {
    const pet = resolve(recipe,canine);
    assert.deepEqual(pet,recipe);
    assert.throws(() => validate(recipe));
    for (const field of ['head','body','ears','tail','species','catalogVersion'])
      assert.throws(() => resolve({...recipe, [field]:cats[0][field]},canine));
    for (const portrait of [false,true]) {
      const svg = render(pet,'sample',{portrait});
      assert.equal(svg,render(resolve(JSON.parse(JSON.stringify(pet)),canine),'sample',{portrait}));
      const ids = [...svg.matchAll(/ id="([^"]+)"/g)].map(m => m[1]);
      assert.equal(ids.length, new Set(ids).size);
      for (const [,ref] of svg.matchAll(/url\(#([^)]+)\)/g)) assert.ok(ids.includes(ref));
      for (const ear of ['R','L']) assert.ok(svg.includes('data-part="ear.'+ear+'"'));
    }
    const uniform = structuredClone(pet);
    uniform.coat = {base:'ink',bib:'none',blaze:'none',marks:[]};
    const torso = render(uniform,'dog').match(/id="dog-trunk"><path d="([^"]+)"/);
    assert.ok(torso);
    outlines.add(torso[1]);
  }
  assert.equal(outlines.size,3);
  const invalid = structuredClone(dogs[0]);
  delete invalid.ears.right.tone;
  assert.throws(() => resolve(invalid,canine),/tone/);
  invalid.ears.right.tone = '#ffffff';
  assert.throws(() => resolve(invalid,canine),/tone/);
});

test('dog.1 • local markings, ears and ground contacts across seeded variants and v2 limits', () => {
  let seed = 271;
  const next = () => (seed = seed*16807 % 2147483647) / 2147483647;
  for (let i=0; i<500; ++i) {
    const pet = randomPet(dogs,next);
    for (const field of ['width','height','head']) resize(pet,field,next()<.5 ? 90 : 110);
    const resolved = resolve(pet,canine);
    assert.equal(resolved.schemaVersion,2);
    const image = render(resolved,'sample');
    assert.doesNotMatch(image,/NaN|undefined|Infinity|<script|href=/);
    for (const m of pet.coat.marks) assert.ok(image.includes('data-mark="'+markKey(m)+'"'));
    const {anchors} = sit(resolved);
    for (const side of ['.R','.L']) {
      const chain = ['root','pelvis','chest','shoulder'+side,'paw'+side];
      assert.equal(chain.reduce((y,id) => y+anchors[id][1],0),464);
    }
  }
});

test('DAT-04 • custom colours survive resize and JSON, invalid paint is rejected',()=>{
  for (const [recipes,source] of [[cats,schema],[dogs,canine]]) {
    const original=structuredClone(source);
    for (const recipe of recipes) {
      const pet=structuredClone(recipe);
      resize(pet,'width',104);
      setTone(pet,'coat.base','#c56e37');
      assert.equal(pet.schemaVersion,3);
      assert.equal(pet.coat.accent,'auto');
      assert.equal(pet.proportions.width,104);
      setTone(pet,'coat.accent','#ffeEDd');
      setTone(pet,'tail.tone','#453128');
      if (pet.species==='dog') setTone(pet,'ears.left.tone','#a40507');
      resize(pet,'width',100);
      const restored=resolve(JSON.parse(JSON.stringify(pet)),source);
      assert.deepEqual(restored,pet);
      const art=render(restored,'color');
      assert.match(art,/#c56e37/);
      assert.match(art,/#453128/);
      assert.doesNotMatch(art,/NaN|undefined|Infinity/);
      if (pet.species==='dog') assert.match(art,/#a40507/);
      for(const field of ['coat.base','coat.accent','tail.tone']) {
        for(const invalid of ['#abc','red','url(#a)','#123456" />','#00000000']) {
          const bad=structuredClone(pet);
          setTone(bad,field,invalid);
          assert.throws(()=>resolve(bad,source),/Colore/);
        }
      }
      assert.throws(()=>resolve({...pet,schemaVersion:2},source));
    }
    assert.deepEqual(source,original);
  }
});
