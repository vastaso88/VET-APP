import {neutral} from '#lab/motion';
import {restPose, mix, wave, ramp, hold} from '#lab/posture';

export const actions = {
  life:{label:'In azione',duration:18},
  walk:{label:'Camminata',duration:4},
  roll:{label:'Rotolamento',duration:6},
  cuddle:{label:'Fusa',duration:5},
  stretch:{label:'Stiracchiamento',duration:4},
  play:{label:'Pallina',duration:3.6},
  rest:{label:'Sonnellino',duration:10.4}
};

function walk(p,t,dog,weight,rate) {
  const phase=t*(dog?1:rate);
  p.walk=weight;
  p.phase=phase;
  p.tilt+=weight*(.22*wave(phase-.24)+.12*wave(phase*2));
  p.gazeX-=weight*.76;
  p.left+=weight*.27*wave(phase*2-.25);
  p.right+=weight*.24*wave(phase*2-.13);
  p.sweep+=weight*(.5+.44*wave(t*(dog?1.5:1)));
  p.tip+=weight*.59*wave(t*(dog?1.5:1)-.16);
  p.blink=Math.max(p.blink,weight*hold(t%4,1.58,1.66,1.69,1.8));
}

function roll(p,t,dog) {
  const w=hold(t,0,.98,2.38,3.54);
  const pedal=hold(t,.68,1.21,2.39,2.91);
  p.roll=w*(1-.12*pedal*(.5+.5*wave(t*1.72)));
  p.kick=pedal*wave(t*(dog?1.87:2.17));
  p.tilt+=.52*pedal*wave(t*1.1);
  p.blink=Math.max(p.blink,hold(t,.05,.38,.99,1.4),hold(t,2.42,2.8,3.16,3.66));
  p.gazeX+=w*.55;
  p.left+=.7*w;
  p.right+=.6*w;
  p.sweep+=w*(.44+.42*wave(t*1.31));
  p.tip+=.78*w*wave(t*1.31-.23);
}

function cuddle(p,t,dog) {
  const w=hold(t,0,.6,3.97,5);
  const pulse=wave(t*(dog?2.45:.66));
  p.pant=dog ? w*(.76+.24*pulse) : 0;
  p.purr=dog ? 0 : w;
  p.knead=p.purr*wave(t*1.38);
  p.vibration=p.purr*wave(t*8.6);
  p.breath=mix(p.breath,.5+.48*pulse,w);
  p.tilt+=w*(dog?.7*wave(t*.4):-.5+.36*pulse);
  p.blink=Math.max(p.blink,dog ? hold(t,1.8,1.93,2,2.14) :
    Math.max(hold(t,.54,1.08,1.93,2.57),hold(t,2.75,3.15,3.78,4.42)));
  p.sweep+=w*(dog?.5+.48*wave(t*2.15):.25+.24*pulse);
  p.tip+=w*.67*wave(t*(dog?2.15:.66)-.14);
  p.right+=w*.44*wave(t*.89);
}

function settle(p,t) {
  p.fore=hold(t,0,.82,4.94,6);
  p.rear=hold(t,.28,1.1,4.74,5.75);
}

export function action(key,t,species) {
  const dog=species==='dog';
  if (key==='rest') return restPose(t);
  const p={...neutral,fore:0,rear:0,sleep:0,bow:0,sit:0};
  if (key==='walk') walk(p,t,dog,1,1.25);
  if (key==='roll') {
    settle(p,t);
    roll(p,t-1.09,dog);
  }
  if (key==='cuddle') {
    p.fore=p.rear=1;
    cuddle(p,t,dog);
  }
  if (key==='stretch') {
    p.bow=p.fore=hold(t,.15,1.38,2.42,3.89);
    p.blink=hold(t,.61,1.14,2.27,3.1);
    p.tip=p.sweep=hold(t,.73,1.65,2.46,3.66);
    p.tilt=.55*hold(t,2.58,3.16,3.22,3.94);
  }
  if (key==='play') {
    p.ball=t;
    p.track=hold(t,.16,.91,2.1,3.2);
    p.gazeY=.89*p.track;
    p.gazeX=-.86*p.track;
    p.left=hold(t,.08,.28,.69,1.34);
    p.fore=.42*hold(t,.36,1.21,1.8,2.75);
    p.rear=.21*p.track;
    p.tilt=-.48*hold(t,.34,1,1.31,1.66)+.39*hold(t,1.74,2.26,2.4,3.1);
    p.lift=hold(t,.99,1.52,1.55,1.8)+.53*hold(t,1.82,2.11,2.14,2.73);
    p.reach=hold(t,1.51,1.82,1.93,2.7);
    p.tip=hold(t,.6,1.39,1.57,2.75);
    p.sweep=p.track*(dog?.49+.46*wave(t*1.6):.7);
    p.blink=hold(t,2.62,2.71,2.74,2.84);
  }
  if (key==='life') {
    // Character and tracking ground complete an integral number of steps.
    walk(p,t,dog,1-hold(t,2.88,3.68,16.56,17.92),22/18);
    p.fore=hold(t,3.51,4.55,15.25,16.37);
    p.rear=hold(t,3.83,4.91,13.94,15.04);
    roll(p,t-5.06,dog);
    cuddle(p,t-8.8,dog);
    p.sleep=hold(t,12.95,13.6,13.98,14.59);
    p.blink=Math.max(p.blink,p.sleep,hold(t,14.55,14.96,15.4,16));
    p.bow=hold(t,14.14,15.06,15.33,16.37);
    p.tip+=.86*p.bow;
    p.sweep+=.63*p.bow;
    p.left+=.84*hold(t,13.8,13.98,14.08,14.45);
  }
  return p;
}
