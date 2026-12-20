import { copyFileSync, mkdirSync, chmodSync, readFileSync, writeFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import { dirname, join } from 'node:path';
const root = dirname(dirname(fileURLToPath(import.meta.url)));
const src = join(root,'native/macos');
const dest = join(root,'dist/MindGym Mac Installer');
mkdirSync(join(dest,'Resources'),{recursive:true});
for (const name of ['MindGym.m','MindGym.icns','Info.plist']) {
  copyFileSync(join(src,'Resources',name),join(dest,'Resources',name));
}
copyFileSync(join(root,'dist/MindGym.html'),join(dest,'Resources/MindGym.html'));
copyFileSync(join(src,'Install MindGym.command'),join(dest,'Install MindGym.command'));
chmodSync(join(dest,'Install MindGym.command'),0o755);
writeFileSync(join(dest,'READ_ME_FIRST.txt'),'On macOS, open Install MindGym.command. Apple Command Line Tools are needed for this one-time build. No server or browser is required after installation. If you have browser progress, export it before switching and restore it in the native app.\n');
console.log('Packaged: dist/MindGym Mac Installer');
