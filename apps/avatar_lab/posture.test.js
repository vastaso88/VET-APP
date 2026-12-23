import test from 'node:test';
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import {structure, skeleton, ground, restPose, poses} from '#lab/posture';
import {purrSamples} from '#lab/purr';
import {action, actions} from '#lab/actions';

const pets=['cani','gatti'].flatMap(file=>JSON.parse(readFileSync(new URL(
  '../../docs/design/avatars/esempi/'+file+'.json',import.meta.url))));

test('POSE-01 • seven landmarks and a continuous return to standing',()=>{
  assert.equal(restPose(poses.sleep.time).blink,1);
  assert.equal(restPose(poses.sit.time).sit,1);
  assert.equal(restPose(poses.bow.time).bow,1);
  for (const pet of pets) {
    const model=structure(pet);
    const frame=t=>skeleton(model,action('rest',t,pet.species));
    assert.deepEqual(frame(0),frame(actions.rest.duration));
    const heights=Object.values(poses).map(({time})=>frame(time).chest[1]);
    assert.ok(heights[0]<heights[1] && heights[1]<heights[2]);
    for (let i=0;i<624;i++) {
      const body=frame(i/60);
      assert.equal(body.legs.length,4);
      for (const leg of body.legs) {
        const contact=leg.points.at(-1)[1]+13*model.size;
        assert.ok(Math.abs(contact-(ground-(leg.near?0:6)))<.001);
      }
    }
  }
});

test('WALK-01 • planted toes travel with the floor and at least two feet bear weight',()=>{
  for (const pet of pets) {
    const model=structure(pet);
    const frame=t=>skeleton(model,action('walk',t,pet.species));
    const delta=1/120;
    const speed=model.stride*(model.dog?1:1.25);
    for(let i=0;i<480;i++){
      const legs=frame(i*delta).legs;
      const next=frame((i+1)*delta).legs;
      let contacts=0;
      for(const [j,leg] of legs.entries()){
        const [x,y]=leg.points.at(-1), [u,v]=next[j].points.at(-1);
        const floor=ground-(leg.near?0:6)-13*model.size;
        assert.ok(y<=floor);
        if(y===floor) {
          contacts++;
          if (v===floor) assert.ok(Math.abs((u-x)/delta-speed)<1e-6);
        }
      }
      assert.ok(contacts>=2);
    }
  }
});

test('ACT-01 • finite geometry, projected extremities and repeatable action loops',()=>{
  for (const pet of pets) for (const height of [90,110]) {
    const model=structure({...pet,proportions:{height,width:110,head:110}});
    for (const [key,{duration}] of Object.entries(actions)) {
      const points=t=>{
        const body=skeleton(model,action(key,t,pet.species));
        return [body.head,body.angle,body.tailAngle,...body.legs.map(l=>[l.points,l.angle])].flat(Infinity);
      };
      const start=points(0), last=points(duration);
      assert.ok(start.every((v,i)=>Math.abs(last[i]-v)<1e-6),key+' '+pet.body);
      for (let i=0;i<duration*30;i++) {
        const pose=action(key,i/30,pet.species);
        assert.ok(points(i/30).every(Number.isFinite));
        const body=skeleton(model,pose);
        for (const {points,angle} of body.legs) {
          const a=angle*Math.PI/180;
          for (const [x,y] of [[-29,3],[-21,13],[7,13]]) {
            const toe=points.at(-1)[1]+model.size*(Math.sin(a)*x+Math.cos(a)*y);
            assert.ok(toe<ground+.01, key+' '+pet.body+' '+i+' '+toe);
          }
        }
      }
    }
  }
});

test('ACT-02 • belly-up paws, kneading, panting and ball impact',()=>{
  for (const pet of pets) {
    const model=structure(pet);
    const frame=(key,t)=>skeleton(model,action(key,t,pet.species));
    const back=frame('roll',2.52);
    assert.ok(back.angle < -120);
    assert.ok(back.legs.every(l=>l.points.at(-1)[1]<l.points[0][1]));
    const hit=frame('play',1.8);
    assert.ok(Math.abs(hit.ball.x+19-(hit.legs[3].points.at(-1)[0]-29*model.size))<1);
    assert.ok(hit.ball.x>frame('play',1.7).ball.x && hit.ball.x>frame('play',1.9).ball.x);
    const pose=action('cuddle',1.55,pet.species);
    assert.equal(pose.purr,model.dog?0:1);
    assert.equal(pose.pant>0,model.dog);
    assert.equal(pose.knead!==0,!model.dog);
  }
});

test('ACT-03 • quiet purr loop with bounded samples and no abrupt edges',()=>{
  const samples=purrSamples(48000);
  assert.equal(samples.length,4*48000);
  assert.equal(Math.abs(samples[0]),0);
  assert.ok(Math.abs(samples.at(-1))<.001);
  assert.ok(samples.every(v=>Number.isFinite(v) && Math.abs(v)<1));
  assert.ok(samples.some(v=>Math.abs(v)>.2));
});

test('RUN-01 • gallop includes suspension and matches the ground in stance',()=>{
  for (const pet of pets) {
    const model=structure(pet);
    const frame=t=>skeleton(model,action('run',t,pet.species));
    const speed=model.stride*2*(model.dog?2:2.25);
    let flight=0, contacts=0;
    for(let i=0;i<480;i++){
      const legs=frame(i/120).legs;
      const next=frame((i+1)/120).legs;
      let airborne=true;
      for(const [j,leg] of legs.entries()){
        const [x,y]=leg.points.at(-1), [u,v]=next[j].points.at(-1);
        const floor=ground-(leg.near?0:6)-13*model.size;
        if(y===floor) {
          airborne=false;
          contacts++;
          if (v===floor) assert.ok(Math.abs((u-x)*120-speed)<1e-6);
        }
      }
      if(airborne) flight++;
    }
    assert.ok(contacts>0 && flight>0);
  }
});

test('ACT-04 • ordered takeoff, landing and species-specific grooming',()=>{
  for (const pet of pets) {
    const model=structure(pet);
    const frame=t=>skeleton(model,action('jump',t,pet.species));
    const planted=t=>frame(t).legs.filter(l=>
      l.points.at(-1)[1]===ground-(l.near?0:6)-13*model.size).map(l=>l.front);
    assert.deepEqual(planted(.95),[false,false]);
    assert.deepEqual(planted(1.37),[]);
    assert.deepEqual(planted(1.79),[true,true]);
    assert.equal(frame(1.37).altitude,model.dog?88:100);
    const wash=action('groom',3.18,pet.species);
    assert.equal(wash.wipe,model.dog?0:1);
    const {head,legs}=skeleton(model,wash);
    assert.ok(Math.hypot(...legs[3].points.at(-1).map((v,i)=>v-head[i]))<100);
  }
});

test('AUTO-01 • recent actions and consecutive bursts excluded across all temperaments',async()=>{
  const {createDirector,temperaments}=await import('#lab/director');
  for(const species of ['dog','cat','rabbit','rodent']) {
    const counts=[];
    for (const index of temperaments.keys()) {
      let seed=123;
      const next=createDirector(()=>((seed=seed*16807%2147483647)/2147483647));
      const history=[];
      let bursts=0;
      for(let i=0;i<1000;i++) {
        const {key,rate}=next(species,index);
        assert.ok(key in actions && key!=='life' && !history.slice(-3).includes(key));
        assert.ok(rate>=.7 && rate<=1.22);
        if (['jump','run'].includes(key)) {
          assert.ok(!['jump','run'].includes(history.at(-1)));
          bursts++;
        }
        history.push(key);
      }
      assert.equal(new Set(history).size,10);
      counts.push(bursts);
      assert.equal(next(species,index,true).key,'watch');
      assert.notEqual(next(species,index).key,'watch');
    }
    assert.ok(counts[0]<counts[1] && counts[1]<counts[2]);
  }
});
