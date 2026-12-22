import {sit, direction, suffix} from '#lab/anatomy';
import {skull, ear, tails, torso, foreleg, legLines, regions, bibs, blazes} from '#lab/geometry';
import {colors as c, inverse, path, line, surface} from '#lab/materials';
import {sides, markKey} from '#lab/spec';

const pair = draw => sides.map(side => draw(side, suffix(side), direction(side))).join('');
const group = (name, transform, content) =>
  `<g data-part="${name}" transform="${transform}">${content}</g>`;

function eye(tone, small, d) {
  const lid = 'M-19 2 Q-6 -17 20 -7 Q7 16 -14 8Z';
  return path(lid, c[tone], `stroke="${c.ink}" stroke-width="${small ? 5 : 3}"`) +
    `<ellipse data-part="pupil.${d < 0 ? 'R' : 'L'}" cx="-1" rx="${small ? 6 : 4.7}" ry="9" fill="${c.ink}"/>` +
    (small ? '' : `<circle cx="${-1-3*d}" cy="-4" r="2.1" fill="${c.paper}"/>`);
}

function muzzle(small) {
  const mouth = 'M0 5 V11 Q-6 18 -15 14 M0 11 Q6 18 15 14';
  return (small ? '' : line(mouth, c.inside, 2.4)) +
    path('M-9 -2 Q0 -5 9 -2 Q10 0 2 6 Q0 8 -2 6 Q-10 0 -9 -2Z', c.nose) +
    (small ? '' : pair((_, id, d) => group('whiskers' + id, `scale(${d} 1)`,
      line('M32 1 Q68 -7 104 0 M34 7 Q73 7 96 20 M35 13 Q60 17 75 29', c.inside, 1.6) +
      line('M16 3 h.2 M24 1 h.2 M21 9 h.2', c.deep_sage, 3))));
}

// A caller provides a distinct internal prefix for each instance in one DOM.
export function render(cat, prefix, {portrait = false, size = 512, guides = false} = {}) {
  const rig = sit(cat);
  const {hip, rise, stance, paw, headScale, anchors} = rig;
  const {base, bib, blaze, marks} = cat.coat;
  const long = cat.fur === 'long', small = portrait && size <= 52;
  const opposite = inverse(base), patches = regions(rig);
  const joint = (name, content, scale = 1) =>
    group(name, `translate(${anchors[name].join(' ')}) scale(${scale})`, content);
  const skin = (name, shape, content, tone = base, outline) =>
    surface(prefix + '-' + name, shape, tone, content, small, outline);

  function spots(host, onlySide) {
    return marks.filter(m => patches[m.shape].host === host && (!onlySide || onlySide === m.side))
      .map(m => {
        const {x, y, w, h, path: contour} = patches[m.shape];
        const d = direction(m.side), s = m.scale / 100;
        // The paw's parent is already reflected. Keep positive x screen-right.
        const mirror = onlySide ? d : 1;
        const tx = (d*x + m.x*w/100) * mirror;
        const ty = y + m.y*h/100;
        return `<g data-mark="${markKey(m)}" data-width="${w}" data-height="${h}"
          transform="translate(${tx} ${ty}) scale(${s*d*mirror} ${s})">${path(contour, opposite)}</g>`;
      }).join('');
  }

  function face() {
    const ears = pair((side, id, d) => {
      const {inner, outer} = ear(cat.ears[side]);
      return joint('ear' + id, group('auricle' + id, `scale(${d} 1)`,
        skin('ear' + id, outer, small ? '' : path(inner, base === 'ink' ? c.inside : c.sage))));
    });
    const eyes = pair((side, id, d) =>
      joint('eye' + id, group('lid' + id, `scale(${d} 1)`, eye(cat.eyes[side], small, d))));
    return ears + skin('skull', skull(cat.head, long),
      (blaze === 'none' ? '' : path(blazes[blaze], opposite)) + spots('head')) +
      eyes + joint('muzzle', muzzle(small));
  }

  function body() {
    const {shape, tone, tip} = cat.tail;
    const tail = joint('tail.base', skin('tail', tails[shape].path,
      tip === 'solid' ? '' : group('tail.tip', 'translate(0 0)', path(tails[shape].tip, inverse(tone))), tone));
    const legs = pair((side, id, d) => {
      const contours = line('M-6 0 Q-8 -7 -5 -10 M6 0 Q4 -7 7 -10', c.inside, 1.8);
      return joint('shoulder' + id, joint('paw' + id, group('foreleg' + id, `scale(${d} 1)`,
        skin('leg' + id, foreleg(rig, long), spots('paw', side) + contours, base, legLines(rig, long)))));
    });
    const back = pair((_, id, d) => joint('haunch' + id, joint('hindPaw' + id,
      group('toes' + id, `scale(${d} 1)`, path(`M${-paw} -27 Q${paw} -33 ${paw} -9 Q${paw} 0 ${paw*.56} 0 H${-paw}Z`, c[base]) +
        line(`M${paw*.57} -1 q1 -6 -3 -9`, c.inside, 1.8)))));
    const gap = stance - paw*.79;
    const separation = path(`M0 -63 Q${gap*.5} -23 ${gap+2} 0 H${-gap-2} Q${-gap*.5} -23 0 -63Z`, c.ground, 'opacity=".47"');
    const chest = bib === 'none' ? '' : group('bib', `translate(0 ${80-rise}) scale(${Math.min(rig.shoulder/78,1)} 1)`, path(bibs[bib], opposite));
    const skinBody = group('torso', 'translate(0 68)', skin('trunk', torso(rig, long),
      spots('pelvis') + separation));
    const head = joint('neck', joint('head', face(), headScale));
    const collar = chest && group('collar', `translate(0 ${rise-80})`,
      `<g clip-path="url(#${prefix}-trunk)">${chest}</g>`);
    return joint('pelvis', tail + skinBody + back + joint('chest', legs + collar + head));
  }

  const scale = portrait ? (small ? 233 : 255) : 512;
  const frame = portrait ? `${-scale/2} ${-scale/2-14} ${scale} ${scale}` : '0 0 512 512';
  const shadow = `<ellipse cx="273" cy="461" rx="${hip+66}" ry="13" fill="${c.ground}" opacity=".16"/>`;
  const content = portrait ? group('head', 'translate(0 0)', face()) :
    shadow + joint('root', body());
  const axes = guides ? `<path d="M256 20V480 M48 464H464 M100 ${464-rise}h312" stroke="${c.deep_sage}" stroke-dasharray="5 5" fill="none"/>` : '';
  return `<svg xmlns="http://www.w3.org/2000/svg" viewBox="${frame}" aria-hidden="true">${content}${axes}</svg>`;
}
