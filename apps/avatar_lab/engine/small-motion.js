import {action,actions} from '#lab/actions';
import {neutral,sample} from '#lab/motion';
import {wave,hold,ramp,mix} from '#lab/posture';
import {smallModel} from '#lab/small';
import {sides} from '#lab/spec';
import {suffix,direction} from '#lab/anatomy';

// Same timeline as the other species. Only scalar channels are blended.
export function smallPose(pet,key,t) {
  const rabbit=pet.species==='rabbit';
  if (!(key in actions)) {
    const p=sample(key,t,pet.species);
    p.nose=key==='idle'?wave(t*40/10.8)*hold(t,.1,.7,9,10.8):p.tip;
    return p;
  }
  if (key==='life') {
    if (t<4) return smallPose(pet,'walk',t);
    if (t<10) return smallPose(pet,'roll',t-4);
    if (t<15) return smallPose(pet,'cuddle',t-10);
    return smallPose(pet,'jump',t-15);
  }
  const span=actions[key].duration;
  const w=hold(t,0,.4,span-.45,span);
  const p=['rest','stretch','watch','jump'].includes(key)?action(key,t,pet.species):{...neutral};
  p.nose=wave(t*(rabbit?3.8:5.2))*w*(1-(p.sleep??0));
  if (key==='run' || key==='walk') {
    const fast=key==='run';
    const phase=t*(rabbit?(fast?2:1.25):(fast?3.25:2));
    p.pace=w;
    p.speed=fast?1:0;
    p.cycle=phase;
    p.gazeX=-.87*w;
    p.tilt=wave(phase-.16)*.27*w;
    p.sweep=(.58+.39*wave(phase-.3))*w;
    p.left=w*(.82+.24*wave(phase-.17));
    p.right=w*(.78+.22*wave(phase-.29));
    p.blink=hold(t,1.48,1.56,1.61,1.74);
  }
  if (key==='groom') {
    p.wash=hold(t,.49,1.39,4.27,5.27);
    p.wipe=(.5+.5*wave(t*1.35))*hold(t,1.46,1.82,3.8,4.27);
    p.blink=hold(t,1.29,1.62,4.07,4.68);
    p.tilt=.55*p.wash*wave(t*.52);
    p.sit=w*.43;
    p.left=p.wipe*.66;
  }
  if (key==='roll' || key==='play') {
    const sniff=key==='roll';
    p.search=sniff ? hold(t,.1,.98,2.1,2.8)+hold(t,3,3.68,4.97,5.86):0;
    p.sit=sniff?0:hold(t,.16,.94,2.43,3.48);
    p.gazeY=p.search-.6*p.sit;
    p.gazeX=w*wave(.35*t);
    p.tilt=w*wave(.36*t)*.72;
    p.left=w*(.47+.41*wave(t*.83));
    p.right=w*(.51+.43*wave(t*.74));
    p.blink=hold(t,2.43,2.56,2.63,2.81);
    p.sweep=w*.8;
  }
  if (key==='cuddle') {
    p.eat=hold(t,.08,.54,4.18,4.94);
    p.chew=p.eat*wave(t*(rabbit?3.6:5));
    p.leaf=p.eat*(1-.74*ramp(t,.56,4.55));
    p.tilt=.38*w*wave(t*.53);
    p.gazeY=.5*w;
    p.blink=hold(t,2.35,2.49,2.59,2.76);
    p.right=hold(t,1.72,1.93,2.06,2.42);
    p.breath=.6*w;
  }
  return p;
}

export function smallFrame(m,p) {
  const {rabbit,mouse,sy,sx,head}=m;
  const {fore=0,rear=0,bow=0,flight=0,spring=0,land=0,pace=0,speed=0,cycle=0,
    search=0,sit=0,wash=0,wipe=0,chew=0,sleep=0,breath=0}=p;
  const hop=Math.max(0,wave(cycle-.18))**2*pace;
  const lift=flight*(rabbit?69:mouse?55:36)+
    (rabbit?hop*(19+speed*27):pace*(3+speed*6)*(.5+.5*wave(2*cycle)));
  const load=(fore*21+rear*13+search*12+pace*6*wave(cycle+.32))*sy;
  const rise=sit*(rabbit?27:mouse?44:23);
  const height=sy*(1+.033*breath)-load/132+rise/245;
  const pitch=spring*9-land*6+rise*.24-bow*8-search*7;
  const hx=m.hx+rise*.59-18*search-14*bow-10*flight;
  const chin=(m.chin+8)*head;
  const hy=Math.min(-chin,m.hy+load+search*31+wash*20+7*wipe+10*sleep+chew*2-3*breath-rise-14*spring+8*land);
  const angle=8*p.tilt-12*search-9*wash+6*rise/30+4*flight;
  const legs=[];
  for(const near of [false,true]) for(const front of [false,true]) {
    const side=near?1:-1;
    const x=(front?(near?-53:-100):(near?74:49))*sx;
    const y=(front?-79:-60)*sy;
    const phase=(cycle+(rabbit?(front?.5:0)+(near?0:.045):(front===near?0:.5)))%1;
    const duration=rabbit?.4:.57;
    const swing=ramp(phase,duration,1);
    const stride=(phase-duration/2-swing)*pace*(rabbit?96+speed*54:48+speed*30);
    const flex=Math.sin(Math.PI*swing)*pace;
    const reach=front ? -29*bow-14*fore : 0;
    const extend=flight*(front?-1:1)*(18+7*side);
    let u=stride+reach+extend;
    let v=-y-(near?0:6)-flex*(rabbit?29:16)-flight*18-(front?spring:land)*29;
    const clean=front?wash:0;
    if (front) {
      u=mix(u,hx-x+(-13+side*(17+wipe*22))*head,clean);
      v=mix(v,hy-y+(49-43*wipe)*head,clean);
      v-=rise*.84;
      u+=rise*.52;
    }
    const offset=front?load*.68-rise*.7:Math.min(5,load*.16);
    legs.push({front,near,x,y,u,v,offset,clean,flex});
  }
  return {hx,hy,angle,lift,pitch,height,legs};
}

const move=(x,y)=>'translate('+x+' '+y+')';
const scale=(x,y=x)=>' scale('+x+' '+y+')';
const turn=a=>' rotate('+a+')';
export function bindSmall(svg,pet) {
  const m=smallModel(pet);
  const {head,sx,sy,rabbit,mouse}=m;
  const parts=Object.fromEntries([...svg.querySelectorAll('[data-part]')].map(e=>[e.dataset.part,e]));
  const set=(key,t)=>parts[key].setAttribute('transform',t);
  const trail=svg.querySelector('[data-ground]');
  const shadow=svg.querySelector('[data-shadow]');
  const sprig=svg.querySelector('[data-sprig]');
  const lids=Object.fromEntries([...svg.querySelectorAll('[data-closed]')].map(e=>[e.dataset.closed,e]));
  const muzzle=parts.muzzle.getAttribute('transform');
  const tail=parts['tail.base']?.getAttribute('transform');
  const ears=sides.map(side=>parts['ear'+suffix(side)].getAttribute('transform'));
  const arms=sides.map(side=>parts['shoulder'+suffix(side)]);
  const root=parts.root;
  return p=>{
    const f=smallFrame(m,p);
    const {hx,hy,angle,lift,pitch,height,legs}=f;
    const {nose=0,chew=0,leaf=0,wash=0,cycle=0,pace=0}=p;
    trail.setAttribute('opacity',pace*.53);
    set('trail',move((cycle*(rabbit?128:64))%64,0));
    shadow.setAttribute('rx',160*sx-lift*.64);
    shadow.setAttribute('opacity',.16-lift*.0012);
    set('root',move(m.x,m.y-lift));
    const torso=move(0,-90*height)+turn(pitch)+scale(sx,height);
    set('torso',torso);
    set('pelvis',move(72*sx,-87*height+pitch));
    set('chest',move(-65*sx,-92*height-pitch));
    set('neck',move(hx+8,hy+31));
    set('head',move(hx,hy)+turn(angle)+scale(head));
    set('muzzle',muzzle+move(-1.5*nose,1.8*nose+chew*2));
    sprig.setAttribute('opacity',leaf?1:0);
    sprig.setAttribute('transform',move(0,12)+turn(4*chew)+scale(leaf));
    if (tail) set('tail.base',tail+turn(-(mouse?8:17)*p.sweep-5*p.tip));
    sides.forEach((side,i)=>{
      const key=suffix(side), sign=direction(side);
      const edge=pet.ears[side].shape==='pendant';
      const flick=edge?-12*p[side]:14*p[side];
      const wind=rabbit && !edge ? 22*pace+6*pace*wave(cycle-.32)+14*(p.flight??0):0;
      set('ear'+key,ears[i]+turn(sign*flick+wind-angle*.32));
      set('lid'+key,scale(1,Math.max(0,1-p.blink)));
      set('pupil'+key,move(p.gazeX*2,p.gazeY*1.7));
      lids[key].setAttribute('opacity',Math.max(0,2*p.blink-1));
    });
    if (wash>.28 && root.lastChild!==arms[1]) root.append(...arms);
    if (wash<=.28 && root.lastChild!==parts.head) root.append(parts.head);
    for(const {front,near,x,y,u,v,offset,clean,flex} of legs) {
      const key=near?'.L':'.R';
      set((front?'shoulder':'haunch')+key,move(x,y+offset));
      const dy=v-offset;
      const length=Math.hypot(u,dy);
      const rotation=-Math.atan2(u,dy)*180/Math.PI;
      const dx=front?0:u*.38, lift=front?0:Math.min(0,(dy-60*sy)*.44);
      const bend=front?rotation:rotation*.22;
      const stretch=front?Math.max(.26,(length-10*m.foot)/67):sy*(1-.15*flex-.12*(p.flight??0));
      set('limb'+front+key,move(dx,lift)+turn(bend)+scale(sx,stretch));
      if (!front && near && parts.flank) {
        // Undo the moving thigh transform before projecting the torso patch.
        set('flank',scale(1/sx,1/stretch)+turn(-bend)+move(-dx-x,-lift-y-offset)+torso);
      }
      set((front?'paw':'hindPaw')+key,move(u,dy)+turn(clean*42-13*flex+(front?-12:15)*(p.flight??0))+scale(m.foot));
    }
  };
}
