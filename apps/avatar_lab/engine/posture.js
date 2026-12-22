import {sit} from '#lab/anatomy';
import {neutral,smooth} from '#lab/motion';

export const ground = 401;
export const poses = {
  stand: {label:'In piedi', time:0},
  crouch:{label:'Accovacciato', time:1.04},
  down:  {label:'Sdraiato', time:2.1},
  sleep: {label:'Riposo', time:3.64},
  awake: {label:'Risveglio', time:5.5},
  bow:   {label:'Stiramento', time:6.62},
  sit:   {label:'Seduto', time:8.55}
};

export const mix = (a,b,t) => a+(b-a)*t;
export const wave = t => Math.sin(2*Math.PI*t);
export const ramp = (t,a,b) => smooth((t-a)/(b-a));
export const hold = (t,a,b,c,d) => ramp(t,a,b)*(1-ramp(t,c,d));

export function restPose(t) {
  const fore = hold(t,.38,1.66,6.82,7.66);
  const rear = hold(t,.56,2,5.64,6.52);
  const sleep = hold(t,2.1,3.04,4.7,5.54);
  const bow = hold(t,5.38,6.36,6.9,7.64);
  return {...neutral,fore,rear,sleep,bow,
    sit:hold(t,7.7,8.5,9.24,10.22),
    breath:.5-.5*Math.cos(t*2*Math.PI/2.6),
    blink:Math.max(sleep,hold(t,.31,.4,.44,.55),hold(t,6.07,6.4,6.8,7.36)),
    gazeX:-.68*fore, gazeY:.55*fore-.5*bow,
    tilt:-.48*sleep+.56*hold(t,4.87,5.54,5.85,6.2),
    left:hold(t,4.62,4.82,4.88,5.31),right:.6*hold(t,5.05,5.19,5.21,5.68),
    sweep:.7*bow,tip:hold(t,5.78,6.66,6.7,7.94)};
}

// The front and rear masses can settle separately. Coordinates are absolute
// in the stage frame. Anatomical L is nearest the viewer when facing left.
export function structure(pet) {
  const {hip,rise,paw,headScale} = sit(pet);
  const dog = pet.species === 'dog';
  const long = pet.fur === 'long';
  const length = {athletic:166,low:171,powerful:159,slender:163,compact:150,stocky:157}[pet.body];
  return {dog,long,length,hip,rise,height:rise*.56, radius:hip*.36+17+(long?4:0),
    size:paw/29, faceScale:headScale*(dog?.76:.79)};
}

function limb(model,p,anchor,front,near) {
  const {size} = model;
  const {fore,rear,bow,sit} = p;
  const bend = front ? fore : rear+sit;
  const depth = near ? 1 : -1;
  const x = anchor[0]+depth*(front?14:12);
  const y = anchor[1]+depth*4;
  const floor = ground-(near?0:6);
  const footX = x+(front ? -8-fore*56-bow*37 : 6-49*bend);
  const footY = floor-13*size;
  const ankle = [footX,footY];
  const elbow = [mix(x,footX,.44)+15+18*bend, mix(y,footY,.5)+8*bend];
  const knee = [mix(x,footX,.39)-30+18*bend, mix(y,footY,.34)+5*bend];
  const hock = [mix(x,footX,.78)+18-17*bend,mix(y,footY,.72)];
  return {front,near,points:front ? [[x,y],elbow,ankle] : [[x,y],knee,hock,ankle],angle:0};
}

export function skeleton(model,p) {
  const {height,radius,length,faceScale,dog} = model;
  const {fore,rear,bow,sit,breath,sleep} = p;
  const chest = [184+29*sit-6*fore,ground-mix(height,radius+4,fore)-4*breath];
  const pelvis = [184+length-37*sit,ground-mix(height+5,radius+3,rear+sit)-6*bow];
  const hx = chest[0]-49-12*fore+23*sit;
  const hy = mix(chest[1]-65,ground-119,fore)+sleep*41+bow*24;
  const head = [hx,Math.min(hy,ground-faceScale*(dog?102:90))];
  const legs = [];
  for (const near of [false,true]) for (const front of [false,true])
    legs.push(limb(model,p,front?chest:pelvis,front,near));
  return {chest,pelvis,head,legs,
    angle: p.tilt*13+3-18*sleep-3*bow-4*sit,
    tailAngle:mix(dog?26:-18,7,rear+sit)-19*bow};
}
