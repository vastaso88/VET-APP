import {actions,action} from '#lab/actions';
import {poses} from '#lab/posture';
import {bindProfile} from '#lab/profile';
import {clips, sample, smooth} from '#lab/motion';
import {bindRig, inspect, layers} from '#lab/rig';
import {icon} from '#lab/icons';

const $ = id => document.getElementById(id);
const guides = {bones:'Scheletro', anchors:'Ancoraggi', pivots:'Perni'};
const frame = 1/30;
const seconds = t => t.toFixed(2).replace('.',',');

export function createPlayer() {
  const reduced = matchMedia('(prefers-reduced-motion: reduce)');
  const options = Object.fromEntries([...Object.keys(guides),...Object.keys(layers)].map(k => [k,k in layers]));
  const clip = $('clip'), timeline = $('timeline'), play = $('play'), loop = $('loop');
  let playing = !reduced.matches, targets = [], time = 0, last, pending, visible = false;
  let transition, repeat = true;
  for (const [name,group] of [['Corpo intero',actions],['Da seduto',clips]]) {
    const section = document.createElement('optgroup');
    section.label = name;
    for (const [key,{label}] of Object.entries(group)) section.append(new Option(label,key));
    clip.add(section);
  }
  clip.value = 'idle';
  const duration = () => (actions[clip.value] ?? clips[clip.value]).duration;
  function bind(scene) {
    const active = clip.value in actions;
    if (scene.active === active) return;
    if (scene.apply) {
      const fresh = scene.original.cloneNode(true);
      scene.svg.replaceWith(fresh);
      scene.svg = fresh;
    }
    scene.active = active;
    scene.apply = (active ? bindProfile : bindRig)(scene.svg,scene.pet);
    scene.overlay = inspect(scene.svg,scene.pet,options);
  }
  function paint() {
    for (const scene of targets) {
      const species = scene.pet.species;
      bind(scene);
      const pose = (scene.active ? action : sample)(clip.value,time,species);
      if (transition) {
        const previous = transition[species];
        const weight = 1-smooth(transition.elapsed/.16);
        for (const key of Object.keys(pose)) pose[key] = previous[key]*weight;
      }
      scene.apply(pose);
      scene.overlay?.(pose);
      scene.pose = pose;
    }
    timeline.value = time;
    $('elapsed').textContent = seconds(time)+' / '+seconds(duration())+' s';
  }
  function tick(now) {
    pending = undefined;
    if (document.hidden || $('dialog').open || !visible || !playing) return;
    const dt = last == null ? 0 : (now-last)/1000 * Number($('speed').value);
    last = now;
    if (transition) {
      transition.elapsed += dt;
      if (transition.elapsed >= .16) transition = null;
    } else {
      time += dt;
      if (time >= duration()) {
        if (loop.ariaPressed === 'true') time %= duration();
        else { time = duration(); pause(); }
      }
    }
    paint();
    if (playing) pending = requestAnimationFrame(tick);
  }
  function sync() {
    cancelAnimationFrame(pending);
    last = undefined;
    if (playing && visible && !document.hidden && !$('dialog').open)
      pending = requestAnimationFrame(tick);
  }
  function update() {
    play.innerHTML = icon(playing ? 'pause' : 'play');
    play.title = playing ? 'Pausa' : 'Riproduci';
    play.setAttribute('aria-label',play.title);
    sync();
  }
  function pause() { playing = false; update(); }
  function seek(t) {
    pause();
    transition = null;
    time = Math.min(duration(),Math.max(0,t));
    paint();
  }
  play.onclick = () => {
    if (!playing && time >= duration()) seek(0);
    playing = !playing;
    update();
  };
  $('next').onclick = () => seek(time+frame);
  $('previous').onclick = () => seek(time-frame);
  timeline.oninput = () => seek(timeline.valueAsNumber);
  loop.onclick = () => {
    repeat = loop.ariaPressed !== 'true';
    loop.ariaPressed = String(repeat);
  };
  clip.onchange = () => {
    // Let the old gesture settle before starting even the shortest new gesture.
    transition = null;
    if (playing && !reduced.matches && time > 0 && clip.value in clips && targets[0]?.active === false) {
      const pose = targets[0].pose;
      transition = {elapsed:0, dog:pose, cat:pose};
      for (const target of targets) transition[target.pet.species] = target.pose;
    }
    time = 0;
    timeline.max = duration();
    // An isolated blink is a single demonstration, not a continuous rapid flash.
    loop.ariaPressed = String(clip.value !== 'blink' && repeat);
    paint();
    sync();
  };
  reduced.onchange = e => { if (e.matches) pause(); };
  document.addEventListener('visibilitychange',sync);
  new MutationObserver(sync).observe($('dialog'),{attributes:true,attributeFilter:['open']});
  const observer = new IntersectionObserver(entries => {
    visible = entries.at(-1).isIntersecting;
    sync();
  });
  timeline.max = duration();
  update();

  function overlay() {
    for (const scene of targets) scene.overlay = inspect(scene.svg,scene.pet,options);
    paint();
  }
  function mount(container,pets) {
    const drawings = container.querySelectorAll('#figure > svg, .study > svg');
    targets = pets.map((pet,i) => {
      const svg = drawings[i];
      return {svg,pet,original:svg.cloneNode(true)};
    });
    paint();
    observer.disconnect();
    observer.observe(container);
  }
  function fields() {
    const group = (title,items) => '<fieldset><legend>'+title+'</legend><div class="rig-list">'+
      Object.entries(items).map(([key,label]) =>
        '<label><input type="checkbox" data-inspect="'+key+'" '+(options[key] ? 'checked' : '')+'>'+
        label+'</label>').join('')+'</div></fieldset>';
    const stills = Object.entries(poses).map(([key,{label}])=>
      '<button class="outline" data-pose="'+key+'">'+label+'</button>').join('');
    return '<fieldset><legend>Vai alla posa</legend><div class="stills">'+stills+'</div></fieldset>'+
      group('Guide',guides) +
      '<p>I perni sono in terracotta, gli ancoraggi in verde. Un passo vale 1/30 di secondo.</p>' +
      group('Livelli visibili',Object.fromEntries(Object.entries(layers).map(([k,[name]]) => [k,name]))) +
      '<button class="outline" data-action="restore">Ripristina visibilità</button>';
  }
  function setOption(key,on) {
    if (key === 'restore') {
      for (const name in options) options[name] = name in layers;
    } else options[key] = on;
    overlay();
  }
  function showPose(key) {
    pause();
    clip.value = 'rest';
    clip.onchange();
    seek(poses[key].time);
  }
  return {mount, pause, fields, setOption, showPose};
}
