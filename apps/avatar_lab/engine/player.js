import {purrControl} from '#lab/purr';
import {actions,action} from '#lab/actions';
import {poses} from '#lab/posture';
import {bindProfile} from '#lab/profile';
import {clips, sample, smooth} from '#lab/motion';
import {bindRig, inspect, layers} from '#lab/rig';
import {createDirector,temperaments} from '#lab/director';
import {isSmall} from '#lab/spec';
import {bindSmall,smallPose} from '#lab/small-motion';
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
  const nextAction=createDirector();
  let temperament=1, automatic=playing, rate=1;
  clip.value='idle';
  function choose(called=false) {
    const choice=nextAction(targets[0]?.pet.species ?? 'dog',temperament,called);
    clip.value=choice.key;
    rate=choice.rate;
  }

  const sound = purrControl($('sound'));
  function labels() {
    const cats = targets.filter(scene=>scene.pet.species==='cat').length;
    const count=targets.filter(scene=>isSmall(scene.pet.species)).length;
    const mixed=count>0 && count<targets.length;
    const label=cats===0?'Coccole':cats===targets.length?'Fusa':'Fusa e coccole';
    const titles=mixed ? {roll:'Rotola / annusa',cuddle:'Pausa',play:'Gioco / esplorazione'} :
      count ? {roll:'Annusa',cuddle:'Rosicchia',play:'Esplora',walk:targets.every(t=>t.pet.species==='rabbit')?'Saltelli':'Passo'} :
      {cuddle:label};
    for (const name of ['roll','cuddle','play','walk','tail_flick'])
      clip.querySelector('[value='+name+']').textContent=titles[name] ?? (actions[name]??clips[name]).label;
    if (targets.every(t=>t.pet.body==='cavy')) clip.querySelector('[value=tail_flick]').textContent='Nasino';
    for (const key of $('shortcuts').children) {
      if (key.dataset.clip==='cuddle') key.textContent=count?(mixed?'Pausa':'Rosicchia'):cats?'Fusa':'Coccole';
      if (key.dataset.clip==='roll') key.textContent=count?(mixed?'Gesto':'Annusa'):'Rotola';
      key.ariaPressed = String(key.id==='auto' ? automatic : clip.value===key.dataset.clip);
    }
    loop.disabled=automatic;
    loop.ariaPressed=String(!automatic && clip.value!=='blink' && repeat);
    $('sound').hidden = !cats || !['cuddle','life'].includes(clip.value);
  }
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
    scene.apply = (isSmall(scene.pet.species) ? bindSmall : active ? bindProfile : bindRig)(scene.svg,scene.pet);
    scene.overlay = inspect(scene.svg,scene.pet,options);
  }
  function paint() {
    for (const scene of targets) {
      const species = scene.pet.species;
      bind(scene);
      const pose = isSmall(species) ? smallPose(scene.pet,clip.value,time) : (scene.active ? action : sample)(clip.value,time,species);
      if (transition) {
        const previous = transition[species] ?? pose;
        const weight = 1-smooth(transition.elapsed/transition.duration);
        for (const key of new Set([...Object.keys(pose),...Object.keys(previous)])) {
          if (key==='ball') continue;
          if (key==='phase' || key==='cycle') pose[key] ??= previous[key];
          else pose[key] = (previous[key]??0)*weight+(pose[key]??0)*(1-weight);
        }
      }
      scene.apply(pose);
      scene.overlay?.(pose);
      scene.pose = pose;
    }
    const audible = playing && visible && !document.hidden && !$('dialog').open && !$('sound').hidden;
    sound(audible ? Math.max(...targets.map(scene=>scene.pose.purr??0)) : 0);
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
      if (transition.elapsed >= transition.duration) transition = null;
    } else {
      time += dt*rate;
      if (time >= duration()) {
        if (automatic) {
          choose();
          startClip();
          return;
        }
        if (loop.ariaPressed === 'true') time %= duration();
        else { time = duration(); pause(); }
      }
    }
    paint();
    if (playing) pending = requestAnimationFrame(tick);
  }
  function sync() {
    cancelAnimationFrame(pending);
    sound(0);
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
  function startClip() {
    labels();
    transition = null;
    if (playing && !reduced.matches && time > 0 && targets[0]?.active === (clip.value in actions)) {
      transition = {elapsed:0, duration:targets[0].active ? .38 : .16};
      for (const target of targets) transition[target.pet.species] = target.pose;
    }
    time = 0;
    timeline.max = duration();
    paint();
    update();
  }
  clip.onchange = () => {
    automatic=false;
    rate=1;
    startClip();
  };
  function spontaneous(called=false) {
    automatic=true;
    playing=true;
    choose(called);
    startClip();
  }
  $('auto').onclick = () => {
    if (!automatic) return spontaneous();
    automatic=false;
    rate=1;
    labels();
  };
  $('shortcuts').onclick = e => {
    const key=e.target.closest('button')?.dataset.clip;
    if (!key) return;
    clip.value=key;
    playing=true;
    clip.onchange();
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
    const initial=!targets.length;
    targets = pets.map((pet,i) => {
      const svg = drawings[i];
      return {svg,pet,original:svg.cloneNode(true)};
    });
    if (initial && automatic) { choose(); timeline.max=duration(); }
    labels();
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
    const moods=temperaments.map((name,i)=>
      '<button data-mood="'+i+'" aria-pressed="'+(temperament===i)+'">'+name+'</button>').join('');
    return '<fieldset><legend>Movimento spontaneo</legend><div class="choices">'+moods+'</div></fieldset>'+
      '<button class="outline" data-action="call">Richiama l’animale</button>'+
      '<fieldset><legend>Vai alla posa</legend><div class="stills">'+stills+'</div></fieldset>'+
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
  function setMood(index) {
    temperament=index;
    if (!automatic) spontaneous();
  }
  return {mount, pause, fields, setOption, showPose, setMood, call:()=>spontaneous(true)};
}
