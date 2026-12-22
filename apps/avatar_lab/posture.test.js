import test from 'node:test';
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import {structure, skeleton, ground, restPose, poses} from '#lab/posture';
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
