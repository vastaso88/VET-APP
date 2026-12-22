// Fixed illustration samples from AppColors and AppPalette.light.
export const colors = {
  ink: '#0E3B47', paper: '#F7F5F0', sage: '#CADBD0', deep_sage: '#6E9482',
  line: '#2E686A', inside: '#648A78', nose: '#B5563C', ground: '#35604F'
};
export const inverse = tone => tone === 'ink' ? colors.paper : colors.ink;
export const path = (d, fill, attrs = '') => `<path d="${d}" fill="${fill}" ${attrs}/>`;
export const line = (d, color, weight, opacity = 1) =>
  path(d, 'none', `stroke="${color}" stroke-width="${weight}" stroke-linecap="round" opacity="${opacity}"`);
export function surface(id, shape, tone, decoration, small = false, outline = shape) {
  const rim = tone === 'paper' ? colors.inside : colors.sage;
  return `<clipPath id="${id}">${path(shape, colors.ink)}</clipPath>
    ${path(shape, colors[tone])}
    <g clip-path="url(#${id})">${decoration}</g>
    ${path(outline, 'none', `stroke="${rim}" stroke-linejoin="round" opacity="${tone === 'paper' ? .74 : .22}" stroke-width="${small ? 4 : 1.5}" pointer-events="none"`)}`;
}
