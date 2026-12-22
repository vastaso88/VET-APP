import {smooth} from '#lab/motion';

// Each pair of Bézier coordinates is bound once, including those of the coat mask.
// Only the absolute commands used by the tail catalogue are supported.
function pivot(x, y, angle, cx, cy) {
  const c = Math.cos(angle), s = Math.sin(angle);
  return [cx+(x-cx)*c-(y-cy)*s, cy+(x-cx)*s+(y-cy)*c];
}

export function tailPoint(x,y) {
  const baseWeight = smooth((x-5)/95);
  const tipWeight = smooth((x-5)/45) * smooth((-y-8)/65);
  return (sweep, tip) => {
    const [u,v] = pivot(x,y,-.33*tipWeight*tip,129,-38);
    return pivot(u,v,-.265*baseWeight*sweep,0,0);
  };
}

export function tailCurve(path) {
  const commands = [];
  let x = 0, y = 0;
  for (const [,cmd,values] of path.matchAll(/([A-Za-z])([^A-Za-z]*)/g)) {
    const points = values.trim() ? values.trim().split(/\s+/).map(Number) : [];
    const size = {M:2,L:2,Q:4,C:6,H:1,V:1,Z:0}[cmd];
    if (points.length !== size || !points.every(Number.isFinite)) throw Error('Curva non supportata');
    if (cmd === 'H') points.push(y);
    if (cmd === 'V') points.unshift(x);
    commands.push(cmd === 'H' || cmd === 'V' ? 'L' : cmd);
    for (let i=0; i<points.length; i+=2) {
      x = points[i];
      y = points[i+1];
      commands.push(tailPoint(x,y));
    }
  }
  return (sweep, tip) => {
    if (!sweep && !tip) return path;
    return commands.map(part => {
      if (typeof part === 'string') return part;
      const [u,v] = part(sweep,tip);
      return u.toFixed(2) + ' ' + v.toFixed(2);
    }).join(' ');
  };
}

// Interior landmarks for the inspector in the same local space as the curve.
export const tailEnds = {
  slim:[140,-101], curved:[128,-98], plume:[100,-134],
  saber:[160,-94], curl:[94,-75], feather:[143,-114]
};
