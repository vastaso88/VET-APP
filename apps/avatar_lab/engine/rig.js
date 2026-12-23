import {sit, suffix, direction} from '#lab/anatomy';
import {sides} from '#lab/spec';
import {colors, markColor, isDark} from '#lab/materials';
import {tailCurve, tailEnds, tailPoint} from '#lab/tail';

const svgNS = 'http://www.w3.org/2000/svg';
function element(parent, tag, attrs = {}) {
  const node = document.createElementNS(svgNS,tag);
  for (const [k,v] of Object.entries(attrs)) node.setAttribute(k,v);
  parent.append(node);
  return node;
}

function joint(node) {
  const rest = node.getAttribute('transform');
  return extra => node.setAttribute('transform',extra ? rest+' '+extra : rest);
}

function bindEye(parts, side, prefix, pet) {
  const dog = pet.species === 'dog';
  const id = suffix(side), mirror = direction(side);
  const lid = parts['lid'+id], pupil = parts['pupil'+id];
  const iris = pupil.previousElementSibling, shine = pupil.nextElementSibling;
  const mask = name => element(lid,'clipPath',{id:prefix+name+id});
  const clipped = (parent, name) => element(parent,'g',{'clip-path':'url(#'+prefix+name+id+')'});
  const aperture = element(mask('-lid'),'path');
  mask('-iris').append(iris.cloneNode(false));
  const eye = clipped(lid,'-lid');
  eye.append(iris);
  const gaze = clipped(eye,'-iris');
  const focus = element(gaze,'g');
  focus.append(pupil,shine);
  const patch = pet.coat.marks.some(m => m.shape === 'eye_patch' && m.side === side);
  const dark = isDark(patch ? markColor(pet.coat) : pet.coat.base);
  const crease = element(lid,'g',{fill:'none','stroke-linecap':'round'});
  const d = dog ? 'M-14 2 Q1 9 17 0' : 'M-17 2 Q0 9 18 -4';
  element(crease,'path',{d,stroke:dark ? colors.sage : colors.ink,'stroke-width':3.5});
  return ({gazeX,gazeY,blink}) => {
    const x = gazeX * (dog ? 4.8 : 7) * mirror;
    focus.setAttribute('transform','translate('+x+' '+gazeY*3+')');
    const gap = 23*(1-blink);
    aperture.setAttribute('d','M-25 '+(-gap)+' Q0 '+(9-gap)+' 25 '+(-gap-3)+
      ' L25 '+(gap-3)+' Q0 '+(9+gap)+' -25 '+gap+'Z');
    crease.setAttribute('opacity',Math.max(0,blink*2-1));
  };
}

function bindTail(base) {
  const shape = base.querySelector('clipPath path');
  const outline = [shape,...[...base.children].filter(n => n.localName === 'path')];
  const contrast = base.querySelector('[data-part="tail.tip"] path');
  const curve = tailCurve(shape.getAttribute('d'));
  const tipCurve = contrast && tailCurve(contrast.getAttribute('d'));
  return ({sweep,tip}) => {
    const d = curve(sweep,tip);
    for (const path of outline) path.setAttribute('d',d);
    if (contrast) contrast.setAttribute('d',tipCurve(sweep,tip));
  };
}

// Bind once per full-size drawing. All transforms start from the rest pose, so
// reverse stepping, seeking and swapping a coat do not accumulate drift.
export function bindRig(svg, pet) {
  const parts = Object.fromEntries([...svg.querySelectorAll('[data-part]')].map(n => [n.dataset.part,n]));
  const prefix = parts.torso.querySelector('clipPath').id.slice(0,-6);
  const dog = pet.species === 'dog';
  const {rise,headScale} = sit(pet);
  // Reserve the entire ear swing at mount time. Grow the frame continuously
  // with the proportion sliders and leave the floor margin unchanged.
  const pad = Math.max(0,rise + headScale * (dog ? 135 : 144) - 452);
  if (pad) svg.setAttribute('viewBox',[-pad/2,-pad,512+pad,512+pad].join(' '));
  const head = joint(parts.head), torso = joint(parts.torso);
  const collar = parts.collar && joint(parts.collar);
  const features = bindFeatures(parts,pet,prefix);
  let last = {};
  return pose => {
    const {breath,tilt} = pose;
    const angle = tilt * (dog ? 13 : 10);
    if (last.breath !== breath) {
      const expansion = breath && 'scale('+(1+.026*breath)+' '+(1+.016*breath)+')';
      torso(expansion);
      collar?.(expansion);
    }
    if (last.tilt !== tilt || last.breath !== breath)
      head((angle || breath) && 'translate(0 '+(-3*breath)+') rotate('+angle+' 0 42)');
    features(pose);
    last = pose;
  };
}

export function bindFeatures(parts,pet,prefix) {
  const dog = pet.species === 'dog';
  const eyes = sides.map(side => bindEye(parts,side,prefix,pet));
  const ears = sides.map(side => {
    const rotate = joint(parts['ear'+suffix(side)]);
    const {shape} = pet.ears[side];
    const amplitude = {drop:-12, folded:9, upright:14, high:16, round:17, short:15}[shape];
    return (pose,angle) => {
      const turn = amplitude * direction(side) * pose[side] - (shape === 'drop' ? angle*.52 : 0);
      rotate(turn && 'rotate('+turn+')');
    };
  });
  const tail = bindTail(parts['tail.base']);
  let last = {};
  return pose => {
    const {tilt,left,right,blink,gazeX,gazeY,sweep,tip} = pose;
    const angle = tilt * (dog ? 13 : 10);
    if (last.left !== left || last.right !== right || last.tilt !== tilt)
      ears.forEach(ear => ear(pose,angle));
    if (last.blink !== blink || last.gazeX !== gazeX || last.gazeY !== gazeY)
      eyes.forEach(eye => eye(pose));
    if (last.sweep !== sweep || last.tip !== tip) tail(pose);
    last = pose;
  };
}

export const layers = {
  head:['Testa','[data-part="head"]'],
  ears:['Orecchie','[data-part^="ear."]'],
  eyes:['Occhi','[data-part^="eye."]'],
  muzzle:['Muso','[data-part="muzzle"]'],
  torso:['Busto','[data-part="torso"],[data-part="collar"]'],
  legs:['Zampe','[data-part^="shoulder."],[data-part^="haunch."]'],
  tail:['Coda','[data-part="tail.base"]'],
  marks:['Macchie','[data-mark]']
};

export function inspect(svg, pet, options) {
  for (const [key,[,selector]] of Object.entries(layers)) {
    for (const el of svg.querySelectorAll(selector)) el.style.visibility = options[key] ? '' : 'hidden';
  }
  svg.querySelector('[data-overlay]')?.remove();
  if (!options.bones && !options.anchors && !options.pivots) return;
  const overlay = element(svg,'g',{'data-overlay':'','pointer-events':'none'});
  const nodes = [];
  function add(name,parent,pivot = false, offset = () => [0,0], part = name) {
    const source = svg.querySelector('[data-part="'+part+'"]');
    const anchor = (pivot ? options.pivots : options.anchors);
    const line = parent && options.bones && element(overlay,'line',{
      stroke:colors.nose,'stroke-width':2.5
    });
    const dot = anchor && element(overlay,'circle',{
      r:pivot ? 6 : 4,fill:pivot ? colors.nose : colors.line,stroke:colors.paper,'stroke-width':2
    });
    nodes.push({source,offset,name,parent,line,dot});
  }
  add('root');
  add('pelvis','root',true);
  add('chest','pelvis');
  add('neck','chest');
  add('pivot','neck',true,() => [0,42],'head');
  add('head','pivot');
  add('muzzle','head');
  for (const id of ['.L','.R']) {
    add('ear'+id,'head',true);
    add('eye'+id,'head');
    add('shoulder'+id,'chest');
    add('haunch'+id,'pelvis');
    if (svg.hasAttribute('data-profile')) {
      add('elbow'+id,'shoulder'+id,true);
      add('paw'+id,'elbow'+id);
      add('knee'+id,'haunch'+id,true);
      add('hock'+id,'knee'+id,true);
      add('hindPaw'+id,'hock'+id);
    } else {
      add('paw'+id,'shoulder'+id);
      add('hindPaw'+id,'haunch'+id);
    }
  }
  if (pet.tail.shape!=='absent') add('tail.base','pelvis',true);
  if (!svg.hasAttribute('data-small')) {
    add('tail.mid','tail.base',true,tailPoint(129,-38),'tail.base');
    add('tail.tip','tail.mid',false,tailPoint(...tailEnds[pet.tail.shape]),'tail.base');
  } else if (pet.tail.shape==='thread') {
    add('tail.mid','tail.base',true,()=>[100,16],'tail.base');
    add('tail.tip','tail.mid',false,()=>[117,-76],'tail.base');
  }
  return ({sweep,tip}) => {
    // Read the live hierarchy only when the inspector is active.
    const inverse = svg.getCTM().inverse();
    const points = {};
    for (const {source,offset,name} of nodes) {
      const point = new DOMPoint(...offset(sweep,tip));
      points[name] = point.matrixTransform(inverse.multiply(source.getCTM()));
    }
    for (const {name,parent,line,dot} of nodes) {
      const {x,y} = points[name];
      if (dot) {
        dot.setAttribute('cx',x);
        dot.setAttribute('cy',y);
      }
      if (line) {
        line.setAttribute('x1',points[parent].x);
        line.setAttribute('y1',points[parent].y);
        line.setAttribute('x2',x);
        line.setAttribute('y2',y);
      }
    }
  };
}
