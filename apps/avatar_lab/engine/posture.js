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
  const {hip,rise,paw,headScale,nose} = sit(pet);
  const dog = pet.species === 'dog';
  const long = pet.fur === 'long';
  const length = {athletic:166,low:171,powerful:159,slender:163,compact:150,stocky:157}[pet.body];
  return {dog,long,length,hip,rise,mouth:dog?nose+30:41,height:rise*.56,stride:rise*.54, radius:hip*.36+17+(long?4:0),
    size:paw/29, faceScale:headScale*(dog ? .76 : .79)};
}

// A paw moves with the tracking ground for 62% of a stride. The swing
// phase matches the contact velocity on both sides of the wrap.
export function step(phase,front,near) {
  const cycle=(phase+(near?0:.5)+(front ? .75 : 0))%1;
  const swing=ramp(cycle,.62,1);
  return {advance:cycle-.31-swing, lift:Math.sin(Math.PI*swing)**2};
}

// Short, staggered diagonal contacts leave two suspension phases. The
// stride covers two ground tiles. Each foot matches their speed in stance.
export function gallop(phase,front,near) {
  const cycle=(phase+(front?0:.5)+(near?0:.105))%1;
  const swing=ramp(cycle,.29,1);
  const lift=Math.sin(Math.PI*swing);
  return {advance:2*(cycle-.145-swing),lift:lift*(1.15-.15*lift)};
}

function groomFoot(model,pose,face,ankle,elbow) {
  const {groom,lick,wipe}=pose;
  const {head,angle}=face;
  const theta=angle*Math.PI/180;
  const {size,faceScale,mouth}=model;
  // Aim the inner paw at the tongue, then stroke the near cheek and ear.
  const u=mix(-14,38,wipe)*faceScale;
  const v=mix(mouth+16+6*lick,-22,wipe)*faceScale;
  const x=head[0]+u*Math.cos(theta)-v*Math.sin(theta);
  const y=head[1]+u*Math.sin(theta)+v*Math.cos(theta);
  ankle[0]=mix(ankle[0],x+13*size,groom)-24*Math.sin(Math.PI*groom);
  ankle[1]=mix(ankle[1],y+12*size,groom);
  elbow[0]=mix(elbow[0],face.chest[0]+37,groom);
  elbow[1]=mix(elbow[1],face.chest[1]+55-19*wipe,groom);
}

function limb(model,p,anchor,front,near,face) {
  const {size} = model;
  const {fore,rear,bow,sit} = p;
  const bend = front ? fore : rear+sit;
  const depth = near ? 1 : -1;
  const x = anchor[0]+depth*(front?14:12);
  const y = anchor[1]+depth*4;
  const floor = ground-(near?0:6);
  let footX = x+(front ? -8-fore*56-bow*37 : 6-49*bend);
  let footY = floor-13*size;
  const {walk=0,phase=0,knead=0,roll=0,kick=0}=p;
  const {advance,lift}=step(phase,front,near);
  const press=front?Math.max(0,knead*depth):0;
  footX+=advance*model.stride*walk+16*press;
  // Tuck before rotating the toes so the leading edge clears the floor.
  footY-=lift*model.height*.23*walk+21*press+19*size*Math.sin(Math.PI*Math.min(2*roll,1));
  if (near && front && p.track) {
    footX=mix(footX,106,p.reach)+16*p.lift;
    footY=mix(footY,ground-19-4*size,p.reach)-59*p.lift;
  }
  const {run=0,flight=0,spring=0,land=0}=p;
  const stride=gallop(phase,front,near);
  const fold=run*stride.lift;
  // Cancel torso extension while the tracked floor carries the foot.
  footX+=model.stride*run*stride.advance+(front?10:-8)*run*wave(phase+.25);
  footY-=fold*(model.height*.34+14);
  const tuck=front?spring:land;
  const reach=front?land:spring;
  footX+=(front?-1:1)*(flight*36+reach*28+flight*depth*17);
  footY-=face.altitude+flight*31+tuck*(model.height*.27+18);
  const ankle = [footX,footY];
  const elbow = [mix(x,footX,.44)+15+18*bend+lift*walk*23, mix(y,footY,.5)+8*bend];
  const knee = [mix(x,footX,.39)-30+18*bend-lift*walk*18, mix(y,footY,.34)+5*bend];
  const hock = [mix(x,footX,.78)+18-17*bend,mix(y,footY,.72)];
  elbow[0]+=28*(fold+flight);
  elbow[1]-=fold*11;
  knee[0]-=18*(fold+flight);
  hock[0]+=12*fold;
  if (near && front && p.groom) groomFoot(model,p,face,ankle,elbow);
  const wash=near && front ? (p.groom??0) : 0;
  const points=front ? [[x,y],elbow,ankle] : [[x,y],knee,hock,ankle];
  if (roll) {
    // Tuck, lift, then paddle on the back. The two sides reach the floor
    // at slightly different times as the chest turns over.
    const u=ramp(roll,near ? .09 : 0,near?1:.88);
    const pedal=depth*kick*(front?1:-1);
    const reach=(front?110:117)*(near ? .94 : 1.13);
    const goal=front?[[x+27,y-49],[x+29+18*pedal,y-reach+25*pedal]]:
      [[x-42,y-50],[x+6,y-78+13*pedal],[x-11+26*pedal,y-reach+29*pedal]];
    for (let i=1;i<points.length;i++) {
      const q=points[i], [a,b]=goal[i-1];
      q[0]=mix(q[0],a,u)+Math.sin(Math.PI*u)*(front?39:-35);
      q[1]=mix(q[1],b,u);
    }
  }
  return {front,near,points,angle:roll*(-145+depth*kick*22)-lift*walk*27-press*14-27*fold-24*flight+wash*(47+26*(p.wipe??0))};
}

export function skeleton(model,p) {
  const {height,radius,length,faceScale,dog} = model;
  const {fore,rear,bow,sit,breath,sleep} = p;
  const chest = [184+29*sit-6*fore,ground-mix(height,radius+4,fore)-4*breath];
  const pelvis = [184+length-37*sit,ground-mix(height+5,radius+3,rear+sit)-6*bow];
  const {walk=0,phase=0,purr=0,roll=0,kick=0,vibration=0}=p;
  chest[1]+=walk*6*wave(phase*2-.19)-roll*4+vibration;
  pelvis[1]+=walk*5*wave(phase*2+.24)-roll*3;
  const {run=0,flight=0,spring=0,land=0,groom=0,lick=0,wipe=0}=p;
  const altitude=flight*(dog?88:100);
  const cycle=wave(phase-.09);
  chest[1]+=run*(8+13*cycle)-altitude-19*spring+8*land;
  pelvis[1]+=run*(6-12*cycle)-altitude+7*spring-16*land;
  const extension=run*wave(phase+.25);
  chest[0]-=10*extension+8*flight;
  pelvis[0]+=8*extension+8*flight;
  const sway=wave(phase-.11);
  const hx=chest[0]-49-12*fore+23*sit-14*walk-23*roll+6*roll*kick+4*sway*walk;
  const hy=mix(chest[1]-65,ground-119,fore)+sleep*41+bow*24+5*wave(2*phase)*walk
    +purr*(14+6*breath)+vibration*1.7;
  const clearance=Math.max(ground-hy,faceScale*(dog?102:90));
  const head=[hx-22*run-9*flight-13*groom,
    ground-mix(clearance,faceScale*(dog?141:151)+3,roll)-5*Math.sin(Math.PI*roll)
    +run*24+flight*23+groom*47+lick*8+wipe*9];
  const angle=p.tilt*13+3-18*sleep-3*bow-4*sit-159*roll+6*walk+9*run-12*groom;
  const face={head,angle,chest,altitude};
  const legs = [];
  for (const near of [false,true]) for (const front of [false,true])
    legs.push(limb(model,p,front?chest:pelvis,front,near,face));
  const ball = p.ball == null ? null : ballPosition(p.ball,model.size);
  return {chest,pelvis,head,legs,ball,
    angle,altitude,
    tailAngle:mix(dog?26:-18,7,rear+sit)-19*bow-13*roll+walk*7*sway+run*(dog?5:42)+25*flight+18*spring};
}

// Incoming bounces decay. The paw reverses the velocity at 1.80 s.
function ballPosition(t,size) {
  const contact=106-29*size-19;
  const dt=t-1.8;
  const x=contact+(dt<0 ? 98 : -217)*dt;
  const impacts=[0,.86,1.43,1.8,2.33,2.68];
  let height=0;
  for (let i=1;i<impacts.length;i++) {
    const a=impacts[i-1], b=impacts[i];
    if (t>=a && t<b) height=400*(t-a)*(b-t);
  }
  return {x,y:ground-19-height,angle:x/19*180/Math.PI};
}
