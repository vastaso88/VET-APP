// Absolute SVG path commands, y down. Paired parts are authored facing +x.
export const heads = {
  wedge: 'M0 -63 C51 -63 78 -40 80 2 Q81 27 52 43 L20 61 Q0 70 -20 61 L-52 43 Q-81 27 -80 2 C-78 -40 -51 -63 0 -63Z',
  round: 'M0 -70 C60 -70 98 -43 98 7 C98 50 51 73 0 73 S-98 50 -98 7 C-98 -43 -60 -70 0 -70Z',
  tufted: 'M0 -75 C56 -75 93 -58 101 -12 L108 12 L97 9 L115 36 L99 34 L107 51 L81 48 Q74 60 41 73 L43 65 Q0 86 -43 65 L-41 73 Q-74 60 -81 48 L-107 51 L-99 34 L-115 36 L-97 9 L-108 12 L-101 -12 C-93 -58 -56 -75 0 -75Z'
};
const shaggy = {
  wedge: 'M0 -63 C51 -63 78 -40 80 2 L92 29 L78 24 L86 40 L52 43 L20 61 Q0 70 -20 61 L-52 43 L-86 40 L-78 24 L-92 29 L-80 2 C-78 -40 -51 -63 0 -63Z',
  round: 'M0 -70 C60 -70 98 -43 98 7 L106 25 L94 22 L99 39 L83 36 Q53 73 0 73 Q-53 73 -83 36 L-99 39 L-94 22 L-106 25 L-98 7 C-98 -43 -60 -70 0 -70Z'
};
export const skull = (shape, long) => (long && shaggy[shape]) || heads[shape];

export function ear({shape, notch}) {
  const edge = notch ? 'L31 -36 L20 -31 L31 -26' : 'L31 -26';
  switch (shape) {
    case 'high': return {
      outer: 'M-39 -16 Q-14 -59 17 -83 Q26 -90 28 -78 Q33 -56 31 -38 ' + edge + ' Q31 4 25 31Z',
      inner: 'M-21 -20 Q-4 -46 17 -65 Q24 -29 17 2Z'
    };
    case 'round': return {
      outer: 'M-40 -17 Q-9 -64 16 -62 Q31 -60 31 -39 ' + edge + ' Q31 9 26 31Z',
      inner: 'M-22 -21 Q-4 -45 11 -46 Q22 -42 15 1Z'
    };
    case 'short': return {
      outer: 'M-42 -14 Q-12 -54 23 -65 Q31 -66 31 -39 ' + edge + ' L29 28Z',
      inner: 'M-20 -21 Q-1 -40 18 -48 L15 0Z'
    };
  }
}

export const tails = {
  slim: {
    path: 'M0 -12 C125 11 157 -22 130 -97 C124 -115 143 -121 151 -105 C194 -10 145 50 0 31Z',
    tip: 'M105 -78 Q141 -88 172 -75 L171 -140 H100Z'
  },
  curved: {
    path: 'M0 -22 C110 10 151 -28 115 -79 C95 -109 124 -132 145 -109 C220 -22 151 68 0 28Z',
    tip: 'M96 -61 Q130 -81 179 -77 L170 -143 H88Z'
  },
  plume: {
    path: 'M0 -29 Q67 -18 88 -49 L79 -48 Q99 -65 95 -93 Q94 -112 82 -124 L95 -120 Q86 -139 69 -146 C95 -168 131 -147 146 -113 L150 -125 Q166 -96 158 -52 L166 -59 Q165 -3 122 13 L132 16 Q97 38 0 25Z',
    tip: 'M55 -78 Q87 -111 176 -103 L164 -170 H52Z'
  }
};

export function torso({rise: r, hip: h, shoulder: s}, long) {
  const t = long ? s - 6 : s;
  const y = 93-r;
  // Interpolate the haunch controls in the remaining space below the tufts.
  const start = y + (long ? 34 : 0);
  const z = start + (-67 - start) * .32;
  const round = start + (-67 - start) * .54;
  const right = long ? `l9 23 -10 -4 6 22 -11 -7` : '';
  const left = long ? `l11 7 -6 -22 10 4 -9 -23` : '';
  return `M0 ${14-r} Q${s*.95} ${13-r} ${s} ${y} ${right}
    C${t+4} ${z} ${h} ${round} ${h} -67 Q${h} -6 ${h*.64} -6
    H${-h*.64} Q${-h} -6 ${-h} -67
    C${-h} ${round} ${-t-4} ${z} ${-t} ${start} ${left}
    Q${-s*.95} ${13-r} 0 ${14-r}Z`;
}

export function foreleg({paw: w, rise}, long) {
  const y = 115 - rise;
  return legLines({paw: w, rise}, long) + ` Q0 ${y-17} ${-w*.5} ${y+37}Z`;
}

// Only the lower leg has a visible outline. The shoulder blends into the trunk.
export function legLines({paw: w, rise}, long) {
  const y = 115-rise;
  const edge = long ? `L${w*.84} -64 l7 11 -7 -2 5 13 -7 -3` : '';
  return `M${-w*.5} ${y+37} Q${-w*1.1} ${y/2} ${-w*.79} -29
    C${-w*.79} -20 ${-w*1.04} -19 ${-w} -9 Q${-w} 0 ${-w*.51} 0
    H${w*.63} Q${w*1.17} 0 ${w*1.1} -12 Q${w*1.07} -21 ${w*.76} -26
    ${edge} Q${w} ${y*.72} ${w*.65} ${y}`;
}

export const bibs = {
  slim: 'M-30 -30 Q-40 24 -14 46 L-19 41 L0 77 L18 40 L14 45 Q40 17 30 -30Z',
  ruff: 'M-76 -53 Q-85 -4 -66 14 L-77 9 Q-73 32 -39 48 L-46 46 L-17 69 L-19 61 L0 82 L20 60 L17 69 L46 46 L39 48 Q73 32 77 9 L66 14 Q85 -4 76 -53Z'
};
export const blazes = {
  thin: 'M-3 -74 Q-2 2 -12 23 C-20 25 -30 51 -13 72 H13 C30 51 20 25 12 23 Q2 2 3 -74Z',
  wide: 'M-8 -84 Q-5 -3 -28 23 Q-42 45 -56 63 L0 87 L56 63 Q42 45 28 23 Q5 -3 8 -84Z'
};
// Local correction region, host, anchor and neutral patch geometry.
export function regions({eye, hip, width, paw, rise}) {
  return {
    eye_patch: {host: 'head', x: eye, y: 1, w: width, h: 110,
      path: 'M-23 -87 C-43 -52 -32 -23 -29 4 C-26 44 31 44 43 15 Q65 -21 44 -82Z'},
    half_muzzle: {host: 'head', x: eye*.83, y: 35, w: width, h: 90,
      path: 'M-32 59 Q-42 11 -24 -2 C-9 -16 22 -6 33 -33 Q41 -48 88 -45 L86 62Z'},
    flank_oval: {host: 'pelvis', x: hip*.83, y: -rise*.34, w: hip, h: rise*.54,
      path: 'M-28 -29 C-15 -69 52 -74 59 -17 C69 38 32 70 -4 51 Q-46 28 -28 -29Z'},
    sock: {host: 'paw', x: 0, y: -16, w: paw*2, h: 86,
      path: 'M-54 -12 C-12 -7 -10 -27 13 -18 Q33 -10 54 -25 V46 H-54Z'}
  };
}
