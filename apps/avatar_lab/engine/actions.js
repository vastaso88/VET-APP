import {restPose} from '#lab/posture';

export const actions = {
  rest:{label:'Sonnellino',duration:10.4}
};

export function action(key,t,species) {
  if (key==='rest') return restPose(t);
  throw Error('Azione sconosciuta');
}
