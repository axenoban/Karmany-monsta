// Prueba de humo de la build web: abre el juego en Chromium, recorre
// MENU -> SETUP -> PLAYING con clics reales y guarda capturas.
// Falla si la consola de Godot muestra un ERROR o si no se monta el HUD F46.
// Uso: node tools/ci/web_smoke.cjs <url> <carpeta_capturas>
const { chromium } = require('playwright');

const url = process.argv[2] || 'http://127.0.0.1:8765/index.html';
const out = process.argv[3] || 'smoke';
// Coordenadas lógicas a 1280x720 (canvas_items/expand): botones del shell F42 y del setup F41.
const STEPS = [
  { name: '01-menu', waitFor: 'FASE 42 GAME SHELL - MAIN_MENU listo.', click: [640, 382] },
  { name: '02-setup', waitFor: 'FASE 41 UX OK', click: [217, 461] },
  { name: '03-seleccion', waitFor: null, click: [906, 677], delay: 3000 },
  { name: '04-confirmado', waitFor: null, click: [1143, 677], delay: 4000 },
  { name: '05-playing', waitFor: 'FASE 46 HUD READY', click: null },
];

(async () => {
  require('fs').mkdirSync(out, { recursive: true });
  const browser = await chromium.launch({ args: ['--use-angle=swiftshader', '--enable-unsafe-swiftshader', '--ignore-gpu-blocklist'] });
  const page = await browser.newPage({ viewport: { width: 1280, height: 720 } });
  const logs = [];
  page.on('console', (m) => logs.push(m.text()));
  page.on('pageerror', (e) => logs.push('ERROR: pageerror ' + e.message));
  const waitLog = async (text, ms = 90000) => {
    const end = Date.now() + ms;
    while (Date.now() < end) {
      if (logs.some((l) => l.includes(text))) return true;
      await page.waitForTimeout(500);
    }
    return false;
  };
  let ok = true;
  await page.goto(url);
  for (const step of STEPS) {
    if (step.waitFor && !(await waitLog(step.waitFor))) {
      console.error(`Smoke web: no apareció "${step.waitFor}" antes de ${step.name}`);
      ok = false;
    }
    await page.waitForTimeout(step.delay || 2000);
    await page.screenshot({ path: `${out}/${step.name}.png` });
    if (!ok) break;
    if (step.click) await page.mouse.click(step.click[0], step.click[1]);
  }
  const errors = logs.filter((l) => l.startsWith('ERROR:') || l.startsWith('SCRIPT ERROR'));
  require('fs').writeFileSync(`${out}/console.log`, logs.join('\n'));
  if (errors.length) {
    console.error('Smoke web: errores en consola:\n' + errors.slice(0, 10).join('\n'));
    ok = false;
  }
  await browser.close();
  console.log(ok ? 'SMOKE WEB OK - menú, setup y PLAYING con HUD F46 en el navegador.' : 'SMOKE WEB FALLÓ');
  process.exit(ok ? 0 : 1);
})();
