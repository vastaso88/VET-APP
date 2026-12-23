// Relative frequencies for quiet, exploratory and energetic behaviour.
export const temperaments = ['Tranquillo','Curioso','Vivace'];
const weights = {
  watch:   [5,4,2],
  walk:    [4,5,4],
  run:     [1,3,6],
  jump:    [1,3,5],
  groom:   [5,4,2],
  play:    [2,4,6],
  stretch: [4,2,2],
  roll:    [2,3,4],
  cuddle:  [5,3,2],
  rest:    [4,2,1]
};
const intense = key => key==='run' || key==='jump';

export function createDirector(random=Math.random) {
  const recent=[];
  return function next(species,temperament,called=false) {
    const choices=[];
    let total=0;
    for (const [key,frequencies] of Object.entries(weights)) {
      if (recent.includes(key) || (intense(key) && intense(recent.at(-1)))) continue;
      if (!recent.length && !['walk','run','jump','groom','play'].includes(key)) continue;
      const favourite={dog:'play',cat:'groom',rabbit:'walk',rodent:'roll'}[species];
      total+=frequencies[temperament]*(key===favourite?1.5:1);
      choices.push({key,limit:total});
    }
    const draw=random()*total;
    const key=called ? 'watch' : choices.find(item=>draw<item.limit).key;
    recent.push(key);
    if (recent.length>3) recent.shift();
    const rate=key==='watch' ? .7+.52*random() : .92+.16*random();
    return {key,rate};
  };
}
