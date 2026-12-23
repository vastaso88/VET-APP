// Fixed illustration samples from AppColors and AppPalette.light.
export const colors = {
  ink: '#0E3B47', paper: '#F7F5F0', sage: '#CADBD0', deep_sage: '#6E9482',
  line: '#2E686A', inside: '#648A78', nose: '#B5563C', ground: '#35604F'
};
export const furColor = tone => /^#[0-9a-fA-F]{6}$/.test(tone) ? tone :
  tone==='paper' ? colors.paper : colors.ink;
const channels = tone => furColor(tone).slice(1).match(/../g).map(n=>parseInt(n,16));
export function isDark(tone) {
  const [r,g,b]=channels(tone);
  return .299*r+.587*g+.114*b<140;
}
export const inverse = tone => isDark(tone) ? colors.paper : colors.ink;
export const markColor = ({base,accent='auto'}) => accent==='auto' ? inverse(base) : furColor(accent);
export function farColor(tone) {
  if (tone==='paper') return colors.sage;
  if (tone==='ink') return colors.line;
  const dark=isDark(tone);
  return '#'+channels(tone).map(c=>Math.round(dark ? .85*c+38 : .8*c).toString(16).padStart(2,'0')).join('');
}
export const path = (d, fill, attrs = '') => `<path d="${d}" fill="${fill}" ${attrs}/>`;
export const line = (d, color, weight, opacity = 1) =>
  path(d, 'none', `stroke="${color}" stroke-width="${weight}" stroke-linecap="round" opacity="${opacity}"`);
export function surface(id, shape, tone, decoration, small = false, outline = shape) {
  const dark=isDark(tone), rim=dark ? colors.sage : colors.inside;
  return `<clipPath id="${id}">${path(shape, colors.ink)}</clipPath>
    ${path(shape, furColor(tone))}
    <g clip-path="url(#${id})">${decoration}</g>
    ${path(outline, 'none', `stroke="${rim}" stroke-linejoin="round" opacity="${dark ? .22 : .74}" stroke-width="${small ? 4 : 1.5}" pointer-events="none"`)}`;
}
