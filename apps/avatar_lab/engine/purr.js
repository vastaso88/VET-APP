// One four-second breath. A gently irregular train of pulses excites two
// low resonances, with a quiet band of filtered breath behind them.
export function purrSamples(rate) {
  const data = new Float32Array(rate*4);
  let seed=127, air=0, phase=0, low=0;
  for (let i=0;i<data.length;i++) {
    const t=i/rate, cycle=Math.PI*t;
    seed=(Math.imul(seed,1664525)+1013904223)>>>0;
    const noise=seed/2147483648-1;
    air+=Math.min(1,2700/rate)*(noise-air);
    low+=Math.min(1,400/rate)*(air-low);
    const breath=Math.sin(cycle);
    const frequency=25.1+1.9*breath+.55*Math.sin(13*t)+.32*Math.sin(33*t);
    phase+=frequency/rate;
    phase-=Math.floor(phase);
    const pulse=Math.exp(-phase*6);
    const tone=Math.sin(phase*19)+.62*Math.sin(phase*33)+.45*Math.sin(phase*52);
    const level=.28+.64*Math.abs(breath)+.08*breath;
    const fade=Math.min(1,t*20,(4-t)*20);
    data[i]=fade*level*(pulse*(tone*.48+.66*air)+.17*(air-low));
  }
  return data;
}

export function purrControl(button) {
  let context, gain;
  button.disabled=!window.AudioContext;
  button.onclick=async () => {
    if (!context) {
      context=new AudioContext();
      const samples=purrSamples(context.sampleRate);
      const source=context.createBufferSource();
      source.buffer=context.createBuffer(1,samples.length,context.sampleRate);
      source.buffer.copyToChannel(samples,0);
      source.loop=true;
      gain=context.createGain();
      gain.gain.value=0;
      source.connect(gain).connect(context.destination);
      source.start();
    }
    const on=button.ariaPressed!=='true';
    button.ariaPressed=String(on);
    if (on) await context.resume();
    else await context.suspend();
  };
  return amount => {
    if (gain) gain.gain.setTargetAtTime(amount*.44,context.currentTime,.032);
  };
}
