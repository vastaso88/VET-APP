import {colors as c, inverse} from '#lab/materials';
import {bindFeatures} from '#lab/rig';
import {structure, skeleton, ground, mix} from '#lab/posture';

const attr = (node,key,value) => node.setAttribute(key,value);
const move = (node,[x,y],extra='') => attr(node,'transform','translate('+x+' '+y+') '+extra);
const part = (parent,name) => add(parent,'g',{'data-part':name});
function add(parent,tag,attrs) {
  const node=document.createElementNS(parent.namespaceURI,tag);
  for (const [k,v] of Object.entries(attrs)) attr(node,k,v);
  parent.append(node);
  return node;
}

function skin(parent,id,tone) {
  const clip = add(parent,'clipPath',{id});
  const silhouette = add(clip,'path',{});
  const base = add(parent,'path',{fill:tone});
  const paint = add(parent,'g',{'clip-path':'url(#'+id+')'});
  const edge = add(parent,'path',{fill:'none','pointer-events':'none','stroke-width':1.4,
    'stroke-linejoin':'round',stroke:tone===c.ink ? c.sage : c.inside,opacity:tone===c.ink?.24:.74});
  return {paint, draw(d) { for (const node of [silhouette,base,edge]) attr(node,'d',d); }};
}

// Smooth the two edges of a tapered limb independently around the joints.
function limbPath(points,radii) {
  const edges = [[],[]];
  for (let i=0;i<points.length;i++) {
    const [x,y]=points[i], a=points[Math.max(0,i-1)], b=points[Math.min(i+1,points.length-1)];
    const dx=b[0]-a[0], dy=b[1]-a[1], r=radii[i]/Math.max(1,Math.hypot(dx,dy));
    edges[0].push([x-dy*r,y+dx*r]);
    edges[1].push([x+dy*r,y-dx*r]);
  }
  const curve = pts => {
    let d='';
    for (let i=1;i<pts.length-1;i++) {
      const a=pts[i], b=pts[i+1];
      d+=' Q'+a+' '+(i===pts.length-2 ? b : [(a[0]+b[0])/2,(a[1]+b[1])/2]);
    }
    return d;
  };
  const [outside,inside]=edges;
  inside.reverse();
  return 'M'+outside[0]+curve(outside)+' L'+inside[0]+curve(inside)+
    ' A'+radii[0]+' '+radii[0]+' 0 0 0 '+outside[0]+'Z';
}

function bindLeg(root,pet,model,front,near,marks,id) {
  const side=near?'.L':'.R', joint=front?'shoulder':'haunch';
  const base=pet.coat.base, {size}=model;
  const tone=near ? c[base] : base==='paper'? c.sage : c.line;
  const group=part(root,joint+side);
  const pivot=part(group,front?'elbow'+side:'knee'+side);
  const hock=!front && part(group,'hock'+side);
  const paw=part(group,(front?'paw':'hindPaw')+side);
  const leg=skin(group,id,tone);
  group.append(paw);
  const foot=skin(paw,id+'-foot',tone);
  foot.draw('M-16 -9 Q-9 -16 5 -15 Q16 -13 17 2 Q18 13 7 13 H-21 C-33 13 -33 1 -24 -5Z');
  if (front) {
    const sock=marks.find(m=>m.dataset.mark==='sock:'+(near?'left':'right'));
    if (sock) {
      // The local origin of the original sock was the ground contact.
      const offset=add(foot.paint,'g',{transform:'translate(0 13)'});
      offset.append(sock);
    }
  }
  add(paw,'path',{d:'M-16 12 Q-20 8 -17 5 M-8 12 Q-11 8 -9 5',fill:'none',
    stroke:c.inside,'stroke-width':1.6,'stroke-linecap':'round'});
  const radii=(front?[23,17,12]:[36,31,16,12]).map(r=>r*size);
  return ({points,angle}) => {
    const [x,y]=points[0];
    const local=points.map(([u,v])=>[u-x,v-y]);
    move(group,[x,y]);
    move(pivot,local[1]);
    if (hock) move(hock,local[2]);
    leg.draw(limbPath(local,radii));
    move(paw,local.at(-1),'rotate('+angle+') scale('+size+')');
  };
}

function bindTrunk(root,pet,model,marks,id) {
  const torso=part(root,'torso');
  const coat=skin(torso,id,c[pet.coat.base]);
  const {radius:r,long}=model;
  const bib=pet.coat.bib;
  const chest=part(coat.paint,'collar');
  if (bib!=='none') {
    const width=bib==='slim'?.57:.95;
    attr(chest,'transform','scale('+width+' 1)');
    add(chest,'path',{fill:inverse(pet.coat.base),d:bib==='ruff'?
      'M-94 -96 L31 -89 Q36 -36 8 -4 L21 -9 L-1 27 L8 24 L-24 72 L-150 83Z':
      'M-100 -96 L29 -81 Q36 -21 -27 73 L-170 99Z'});
  }
  const flanks=marks.filter(m=>m.dataset.mark.startsWith('flank_oval')).map(m=>{
    const host=add(coat.paint,'g',{});
    host.append(m);
    return {host,near:m.dataset.mark.endsWith('left')};
  });
  return ({chest:[x,y],pelvis:[u,v]},pose) => {
    const w=Math.hypot(u-x,v-y), angle=Math.atan2(v-y,u-x)*180/Math.PI;
    move(torso,[x,y],'rotate('+angle+')');
    const h=r+2*pose.breath;
    const fringe=long ? 'l9 -3 -12 23 10 -3 -8 19' : 'q3 17 -1 36';
    const d='M0 '+(-h)+' C'+[w*.34,-h+6,w*.64,-r-6,w,-r]+' Q'+[w+r*.87,-r,w+r*.88,-18]+fringe+
      ' C'+[w+r*.7,r,w+.1*r,r+2,w-r*.65,r*.75]+
      ' Q'+[w*.52,r*.48,w*.32,h*.89]+' C'+[-h*.65,h*1.35,-h*.99,h*.32,-h*.91,-12]+
      ' Q'+[-h*.79,-h,0,-h]+'Z';
    coat.draw(d);
    const shift=pose.roll??0;
    move(chest,[-10*pose.fore,30*pose.fore-r*shift],'scale(1 '+(1-.7*shift)+')');
    for (const {host,near} of flanks) {
      const source=(near?1:-1)*model.hip*.83;
      const cy=near ? -r*shift*1.75 : r*(1.9-1.6*shift);
      move(host,[w*.76-source,cy+model.rise*.34]);
    }
  };
}

// Reuse the authored head, ear, eye and tail masks and the original editable
// mark nodes. Only the lateral torso and articulated legs need a new drawing.
export function bindProfile(svg,pet) {
  const parts=Object.fromEntries([...svg.querySelectorAll('[data-part]')].map(n=>[n.dataset.part,n]));
  const prefix=parts.torso.querySelector('clipPath').id.slice(0,-6);
  const features=bindFeatures(parts,pet,prefix);
  const marks=[...svg.querySelectorAll('[data-mark]')];
  const model=structure(pet);
  const {faceScale,dog}=model;
  const head=parts.head, tail=parts['tail.base'];
  attr(svg,'viewBox','-44 -52 600 600');
  attr(svg,'data-profile','');
  const guides=svg.lastElementChild.localName==='path';
  svg.replaceChildren();
  const shadow=add(svg,'ellipse',{fill:c.ground,opacity:.16,cy:ground-3,ry:12});
  const frame=add(svg,'g',{});
  const root=part(frame,'root'), chest=part(frame,'chest'), pelvis=part(frame,'pelvis');
  const neck=part(frame,'neck');
  frame.append(tail);
  const legs=[];
  for (const near of [false,true]) {
    for (const front of [false,true]) {
      legs.push(bindLeg(frame,pet,model,front,near,marks,prefix+'-limb'+legs.length));
    }
  }
  const trunk=bindTrunk(frame,pet,model,marks,prefix+'-profile');
  frame.append(frame.querySelector('[data-part="haunch.L"]'),frame.querySelector('[data-part="shoulder.L"]'),head);
  for (const key of ['eye.L','eye.R','muzzle']) {
    const node=parts[key];
    attr(node,'transform','translate('+(key==='muzzle'?-14:-9)+' 0) '+node.getAttribute('transform'));
  }
  if (guides) add(svg,'path',{d:'M256 -24V465 M-32 401H544',stroke:c.deep_sage,
    'stroke-dasharray':'5 5',fill:'none'});
  return pose => {
    const body=skeleton(model,pose);
    const {chest:a,pelvis:b,head:h,angle,tailAngle}=body;
    const mid=(a[0]+b[0])/2;
    move(root,[mid,ground]);
    move(chest,a);
    move(pelvis,b);
    move(neck,[mix(a[0],h[0],.48),mix(a[1],h[1],.48)]);
    attr(shadow,'cx',mid-8);
    attr(shadow,'rx',Math.abs(b[0]-a[0])*.5+81+pose.fore*33);
    move(tail,[b[0]+8,b[1]-12],'rotate('+tailAngle+') scale('+(dog?.8:.93)+')');
    move(head,h,'rotate('+angle+') scale('+(faceScale*.97)+' '+faceScale+')');
    trunk(body,pose);
    legs.forEach((draw,i)=>draw(body.legs[i]));
    features(pose);
  };
}
