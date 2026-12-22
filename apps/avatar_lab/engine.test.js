import test from 'node:test';
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import {resolve, randomCat, resize, sides, shapes, markKey} from '#lab/spec';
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
    const cat = validate(randomCat(cats,next));
    const rig = sit(cat);
    const image = render(cat,'test');
    for (const mark of cat.coat.marks) {
      assert.ok(regions(rig)[mark.shape].host);
      assert.ok(image.includes('data-mark="'+markKey(mark)+'"'));
    }
    assert.doesNotMatch(image,/NaN|undefined|Infinity/);
  }
});
