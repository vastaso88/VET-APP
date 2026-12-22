import test from 'node:test';
import assert from 'node:assert/strict';
import {clips, sample, neutral} from '#lab/motion';
import {tailCurve, tailPoint} from '#lab/tail';
import {tails as cats} from '#lab/geometry';
import {tails as dogs} from '#lab/dog';

test('MOT-01 • reversible samples, neutral endpoints and bounded channels at 120 Hz', () => {
  for (const species of ['dog','cat']) {
    for (const [key,{duration}] of Object.entries(clips)) {
      for (const t of [-1,0,duration,duration+1]) assert.deepEqual(sample(key,t,species),neutral);
      const samples = [];
      for (let i=0; i/120<duration; i++) {
        const pose = sample(key,i/120,species);
        samples.push(pose);
        for (const value of Object.values(pose)) assert.ok(Math.abs(value) <= 1);
        assert.ok(pose.blink >= 0 && pose.breath >= 0);
      }
      assert.ok(samples.some(pose => Object.values(pose).some(v => Math.abs(v) > .95)));
      for (let i=samples.length-1;i>=0;i--) assert.deepEqual(sample(key,i/120,species),samples[i]);
    }
  }
});

test('MOT-02 • gaze leads the tilt, paired ears are independent, eyelids reopen', () => {
  for (const species of ['dog','cat']) {
    const look = sample('look',.1,species);
    assert.ok(look.gazeX > .5);
    assert.equal(look.tilt,0);
    const listen = sample('listen',.16,species);
    assert.equal(listen.left,1);
    assert.equal(listen.right,0);
    assert.equal(sample('blink',.08,species).blink,1);
    assert.ok(sample('blink',.15,species).blink < .5);
    assert.equal(sample('idle',2.63,species).blink,1);
    assert.ok(sample('idle',3.96,species).tilt < -.99);
  }
  assert.ok(sample('tail_flick',.84,'dog').sweep > sample('tail_flick',.84,'cat').sweep);
});

test('MOT-03 • six tails, fixed bases, working contrast masks and exact return to rest', () => {
  for (const [species,tails] of [['dog',dogs],['cat',cats]]) {
    for (const {path,tip} of Object.values(tails)) {
      const curve = tailCurve(path), mark = tailCurve(tip);
      for (let i=0;i<130;i++) {
        const pose = sample('tail_flick',i/100,species);
        const args = [pose.sweep,pose.tip];
        for (const y of [-29,0,31]) assert.deepEqual(tailPoint(0,y)(...args),[0,y]);
        assert.doesNotMatch(curve(...args)+mark(...args),/NaN|undefined|Infinity/);
      }
      assert.notEqual(curve(1,1),path);
      assert.notEqual(mark(1,1),tip);
      assert.equal(curve(0,0),path);
      assert.equal(mark(0,0),tip);
    }
  }
  assert.throws(() => tailCurve('m1 2z'));
});
