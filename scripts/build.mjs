import { readFileSync, writeFileSync, mkdirSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import { dirname, join } from 'node:path';
import { Script } from 'node:vm';
const root = dirname(dirname(fileURLToPath(import.meta.url)));
const read = name => readFileSync(join(root, name), 'utf8');
function insert(source, marker, content) {
  if (source.split(marker).length !== 2) throw Error('Expected exactly one marker: '+marker);
  return source.replace(marker, () => content);
}
const js = insert(read('src/app.js'), '/* BUILD:CONTENT_BANKS */', read('src/content/banks.js'));
new Script(js, {filename:'MindGym.js'});
if (/<\/script[\s>]/i.test(js)) throw Error('JS contains a closing script tag; escape it before embedding.');
let html = insert(read('src/index.template.html'), '/* BUILD:STYLES */', read('src/styles.css'));
html = insert(html, '/* BUILD:APP */', js);
mkdirSync(join(root,'dist'),{recursive:true});
writeFileSync(join(root,'dist/MindGym.html'),html);
console.log('Built dist/MindGym.html ('+Buffer.byteLength(html)+' bytes)');
