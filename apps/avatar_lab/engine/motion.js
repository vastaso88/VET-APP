// Durations in seconds, channels relative to the authored sitting pose.
export const clips = {
  idle:       {label:'Al naturale', duration:10.8},
  breathe:    {label:'Respiro', duration:3.6},
  blink:      {label:'Palpebre', duration:0.18},
  look:       {label:'Sguardo', duration:1.6},
  listen:     {label:'Orecchie', duration:0.9},
  tail_flick: {label:'Coda', duration:1.3},
  tilt:       {label:'Inclinazione', duration:2.4}
};

export const neutral = {
  breath:0, blink:0, gazeX:0, gazeY:0, tilt:0, left:0, right:0, sweep:0, tip:0
};

export function smooth(t) {
  return t <= 0 ? 0 : t >= 1 ? 1 : t*t*(3-2*t);
}

// Ease in, hold, release. Times are local to the gesture, not to the render loop.
const pulse = (t, a, b, c, d) => smooth((t-a)/(b-a)) * (1-smooth((t-c)/(d-c)));

function gesture(p, key, t, dog, sign = 1) {
  if (t <= 0 || t >= clips[key].duration) return;
  const near = sign > 0 ? 'left' : 'right';
  const far = sign > 0 ? 'right' : 'left';
  switch (key) {
    case 'breathe':
      p.breath = pulse(t,0,1.42,1.52,3.6);
      break;
    case 'blink':
      p.blink = pulse(t,0,.065,.09,.18);
      break;
    case 'look':
      p.gazeX = sign * pulse(t,0,.16,1.12,1.36);
      p.gazeY = -.48 * pulse(t,.06,.25,.82,1.3);
      p.tilt = sign * .32 * pulse(t,.13,.61,1.08,1.6);
      p[near] = .42 * pulse(t,.06,.32,.78,1.26);
      break;
    case 'listen':
      p[near] = pulse(t,0,.16,.29,.61) - .17 * pulse(t,.57,.67,.68,.9);
      p[far] = .3 * pulse(t,.19,.4,.46,.81);
      p.tilt = sign * .19 * pulse(t,.16,.47,.54,.9);
      break;
    case 'tilt':
      p.tilt = sign * (pulse(t,.08,.72,1.42,2.4) - .1*pulse(t,.72,.95,1.39,1.9));
      p[near] = .26*pulse(t,.5,.86,1.33,2.13);
      p[far] = -.24*pulse(t,.18,.55,1.37,2.03);
      p.gazeY = -.7*pulse(t,0,.25,1.69,2.17);
      break;
    case 'tail_flick':
      // Dogs wag twice from the base. Cats lead with a gentler lift and curl the tip.
      p.sweep = dog ? pulse(t,0,.27,.28,.62) + .83*pulse(t,.53,.84,.85,1.22)
                    : .54*pulse(t,0,.48,.56,1.19);
      p.tip = dog ? pulse(t,.1,.38,.39,.69) + .85*pulse(t,.64,.96,.98,1.3)
                  : pulse(t,.21,.65,.69,1.03) - .22*pulse(t,.97,1.1,1.11,1.3);
      break;
  }
}

// Gestures on the same channel have disjoint windows. The loop starts and ends at rest.
const sequence = [
  ['listen',.18,-1], ['tail_flick',.44], ['look',1.33], ['blink',2.55],
  ['tilt',3.24,-1], ['tail_flick',3.82], ['blink',5.51], ['blink',5.87],
  ['listen',6.26], ['look',7.29,-1], ['tail_flick',8.04], ['blink',9.74]
];

export function sample(key, time, species) {
  const pose = {...neutral};
  const dog = species === 'dog';
  if (time > 0 && time < clips[key].duration) {
    if (key === 'idle') {
      gesture(pose,'breathe',time % clips.breathe.duration,dog);
      for (const [clip, start, sign] of sequence) gesture(pose,clip,time-start,dog,sign);
    } else gesture(pose,key,time,dog);
  }
  return pose;
}
