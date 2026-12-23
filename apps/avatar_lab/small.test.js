import test from 'node:test';
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import {render} from '#lab/render';
import {smallSchema,randomPet,resolve} from '#lab/spec';
import {smallModel} from '#lab/small';
import {smallPose,smallFrame} from '#lab/small-motion';
import {actions} from '#lab/actions';
import {clips} from '#lab/motion';
import {controls} from '#lab/controls';

const load=name=>JSON.parse(readFileSync(new URL('../../docs/design/avatars/esempi/'+name+'.json',import.meta.url)));
const base=load('avatar.schema');
const rabbits=load('conigli'),rodents=load('roditori');
const pets=[...rabbits,...rodents];

test('SMALL-01 • separate v3 catalogs, closed colour and tail constraints',()=>{
  let seed=5;
  for (const group of [rabbits,rodents]) {
    const schema=smallSchema(base,group[0].species);
    for(const pet of group) {
      assert.deepEqual(resolve(pet,schema),pet);
      assert.throws(()=>resolve(pet,base));
      assert.throws(()=>resolve({...pet,schemaVersion:1},schema));
      assert.throws(()=>resolve({...pet,tail:{...pet.tail,shape:'saber'}},schema));
      assert.throws(()=>resolve({...pet,coat:{...pet.coat,base:'red'}},schema));
    }
    for (let i=0;i<200;i++) {
      const pet=resolve(randomPet(group,()=>((seed=seed*16807%2147483647)/2147483647)),schema);
      for (const portrait of [true,false]) {
        const svg=render(pet,'sample',{portrait});
        assert.doesNotMatch(svg,/NaN|undefined|Infinity/);
        const ids=[...svg.matchAll(/ id="([^"]+)"/g)].map(v=>v[1]);
        assert.equal(ids.length,new Set(ids).size);
        for (const [,ref] of svg.matchAll(/url\(#([^)]+)\)/g)) assert.ok(ids.includes(ref));
      }
      for(const tab of ['body','face','coat','marks'])
        assert.doesNotMatch(controls(pet,tab,'left'),/undefined|NaN/);
    }
  }
  assert.throws(()=>resolve({...rodents[1],tail:rodents[2].tail},smallSchema(base,'rodent')));
  assert.deepEqual(base,load('avatar.schema'));
});

test('SMALL-02 • inspect all actions and gestures across six bodies and two proportion limits',()=>{
  for (const pet of pets) for (const height of [90,110]) {
    const m=smallModel({...pet,proportions:{height,width:110,head:110}});
    for(const [key,{duration}] of Object.entries({...clips,...actions})){
      const sample=t=>smallFrame(m,smallPose(pet,key,t));
      const points=f=>[f.hx,f.hy,f.lift,f.angle,f.pitch,f.height,...f.legs.flatMap(l=>[l.x,l.y,l.u,l.v,l.offset])];
      const start=points(sample(0)), end=points(sample(duration));
      assert.ok(start.every((v,i)=>Math.abs(end[i]-v)<1e-6),key);
      for(let i=0;i<duration*30;i++) {
        const f=sample(i/30);
        assert.ok(points(f).every(Number.isFinite));
        for(const leg of f.legs) assert.ok(leg.y+leg.v-f.lift<.001);
      }
    }
  }
});

test('SMALL-03 • characteristic landings, grooming, feeding and tail anatomy',()=>{
  for (const pet of pets) {
    const m=smallModel(pet);
    const frame=t=>smallFrame(m,smallPose(pet,'jump',t));
    const contact=t=>frame(t).legs.filter(l=>l.y+l.v-frame(t).lift===0).map(l=>l.front);
    assert.deepEqual(contact(.93),[false]);
    assert.deepEqual(contact(1.37),[]);
    assert.deepEqual(contact(1.8),[true]);
    assert.ok(smallPose(pet,'cuddle',1).leaf>smallPose(pet,'cuddle',4).leaf);
    assert.ok(smallPose(pet,'groom',2.4).wipe>.9);
    assert.equal(render(pet,'stage').includes('data-part="tail.base"'),pet.body!=='cavy');
  }
});
