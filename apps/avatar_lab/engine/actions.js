import {neutral} from '#lab/motion';
import {restPose, mix, wave, hold} from '#lab/posture';

export const actions = {
  life:{label:'In azione',duration:18},
  watch:{label:'In ascolto',duration:3.2},
  run:{label:'Corsa',duration:4},
  jump:{label:'Salto',duration:3},
  groom:{label:'Pulizia',duration:5.6},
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

function run(p,t,dog) {
  const phase=t*(dog?2:2.25);
  p.run=1;
  p.phase=phase;
  p.gazeX=-.93;
  p.tilt=.28*wave(phase-.22);
  p.left=.56+.32*wave(phase-.32);
  p.right=.5+.4*wave(phase-.25);
  p.sweep=.39+.29*wave(phase-.14);
  p.tip=.52*wave(phase-.22);
  p.pant=dog ? .55+.17*wave(phase-.18) : 0;
  p.blink=hold(t,2.1,2.16,2.19,2.28);
}

function jump(p,t,dog) {
  // The hind legs push off last. The forelegs break the landing first.
  const u=Math.min(1,Math.max(0,(t-.98)/.78));
  p.flight=4*u*(1-u);
  p.spring=hold(t,.7,.98,1.05,1.39);
  p.land=hold(t,1.34,1.71,1.78,2.08);
  p.fore=.68*hold(t,.19,.64,.69,.97)+.74*hold(t,1.76,1.97,2.03,2.49);
  p.rear=.74*hold(t,.24,.68,.75,1.01)+.59*hold(t,1.86,2.11,2.17,2.58);
  p.gazeY=-.98*hold(t,0,.32,.98,1.39)+.78*hold(t,1.4,1.66,1.95,2.25);
  p.tilt=-.48*p.spring+.37*p.land;
  p.blink=hold(t,1.83,1.93,2,2.16);
  p.left=p.right=.57*hold(t,.61,.89,1.39,1.81);
  p.tip=.7*hold(t,.42,.71,.83,1.22)-.56*p.flight;
  p.sweep=.74*hold(t,.27,.68,.77,1.17)+(dog ? .7 : .45)*hold(t,1.63,2.09,2.23,2.91);
}

function groom(p,t,dog) {
  p.sit=hold(t,0,.72,4.76,5.55);
  p.groom=hold(t,.62,1.36,4.13,4.93);
  const licking=hold(t,1.33,1.54,dog?3.87:2.68,dog?4.1:2.91);
  p.lick=licking*(.5-.5*Math.cos(2*Math.PI*(t-1.42)*(dog?1.86:2.25)));
  p.wipe=dog ? 0 : hold(t,2.77,3.16,3.24,3.57)+.91*hold(t,3.52,3.86,3.92,4.28);
  p.blink=Math.max(hold(t,1.54,1.74,2.42,2.77),hold(t,2.83,3.07,4.09,4.44));
  p.gazeY=p.groom;
  p.tilt=-.42*p.groom+.24*p.lick-.23*p.wipe;
  p.left=.6*p.wipe;
  p.right=.48*hold(t,4.18,4.34,4.46,4.75);
  p.breath=.53*hold(t,1.6,2.27,2.35,3.16);
  p.sweep=.4*hold(t,.63,1.25,1.32,2.03);
  p.tip=.6*hold(t,3.53,4.27,4.39,5.22);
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
  if (key==='watch') {
    p.left=hold(t,0,.15,.38,.84);
    p.right=.83*hold(t,.13,.31,1.05,1.42);
    p.gazeX=.74*hold(t,.1,.24,1.91,2.18);
    p.gazeY=-.69*hold(t,.15,.37,1.42,2);
    p.tilt=(dog?.96:.61)*hold(t,.28,.84,1.69,2.34);
    p.breath=hold(t,0,1.38,1.45,3.2);
    p.blink=hold(t,2.18,2.27,2.32,2.44);
    p.sweep=hold(t,.47,.86,2.26,2.95)*(dog?.53+.47*wave(1.7*t):.45);
    p.tip=hold(t,.72,1.23,1.48,2.84)*wave(t-.19);
  }
  if (key==='run') run(p,t,dog);
  if (key==='jump') jump(p,t,dog);
  if (key==='groom') groom(p,t,dog);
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
