// Bundle local ES modules, design assets and synthetic data for offline file:// use.
import { readFileSync, writeFileSync, mkdirSync, readdirSync } from 'node:fs';
import {resolve, dogSchema, colorSchema} from '#lab/spec';
import {render} from '#lab/render';

process.chdir(import.meta.dirname);
const read = path => readFileSync(path, 'utf8');
const data = (mime, path) => 'data:' + mime + ';base64,' + readFileSync(path).toString('base64');
const examples = '../../docs/design/avatars/esempi/';
const fonts = '../mobile_app/assets/fonts/';
const imports = {};
for (const file of readdirSync('engine').filter(file => file.endsWith('.js'))) {
  imports['#lab/' + file.slice(0, -3)] = data('text/javascript', 'engine/' + file);
}
const faces = [
  ['Figtree', 'Regular', 400], ['Figtree', 'SemiBold', 600],
  ['Figtree', 'Bold', 700], ['Fraunces', 'SemiBold', 600]
].map(([family, style, weight]) => {
  const url = data('font/ttf', fonts + family.toLowerCase() + '/' + family + '-' + style + '.ttf');
  return `@font-face{font-family:${family};font-weight:${weight};src:url(${url})}`;
});
const recipes = {
  dogs: JSON.parse(read(examples + 'cani.json')),
  cats: JSON.parse(read(examples + 'gatti.json')),
  schema: JSON.parse(read(examples + 'avatar.schema.json'))
};
const html = read('index.html')
  .replace('<!-- resources -->', () => `
    <!-- ${read(fonts + 'figtree/OFL.txt')}\n${read(fonts + 'fraunces/OFL.txt')} -->
    <style>${faces.join('\n')}${read('style.css')}</style>
    <script type="importmap">${JSON.stringify({imports})}</script>
    <script type="application/json" id="catalog">${JSON.stringify(recipes).replaceAll('<', '\\u003c')}</script>`)
  .replace('<!-- brand -->', () => read('../site/assets/logo.svg'))
  .replace('<!-- editor -->', () => `<script type="module">${read('editor.js')}</script>`);
mkdirSync('.local', {recursive: true});
writeFileSync('.local/index.html', html);

// Export independent layered examples alongside the editor.
const canine = dogSchema(recipes.schema);
writeFileSync('.local/dog.schema.json', JSON.stringify(canine, null, 2));
for (const source of [recipes.schema,canine]) {
  const path='.local/'+source.properties.species.const+'.v3.schema.json';
  writeFileSync(path,JSON.stringify(colorSchema(source),null,2));
}
for (const pet of [...recipes.cats, ...recipes.dogs]) {
  const spec = resolve(pet, pet.species === 'dog' ? canine : recipes.schema);
  const name = '.local/' + spec.body;
  writeFileSync(name + '.svg', render(spec, spec.body));
  writeFileSync(name + '-portrait.svg', render(spec, spec.body + '-portrait', {portrait:true}));
}
