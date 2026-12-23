import {sides} from '#lab/spec';
import {direction,suffix} from '#lab/anatomy';
import {colors as c, surface, markColor, inverse, farColor, isDark, line, path} from '#lab/materials';
import {blazes,regions} from '#lab/geometry';

const group=(key,at,inside='')=>`<g data-part="${key}" transform="${at}">${inside}</g>`;
const move=(x,y)=>'translate('+x+' '+y+')';
const pair=draw=>sides.map(side=>draw(side,suffix(side),direction(side))).join('');
const outlines={
  button:'M-75 -6 C-72 -47 -46 -72 -5 -72 Q50 -76 71 -23 C99 37 52 62 -1 64 C-55 65 -95 40 -75 -6Z',
  full:'M-85 0 C-87 -58 -45 -75 -6 -73 C60 -76 83 -44 90 6 C101 50 57 65 7 67 C-43 69 -101 50 -85 0Z',
  mane:'M-83 -18 L-97 -10 Q-87 -40 -57 -52 L-64 -66 L-37 -61 Q-18 -79 16 -84 L11 -73 Q44 -75 67 -54 L76 -60 L78 -34 Q102 -19 106 8 L92 1 L106 39 L89 33 L87 61 L72 53 Q51 81 25 84 L31 74 L4 91 L-23 74 L-20 82 Q-53 77 -68 54 L-83 64 L-84 39 L-102 44 L-91 14 L-105 19Z',
  pouch:'M-76 -7 C-67 -57 -30 -68 0 -66 Q57 -69 73 -18 C78 2 105 13 92 42 Q81 67 34 63 Q-5 73 -42 62 C-98 68 -109 32 -76 -7Z',
  fine:'M-77 -7 Q-66 -62 0 -66 C55 -67 86 -35 80 13 Q68 52 -7 63 C-62 60 -99 38 -77 -7Z'
};

function earShape(shape,notch) {
  const cut=notch?'l-9 5 9 5':'v10';
  switch(shape) {
    case 'spoon': return [
      'M-17 13 C-27 -30 -35 -117 6 -119 Q40 -119 32 -58 '+cut+' Q29 -19 17 10Z',
      'M-7 0 C-14 -54 -18 -99 5 -103 C25 -100 19 -36 6 0Z'];
    case 'lance': return [
      'M-17 11 C-34 -40 -19 -148 17 -157 Q50 -163 39 -84 '+cut+' Q34 -31 14 12Z',
      'M-6 2 C-16 -46 1 -136 16 -138 Q39 -127 5 4Z'];
    case 'pendant': return [
      'M-16 -1 C8 -45 63 -21 71 45 '+cut+' C78 124 30 136 21 86 Q7 16 -16 -1Z',
      'M23 15 Q57 42 46 99 Q37 109 34 71Z'];
    case 'disc': return [
      'M-24 13 C-51 -21 -34 -57 5 -56 Q48 -54 43 -13 '+cut+' C41 30 7 45 -24 13Z',
      'M-16 7 C-40 -24 -15 -50 12 -42 C43 -34 37 19 6 22Z'];
    case 'petal': return [
      'M-15 -5 C1 -35 39 -30 47 -5 '+cut+' Q52 38 25 33 Q-2 34 -15 -5Z',
      'M-4 -5 Q9 -21 37 -6 Q30 18 11 14Z'];
    default:return [
      'M-22 8 Q-31 -28 -7 -31 Q23 -40 26 -15 '+cut+' Q25 26 -10 25Z',
      'M-15 0 C-18 -25 13 -30 16 -7 Q15 11 -9 14Z'];
  }
}

export function smallModel(pet) {
  const {body,proportions:p}=pet;
  const rabbit=pet.species==='rabbit', mouse=body==='mouse', cavy=body==='cavy';
  const width={dwarf:.9,lop:1.04,lion:1,hamster:.74,cavy:1.06,mouse:.82}[body];
  const height={dwarf:1,lop:.91,lion:1.03,hamster:.88,cavy:.87,mouse:.73}[body];
  const sx=width*p.width/100, sy=height*p.height/100;
  const head=p.head/100*(mouse?.84:cavy?.91:body==='dwarf'?1.04:1);
  const x=mouse?218:270, y=rabbit?424:365;
  const upright=sides.some(side=>['spoon','lance'].includes(pet.ears[side].shape));
  const earHeight=sides.some(side=>pet.ears[side].shape==='lance') ? 210 : 173;
  const pad=rabbit && upright ? Math.max(0,153*sy+earHeight*head+69+15-y):0;
  return {rabbit,mouse,cavy,sx,sy,head,x,y,pad,
    chin:pet.head==='mane'?90:68,hx:-77*sx,hy:-(rabbit?153:mouse?132:126)*sy,foot:rabbit?1:mouse?.55:.68};
}

export function renderSmall(pet,id,{portrait=false,size=512,guides=false}={}) {
  const m=smallModel(pet);
  const {rabbit,mouse,cavy,sx,sy,head,x,y,pad}=m;
  const {base,bib,blaze,marks}=pet.coat;
  const accent=markColor(pet.coat);
  const small=portrait && size<=52;
  const skin=(key,d,tone,detail='')=>surface(id+'-'+key,d,tone,detail,small);
  const region=regions({eye:41,width:86,hip:102,rise:160,paw:25});
  function spots(host,only) {
    return marks.filter(mark=>region[mark.shape].host===host && (!only || mark.side===only))
      .map(mark=>{
        const {shape,side,scale}=mark;
        const {w,h,path:d}=region[shape];
        const sign=direction(side);
        const [u,v]={eye_patch:[sign*42,0],half_muzzle:[sign*36,33],
          flank_oval:[sign*65,-14],sock:[-4,-3]}[shape];
        const t=move(u+mark.x*w/100,v+mark.y*h/100)+' scale('+sign*scale/100+' '+scale/100+')';
        return `<g data-mark="${shape}:${side}" data-width="${w}" data-height="${h}" transform="${t}">${path(d,accent)}</g>`;
      }).join('');
  }

  function ears(front) {
    return pair((side,key,sign)=>{
      const {shape,tone,notch}=pet.ears[side];
      const hanging=shape==='pendant' || shape==='petal';
      if (front!==hanging) return '';
      const [d,inside]=earShape(shape,notch);
      const rotation=shape==='spoon'?11:shape==='lance'?6:0;
      const at=move(sign*(hanging?52:rabbit?32:55),hanging?-38:rabbit?-43:-39);
      const lining=shape==='pendant' ? (isDark(tone)?'#947468':'#d99b83'):mouse?'#dca79b':isDark(tone)?c.sage:'#e8baa3';
      return group('ear'+key,at,group('auricle'+key,'scale('+sign+' 1) rotate('+rotation+')',
        skin('ear'+key,d,tone,path(inside,lining,'opacity=".78"'))));
    });
  }

  function face() {
    const pointed=mouse || pet.head==='fine';
    const cheeks=cavy && !pointed ?
      'M-87 -4 C-68 -38 -57 -74 -8 -74 C55 -82 91 -43 88 8 Q81 70 17 70 C-65 75 -117 52 -87 -4Z':
      mouse && pointed?'M-72 -5 Q-66 -58 -6 -62 C59 -72 85 -24 72 8 Q58 38 -14 62 Q-27 68 -42 55 C-56 44 -82 27 -72 -5Z':outlines[pet.head];
    const eyes=pair((side,key,sign)=>{
      const rad=small?15:rabbit?12:11;
      const eye=`<ellipse rx="${rad}" ry="${rad+2}" fill="${c[pet.eyes[side]]}" stroke="${c.ink}" stroke-width="2.5"/>`+
        `<circle data-part="pupil${key}" cx="-1" cy="0" r="${rad-1.6}" fill="${c.ink}"/>`+
        `<circle cx="-4" cy="-5" r="${small?4:3}" fill="${c.paper}"/>`;
      const crease=line('M-13 0 Q0 11 13 0',isDark(base)?c.sage:c.ink,3.8);
      return group('eye'+key,move(sign*(pointed?38:43)-(portrait?0:10),rabbit?-3:-6),
        group('lid'+key,'scale(1)',eye)+'<g data-closed="'+key+'" opacity="0">'+crease+'</g>');
    });
    const whiskers=small?'':pair((_,key,d)=>group('whiskers'+key,'scale('+d+' 1)',
      line(rabbit?'M23 1 Q50 -5 83 1 M22 8 Q57 9 77 19':'M24 1 Q55 -11 97 -6 M26 7 Q64 3 102 13 M26 13 Q54 19 83 35',c.line,1.8,.72)));
    const muzzle=leaf=>group('muzzle',move(portrait?0:pointed?-23:-16,pointed?35:27),
      leaf+line('M0 4V12 Q-7 20 -17 13 M0 12 Q6 20 17 13',c.ink,2.4,.85)+
      path(rabbit?'M-10 -3 Q-4 -8 0 -4 Q6 -8 10 -3 Q5 5 0 6 Q-5 5 -10 -3Z':
        'M-10 -1 Q-10 -7 0 -6 Q10 -7 10 -1 Q9 5 0 7 Q-9 5 -10 -1Z',c.nose,'stroke="'+c.ink+'" stroke-width="1.6"')+whiskers);
    const sprig='<g data-sprig="" opacity="0" pointer-events="none">'+
      path('M0 0 Q-16 32 -55 35 Q-58 5 -10 -1Z',c.inside)+
      path('M-11 3 Q-45 19 -77 3 Q-57 -21 -11 3Z',c.ground)+
      line('M-5 0 Q-25 2 -49 22 M-16 4 L-56 2',c.sage,2)+'</g>';
    return ears(false)+skin('skull',cheeks,base,(blaze==='none'?'':path(blazes[blaze],accent))+spots('head'))+
      ears(true)+eyes+muzzle(sprig);
  }
  const bothDown=sides.every(side=>pet.ears[side].shape==='pendant');
  const box=portrait ? (rabbit && !bothDown ? (sides.some(s=>pet.ears[s].shape==='lance')?'-158 -228 316 316':'-135 -186 270 270') :
    bothDown?'-133 -126 266 266':mouse || sides.some(s=>pet.ears[s].shape==='disc')?'-122 -139 244 244':'-110 -118 220 220') :
    [-pad/2,-pad,512+pad,512+pad].join(' ');
  const svg=art=>`<svg xmlns="http://www.w3.org/2000/svg" data-small="" viewBox="${box}" aria-hidden="true">${art}</svg>`;
  if (portrait) return svg(group('head','translate(0 0)',face()));

  function leg(front,near) {
    const key=near?'.L':'.R', side=near?'left':'right';
    const tone=near?base:farColor(base);
    const u=(front?(near?-53:-100):(near?74:49))*sx, v=(front?-79:-60)*sy;
    const foot=front?'M-16 -12 Q-40 -9 -34 -1 Q-32 1 11 0 Q28 -2 14 -21 L-10 -25Z':
      rabbit?'M-18 -23 Q-72 -23 -76 -7 Q-79 0 -66 0 H23 Q44 0 24 -26Z':
        'M-17 -20 Q-55 -13 -50 -3 Q-47 1 15 0 Q29 -2 16 -22Z';
    const trim=line(front?'M-23 -1 Q-26 -7 -20 -10 M-13 0 Q-16 -7 -10 -11':
      rabbit?'M-61 -1 Q-65 -6 -58 -12 M-49 -1 Q-52 -7 -46 -13':'M-36 0 Q-40 -7 -31 -11',c.line,2);
    const bone=front?'M-22 -8 Q-1 -33 21 -6 C26 18 13 40 14 67 Q-4 75 -17 67 Q-11 38 -22 -8Z':
      'M-48 18 C-89 -38 11 -98 52 -39 Q77 -6 22 49 L-17 48Z';
    const paw=skin('foot'+front+key,foot,tone,front?spots('paw',side):'')+trim;
    // Continue a flank marking across the haunch, in the same coat coordinates.
    const flank=!front && near && marks.find(mark=>mark.shape==='flank_oval' && mark.side==='left');
    const patch=flank ? group('flank',move(-74,-30),spots('pelvis','left')) : '';
    return group((front?'shoulder':'haunch')+key,move(u,v),
      group('limb'+front+key,'scale('+sx+' '+sy+')',skin('leg'+front+key,bone,tone,patch))+
      group((front?'paw':'hindPaw')+key,move(0,-v+(near?0:-6))+' scale('+m.foot+')',paw));
  }

  const long=pet.fur==='long';
  const back=rabbit?'M-132 -29 Q-137 -83 -63 -82 C-14 -75 31 -137 111 -87 Q159 -51 134 27':
    cavy?'M-137 -21 Q-121 -99 -38 -89 C66 -109 148 -89 138 33':
    'M-135 -7 Q-131 -86 -51 -92 C54 -119 135 -85 135 29';
  const belly=long?'L144 40 L130 38 L134 52 L111 51 Q83 73 35 63 L43 71 L18 65 Q-51 81 -88 57 L-86 67 L-114 42 L-115 53 Q-136 30 -132 0Z':
    ' C121 67 39 61 4 59 Q-141 78 -132 -12Z';
  const bibShape=bib==='none'?'':path(bib==='slim'?'M-145 -68 Q-73 -42 -43 -3 Q-60 61 -101 72 L-156 51Z':
    'M-151 -64 Q-31 -57 -5 -16 L-20 -17 L-7 3 L-31 -1 Q-50 37 -98 68 L-145 44Z',accent);
  const trunk=group('torso',move(0,-90*sy)+' scale('+sx+' '+sy+')',skin('trunk',back+belly,base,spots('pelvis')+bibShape));
  const tailShape=rabbit?'M-15 11 C-22 -23 12 -52 35 -37 Q60 -17 39 9 Q17 38 -15 11Z':
    mouse?'M0 -10 C46 -7 56 41 117 15 C179 -11 180 -82 117 -76 C170 -76 168 -23 115 4 C64 28 51 -18 0 -24Z':
    'M-12 8 Q-10 -20 11 -14 Q31 -4 13 10 Q0 17 -12 8Z';
  const contrast=pet.tail.tip==='contrast'?path(mouse?'M104 -120H195V31H104Z':'M0 -7L61 -23V-60H0Z',inverse(pet.tail.tone)):'';
  const tail=cavy?'':group('tail.base',move(121*sx,(mouse?-43:rabbit?-84:-49)*sy),skin('tail',tailShape,pet.tail.tone,contrast));
  const body=group('pelvis',move(72*sx,-87*sy))+group('chest',move(-65*sx,-92*sy))+group('neck',move(-72*sx,-116*sy))+
    tail+leg(false,false)+leg(true,false)+trunk+leg(false,true)+leg(true,true)+
    group('head',move(m.hx,m.hy)+' scale('+head+')',face());
  const shadow=`<ellipse data-shadow="" cx="${x}" cy="${y-3}" rx="${160*sx}" ry="12" fill="${c.ground}" opacity=".16"/>`;
  const axes=guides?line('M'+x+' 10V486 M26 '+y+'H486',c.line,1.5,.6):'';
  const trail=Array.from({length:13},(_,i)=>'M'+(i*64-200)+' '+(y+5)+'h13m19 4h6').join(' ');
  const tracks=group('trail','translate(0 0)',line(trail,c.inside,2.4,1));
  return svg('<g opacity="0" data-ground="">'+tracks+'</g>'+shadow+group('root',move(x,y),body)+axes);
}
