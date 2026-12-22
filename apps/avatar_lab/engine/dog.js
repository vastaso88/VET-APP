// dog.1 · paired parts face +x. The nose and eyes have their own local frames.
import {colors as c, line, path} from '#lab/materials';

export const heads = {
  tapered: 'M0 -79 Q64 -79 74 -24 C84 21 55 31 44 61 Q38 83 0 86 Q-38 83 -44 61 C-55 31 -84 21 -74 -24 Q-64 -79 0 -79Z',
  broad: 'M0 -70 C67 -70 88 -54 92 -6 Q94 8 87 28 C83 65 64 72 26 70 Q0 81 -26 70 C-64 72 -83 65 -87 28 Q-94 8 -92 -6 C-88 -54 -67 -70 0 -70Z',
  shepherd: 'M0 -84 C60 -84 82 -60 92 -7 Q99 23 70 40 L44 71 Q30 86 0 86 Q-30 86 -44 71 L-70 40 Q-99 23 -92 -7 C-82 -60 -60 -84 0 -84Z'
};

export function skull(shape, long) {
  if (!long) return heads[shape];
  if (shape === 'tapered') return 'M0 -79 Q68 -79 74 -20 L88 17 L76 13 L82 36 L58 28 L38 73 Q0 99 -38 73 L-58 28 L-82 36 L-76 13 L-88 17 L-74 -20 Q-68 -79 0 -79Z';
  if (shape === 'broad') return 'M0 -76 C70 -76 92 -44 96 4 L109 26 L97 22 L99 43 L80 40 L73 55 Q0 98 -73 55 L-80 40 L-99 43 L-97 22 L-109 26 L-96 4 C-92 -44 -70 -76 0 -76Z';
  return 'M0 -84 C64 -84 82 -60 92 -7 L106 19 L92 13 L103 41 L84 37 L87 54 L66 45 L41 72 Q0 101 -41 72 L-66 45 L-87 54 L-84 37 L-103 41 L-92 13 L-106 19 L-92 -7 C-82 -60 -64 -84 0 -84Z';
}

export function ear({shape, notch}) {
  if (shape === 'drop') return {
    outer: 'M-28 -18 Q9 -33 27 -9 C49 18 61 26 65 54 ' +
      (notch ? 'l-10 4 11 5 ' : '') +
      'Q70 97 43 112 Q25 123 16 104 C-4 60 17 20 -28 -18Z',
    crease: 'M0 -8 C33 12 16 79 35 89'
  };
  if (shape === 'folded') return {
    outer: 'M-36 -14 Q-11 -64 9 -58 Q27 -53 53 -11 ' +
      (notch ? 'l-10 0 6 9 ' : '') +
      'Q49 12 27 33 Q14 39 13 21 Q10 -9 -6 -21Z',
    crease: 'M-6 -21 Q12 -43 34 -29'
  };
  return {
    outer: 'M-35 -7 C-12 -67 29 -85 40 -60 Q46 -48 45 -37 ' +
      (notch ? 'L34 -31 L45 -25 ' : '') +
      'Q42 1 17 43Z',
    inner: 'M-12 -11 Q6 -48 26 -50 Q35 -24 14 12Z'
  };
}

export function eye(tone, small, d) {
  const pupil = small ? 8 : 8.6;
  return (small ? '' : line('M-14 -20 Q-2 -28 13 -21', c.inside, 4)) +
    path(small ? 'M-19 4 Q-14 -22 13 -13 Q20 -9 20 2 Q7 19 -14 11Z' :
      'M-15 3 Q-9 -17 11 -9 Q16 -6 18 0 Q7 13 -10 8Z', c[tone],
      `stroke="${c.ink}" stroke-width="3"`) +
    `<circle data-part="pupil.${d < 0 ? 'R' : 'L'}" cx="-1" r="${pupil}" fill="${c.ink}"/>
     <circle cx="${-1-3*d}" cy="-4" r="${small ? 4 : 3.2}" fill="${c.paper}"/>`;
}

export function muzzle(small, shape) {
  const broad = shape === 'broad';
  const rim = broad
    ? 'M-31 -13 Q-61 -3 -48 24 Q-33 38 0 25 Q33 38 48 24 Q61 -3 31 -13'
    : 'M-22 -18 Q-45 -1 -34 18 Q-24 30 0 19 Q24 30 34 18 Q45 -1 22 -18';
  const mouth = broad ? 'M0 10 V25 M-21 34 Q0 39 21 34' : 'M0 10 V19 M-16 29 Q0 33 16 29';
  const nose = 'M-21 -6 C-20 -15 20 -15 21 -6 Q21 6 5 12 Q0 14 -5 12 Q-21 6 -21 -6Z';
  return (small ? '' : line(rim, c.inside, 2.2) + line(mouth, c.inside, 2.6)) +
    path(nose, c.ink, `stroke="${c.sage}" stroke-width="${small ? 5 : 2}"`) +
    (small ? '' : line('M-12 -5 Q-5 -9 6 -7', c.inside, 3) +
      line('M-17 1 l5 2 M17 1 l-5 2', c.line, 4));
}

export const tails = {
  saber: {
    path: 'M0 -23 C74 -7 119 3 154 -98 Q158 -110 165 -104 Q172 -99 168 -79 C149 23 104 43 0 29Z',
    tip: 'M115 -66 Q140 -54 188 -61 V-130 H115Z'
  },
  curl: {
    path: 'M0 -21 Q127 8 130 -72 C133 -113 88 -104 98 -72 Q102 -59 91 -62 C48 -79 79 -157 138 -127 C196 -98 169 56 0 29Z',
    tip: 'M61 -147 L121 -125 Q114 -109 121 -87 L105 -47 H41Z'
  },
  feather: {
    path: 'M0 -27 C86 -21 116 -33 126 -99 Q132 -124 157 -138 L155 -125 L173 -134 Q165 -116 168 -95 L177 -104 Q175 -37 146 -19 L156 -23 Q144 3 111 14 L121 15 Q95 38 0 29Z',
    tip: 'M86 -74 L122 -61 L119 -72 L147 -56 L144 -66 L183 -46 V-160 H94Z'
  }
};

export const blazes = {
  thin: 'M-6 -90 C-5 -44 -2 -3 -13 21 Q-47 41 -30 67 L-14 97 H14 L30 67 Q47 41 13 21 C2 -3 5 -44 6 -90Z',
  wide: 'M-19 -92 Q-6 -39 -16 3 C-25 31 -55 30 -47 68 L-28 97 H28 L47 68 C55 30 25 31 16 3 Q6 -39 19 -92Z'
};
export const bibs = {
  slim: 'M-39 -42 C-50 13 -26 45 0 92 C26 45 50 13 39 -42Z',
  ruff: 'M-86 -47 Q-88 -12 -71 18 L-80 14 Q-75 40 -45 57 L-51 49 L-17 81 L-19 71 L0 94 L19 71 L17 81 L51 49 L45 57 Q75 40 80 14 L71 18 Q88 -12 86 -47Z'
};

// The chest is wider than the neck. Long guard hairs flank the shoulders.
export function torso({rise, hip: h, shoulder: s, width, headScale}, long) {
  const y = 110 - rise;
  const n = Math.min(s*.63, width*headScale*.62);
  const top = 29 - rise;
  const mid = (y-67)/2;
  const t = long ? 12 : 0;
  const right = long ? 'l10 15 -11 -4 7 19 -6 -5' : '';
  const left = long ? 'l6 5 -7 -19 11 4 -10 -15' : '';
  return `M0 ${top} L${n} ${top}
    C${n} ${top+39} ${s} ${y-56} ${s} ${y-t} ${right}
    C${s} ${mid} ${h} ${mid-6} ${h} -64 Q${h} -6 ${h*.65} -6
    H${-h*.65} Q${-h} -6 ${-h} -64
    C${-h} ${mid-6} ${-s} ${mid} ${-s} ${y-t+(long?25:0)} ${left}
    C${-s} ${y-56} ${-n} ${top+39} ${-n} ${top}Z`;
}

export function legLines({paw: w, rise}, long) {
  const y = 111 - rise;
  const edge = long ? 'l4 4 -3 -13 6 5 -6 -18' : '';
  return `M${-w*.56} ${y*.67} Q${-w*.87} ${y*.54} ${-w*.73} -32
    Q${-w*1.35} -5 ${-w*.6} 0 H${w*.65}
    Q${w*1.2} -1 ${w*1.12} -13 Q${w} -25 ${w*.65} -30
    L${w*.75} -39 ${edge} Q${w*1.1} ${y*.68} ${w*.86} ${y}`;
}
export function foreleg(rig, long) {
  return legLines(rig,long) + 'Z';
}
