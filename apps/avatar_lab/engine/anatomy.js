import {standard, sides} from '#lab/spec';

// sit, front view. Distances are in the parent's unscaled local coordinates.
const bodies = {
  slender: {rise: 303, hip: 93, shoulder: 57, stance: 26, paw: 23},
  compact: {rise: 248, hip: 116, shoulder: 83, stance: 33, paw: 28},
  stocky:  {rise: 266, hip: 139, shoulder: 95, stance: 38, paw: 33}
};
const skulls = {
  wedge:  {width: 80, eye: 34, ear: 51},
  round:  {width: 98, eye: 40, ear: 62},
  tufted: {width: 112, eye: 43, ear: 67}
};
export const direction = side => side === 'right' ? -1 : 1;
export const suffix = side => side === 'right' ? '.R' : '.L';

export function sit(cat) {
  const p = cat.proportions ?? standard;
  const body = bodies[cat.body];
  const skull = skulls[cat.head];
  const rise = body.rise * p.height / 100;
  const hip = body.hip * p.width / 100;
  const shoulder = body.shoulder * p.width / 100;
  const stance = body.stance * p.width / 100;
  const headScale = p.head / 100;
  const anchors = {root: [256, 464], pelvis: [0, -68], chest: [0, 68 - rise + 80],
    neck: [0, -30], head: [0, -50], muzzle: [0, 28], 'tail.base': [hip * .44, 29]};
  for (const side of sides) {
    const d = direction(side), id = suffix(side);
    anchors['ear' + id] = [d * skull.ear, -34];
    anchors['eye' + id] = [d * skull.eye, 4];
    anchors['haunch' + id] = [d * hip * .65, 0];
    anchors['hindPaw' + id] = [d * hip * .03, 63];
    anchors['shoulder' + id] = [d * stance, 35];
    anchors['paw' + id] = [0, rise - 115];
  }
  return {anchors, ...skull, hip, rise, shoulder, stance, paw: body.paw, headScale};
}
