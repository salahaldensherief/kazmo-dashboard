import { spawn } from 'node:child_process';
import { mkdirSync, existsSync, writeFileSync } from 'node:fs';
import { resolve, join } from 'node:path';
import { pathToFileURL } from 'node:url';

const chromeCandidates = [
  'C:\\Program Files\\Google\\Chrome\\Application\\chrome.exe',
  'C:\\Program Files (x86)\\Google\\Chrome\\Application\\chrome.exe',
  'C:\\Program Files (x86)\\Microsoft\\Edge\\Application\\msedge.exe',
];
const chrome = chromeCandidates.find(p => existsSync(p));
if (!chrome) throw new Error('No headless Chromium/Edge found');

const root = resolve('.');
const shotsDir = join(root, 'shots');
mkdirSync(shotsDir, { recursive: true });
const baseUrl = pathToFileURL(join(root, 'index.html')).href;
const port = 9333;

const proc = spawn(chrome, [
  '--headless=new',
  '--disable-gpu',
  '--hide-scrollbars',
  '--allow-file-access-from-files',
  `--remote-debugging-port=${port}`,
  'about:blank',
], { stdio: 'ignore' });

async function waitForReady() {
  for (let i = 0; i < 40; i++) {
    try {
      const r = await fetch(`http://127.0.0.1:${port}/json/list`);
      if (r.ok) return await r.json();
    } catch {}
    await new Promise(r => setTimeout(r, 150));
  }
  throw new Error('CDP did not start');
}

const jobs = [
  ['01-overview-1440-ar-dark', '01-overview', '1440', 1440, 960, 'dark', 'ar'],
  ['02-live-ops-1440-ar-dark', '02-live-ops', '1440', 1440, 1020, 'dark', 'ar'],
  ['03-rooms-1440-ar-dark', '03-rooms', '1440', 1440, 900, 'dark', 'ar'],
  ['04-checkout-1440-ar-dark', '04-checkout', '1440', 1440, 960, 'dark', 'ar'],
  ['05-super-overview-1440-ar-dark', '05-super-overview', '1440', 1440, 980, 'dark', 'ar'],
  ['06-login-1440-ar-dark', '06-login', '1440', 1440, 900, 'dark', 'ar'],
  ['07-staff-1440-ar-dark', '07-staff', '1440', 1440, 900, 'dark', 'ar'],
  ['08-reports-1440-ar-dark', '08-reports', '1440', 1440, 980, 'dark', 'ar'],
  ['01-overview-1440-en-light', '01-overview', '1440', 1440, 960, 'light', 'en'],
  ['02-live-ops-1440-en-light', '02-live-ops', '1440', 1440, 1020, 'light', 'en'],
  ['03-rooms-1440-en-light', '03-rooms', '1440', 1440, 900, 'light', 'en'],
  ['04-checkout-1440-en-light', '04-checkout', '1440', 1440, 960, 'light', 'en'],
  ['05-super-overview-1440-en-light', '05-super-overview', '1440', 1440, 980, 'light', 'en'],
  ['06-login-1440-en-light', '06-login', '1440', 1440, 900, 'light', 'en'],
  ['02-live-ops-1024-ar-dark', '02-live-ops', '1024', 1024, 900, 'dark', 'ar'],
  ['04-checkout-1024-en-light', '04-checkout', '1024', 1024, 900, 'light', 'en'],
  ['01-overview-390-ar-dark', '01-overview', '390', 390, 844, 'dark', 'ar'],
  ['02-live-ops-390-ar-dark', '02-live-ops', '390', 390, 844, 'dark', 'ar'],
  ['03-rooms-390-ar-dark', '03-rooms', '390', 390, 844, 'dark', 'ar'],
  ['06-login-390-en-light', '06-login', '390', 390, 844, 'light', 'en'],
];

try {
  const targets = await waitForReady();
  const pageTarget = targets.find(t => t.type === 'page') || targets[0];
  const ws = new WebSocket(pageTarget.webSocketDebuggerUrl);
  await new Promise((res, rej) => { ws.onopen = res; ws.onerror = rej; });

  let seq = 1;
  const pending = new Map();
  ws.onmessage = (ev) => {
    const msg = JSON.parse(ev.data);
    if (msg.id && pending.has(msg.id)) {
      const { res, rej } = pending.get(msg.id);
      pending.delete(msg.id);
      if (msg.error) rej(new Error(msg.error.message));
      else res(msg.result);
    }
  };
  const send = (method, params = {}) => new Promise((res, rej) => {
    const id = seq++;
    pending.set(id, { res, rej });
    ws.send(JSON.stringify({ id, method, params }));
  });

  await send('Page.enable');
  await send('Runtime.enable');

  for (const [name, screen, vp, w, h, theme, lang] of jobs) {
    await send('Emulation.setDeviceMetricsOverride', {
      width: w, height: h, deviceScaleFactor: 2, mobile: vp === '390',
    });
    const url = `${baseUrl}?screen=${screen}&vp=${vp}&theme=${theme}&lang=${lang}&chrome=0`;
    await send('Page.navigate', { url });
    await new Promise(r => setTimeout(r, 350));
    await send('Runtime.evaluate', { expression: 'document.fonts.ready.then(() => true)', awaitPromise: true });
    await new Promise(r => setTimeout(r, 120));
    const { data } = await send('Page.captureScreenshot', { format: 'png' });
    writeFileSync(join(shotsDir, `${name}.png`), Buffer.from(data, 'base64'));
    console.log(`captured ${name}.png (${w}x${h}@2x)`);
  }
  ws.close();
} finally {
  proc.kill();
}
