// Prints e checagem rápida de uma prévia, em 3 larguras. Sem instalar nada.
// Uso: node ferramentas/prints.js <pasta-do-cliente | url> [pasta-de-saida] [--completa]
// Usa o Chrome que já vem no ambiente (CHROME_PATH) e o WebSocket do Node 22.
const { spawn } = require('child_process');
const fs = require('fs'); const os = require('os'); const path = require('path');

const args = process.argv.slice(2).filter(a => !a.startsWith('--'));
const completa = process.argv.includes('--completa');
const alvo = args[0];
if (!alvo) { console.error('Uso: node ferramentas/prints.js <pasta-do-cliente | url> [pasta-de-saida] [--completa]'); process.exit(2); }
const saida = path.resolve(args[1] || path.join(os.tmpdir(), 'prints'));
fs.mkdirSync(saida, { recursive: true });
const url = /^(https?|file):/.test(alvo) ? alvo : 'file://' + path.resolve(__dirname, '..', alvo, 'index.html');
const slug = /^(https?|file):/.test(alvo) ? 'site' : path.basename(path.resolve(alvo));
const chromePath = process.env.CHROME_PATH || '/usr/bin/google-chrome';
const TELAS = [
  { nome: 'celular', w: 390, h: 844, mobile: true },
  { nome: 'tablet', w: 768, h: 1024, mobile: true },
  { nome: 'desktop', w: 1440, h: 900, mobile: false },
];
const esperar = ms => new Promise(r => setTimeout(r, ms));

// Roda dentro da página: devolve só fatos, sem opinião.
function inspecionar() {
  const de = document.documentElement;
  const cortado = el => { for (let p = el.parentElement; p; p = p.parentElement) { const o = getComputedStyle(p).overflowX; if (o !== 'visible') return true; } return false; };
  const nome = el => el.tagName.toLowerCase() + (el.id ? '#' + el.id : '') + (typeof el.className === 'string' && el.className.trim() ? '.' + el.className.trim().split(/\s+/)[0] : '');
  const fora = [...document.body.querySelectorAll('*')].filter(el => {
    const r = el.getBoundingClientRect(); const cs = getComputedStyle(el);
    return r.width > 0 && r.right > innerWidth + 1 && cs.position !== 'fixed' && cs.visibility !== 'hidden' && cs.display !== 'none' && !cortado(el);
  }).slice(0, 5).map(el => nome(el) + ' (direita em ' + Math.round(el.getBoundingClientRect().right) + 'px)');
  const toques = [...document.querySelectorAll('button, input:not([type=hidden]), select, textarea, [role=button], summary')].filter(el => {
    const r = el.getBoundingClientRect(); return r.width > 0 && r.height > 0 && (r.width < 44 || r.height < 44);
  });
  return {
    rolagemLateral: de.scrollWidth > innerWidth + 1, larguraConteudo: de.scrollWidth, larguraTela: innerWidth,
    alturaConteudo: Math.max(de.scrollHeight, document.body ? document.body.scrollHeight : 0),
    elementosForaDaTela: fora,
    imagensQuebradas: [...document.images].filter(i => i.complete && i.naturalWidth === 0).map(i => i.getAttribute('src')).slice(0, 10),
    toquesPequenos: { total: toques.length, exemplos: toques.slice(0, 5).map(el => nome(el) + ' ' + Math.round(el.getBoundingClientRect().width) + 'x' + Math.round(el.getBoundingClientRect().height)) },
    lang: de.lang || null, titulo: document.title || null,
    descricao: !!document.querySelector('meta[name=description]'), viewportMeta: !!document.querySelector('meta[name=viewport]'),
    h1: document.querySelectorAll('h1').length,
    imagensSemAlt: [...document.images].filter(i => !i.hasAttribute('alt')).length,
  };
}

async function main() {
  const perfil = fs.mkdtempSync(path.join(os.tmpdir(), 'chrome-prints-'));
  const chrome = spawn(chromePath, ['--headless=new', '--no-sandbox', '--disable-gpu', '--hide-scrollbars', '--no-first-run',
    '--remote-debugging-port=0', '--user-data-dir=' + perfil, 'about:blank'], { stdio: ['ignore', 'ignore', 'pipe'] });
  let ws;
  const limpar = () => { try { ws && ws.close(); } catch (e) {} try { chrome.kill('SIGKILL'); } catch (e) {} try { fs.rmSync(perfil, { recursive: true, force: true }); } catch (e) {} };
  try {
    const porta = await new Promise((ok, falha) => {
      let log = ''; const t = setTimeout(() => falha(new Error('Chrome não iniciou em 15s. Saída: ' + log.slice(-300))), 15000);
      chrome.stderr.on('data', d => { log += d; const m = /DevTools listening on ws:\/\/127\.0\.0\.1:(\d+)\//.exec(log); if (m) { clearTimeout(t); ok(m[1]); } });
      chrome.on('exit', c => falha(new Error('Chrome saiu com código ' + c + '. ' + log.slice(-300))));
    });
    const alvos = await (await fetch('http://127.0.0.1:' + porta + '/json/list')).json();
    const pagina = alvos.find(t => t.type === 'page');
    ws = new WebSocket(pagina.webSocketDebuggerUrl);
    await new Promise((ok, falha) => { ws.onopen = ok; ws.onerror = () => falha(new Error('Falha ao conectar no Chrome')); });
    let id = 0; const pend = new Map(); const ouvintes = [];
    ws.onmessage = ev => { const m = JSON.parse(ev.data); if (m.id && pend.has(m.id)) { const p = pend.get(m.id); pend.delete(m.id); m.error ? p.falha(new Error(m.error.message)) : p.ok(m.result); } else ouvintes.forEach(f => f(m)); };
    const cdp = (method, params = {}) => new Promise((ok, falha) => { const i = ++id; pend.set(i, { ok, falha }); ws.send(JSON.stringify({ id: i, method, params })); });
    for (const d of ['Page', 'Runtime', 'Network', 'Log']) await cdp(d + '.enable');

    let achados = [];
    ouvintes.push(m => {
      if (m.method === 'Runtime.consoleAPICalled' && ['error', 'warning'].includes(m.params.type))
        achados.push({ tipo: 'console.' + m.params.type, texto: m.params.args.map(a => a.value !== undefined ? a.value : a.description || '').join(' ').slice(0, 200) });
      if (m.method === 'Runtime.exceptionThrown') achados.push({ tipo: 'excecao', texto: (m.params.exceptionDetails.exception && m.params.exceptionDetails.exception.description || m.params.exceptionDetails.text).slice(0, 200) });
      if (m.method === 'Network.loadingFailed' && !m.params.canceled) achados.push({ tipo: 'recurso-falhou', texto: m.params.errorText + ' (' + m.params.type + ')', id: m.params.requestId });
      if (m.method === 'Network.responseReceived' && m.params.response.status >= 400) achados.push({ tipo: 'http-' + m.params.response.status, texto: m.params.response.url.slice(0, 160) });
      if (m.method === 'Network.requestWillBeSent') ouvintes.urls = Object.assign(ouvintes.urls || {}, { [m.params.requestId]: m.params.request.url });
    });

    console.log('Alvo: ' + url + '\nPrints em: ' + saida);
    let problemas = 0;
    for (const t of TELAS) {
      achados = [];
      await cdp('Emulation.setDeviceMetricsOverride', { width: t.w, height: t.h, deviceScaleFactor: 1, mobile: t.mobile });
      const carregou = new Promise(ok => { const f = m => { if (m.method === 'Page.loadEventFired') { ouvintes.splice(ouvintes.indexOf(f), 1); ok(true); } }; ouvintes.push(f); setTimeout(() => ok(false), 20000); });
      await cdp('Page.navigate', { url });
      if (!(await carregou)) achados.push({ tipo: 'carregamento', texto: 'a página não terminou de carregar em 20s' });
      await esperar(900); // deixa fontes e animações de entrada assentarem
      const r = await cdp('Runtime.evaluate', { expression: '(' + inspecionar.toString() + ')()', returnByValue: true });
      const f = r.result.value;
      const arquivo = path.join(saida, slug + '-' + t.nome + '.jpg');
      const opcoes = { format: 'jpeg', quality: 80 };
      if (completa) opcoes.clip = { x: 0, y: 0, width: t.w, height: Math.min(f.alturaConteudo, 8000), scale: 1 }, opcoes.captureBeyondViewport = true;
      fs.writeFileSync(arquivo, Buffer.from((await cdp('Page.captureScreenshot', opcoes)).data, 'base64'));

      const urls = ouvintes.urls || {};
      achados.forEach(a => { if (a.id && urls[a.id]) a.texto += ' ' + urls[a.id].slice(0, 120); });
      const fontesBloqueadas = achados.filter(a => a.tipo === 'recurso-falhou' && /fonts\.(googleapis|gstatic)\.com/.test(a.texto));
      achados = achados.filter(a => !fontesBloqueadas.includes(a));
      const erros = achados.filter(a => a.tipo !== 'console.warning');
      const itens = [];
      if (fontesBloqueadas.length) itens.push('AVISO: fontes do Google não carregaram (rede do ambiente). O print usa fonte reserva e não mostra a tipografia real.');
      if (f.rolagemLateral) itens.push('rolagem lateral: conteúdo ' + f.larguraConteudo + 'px em tela de ' + f.larguraTela + 'px');
      if (f.elementosForaDaTela.length) itens.push('fora da tela: ' + f.elementosForaDaTela.join('; '));
      if (f.imagensQuebradas.length) itens.push('imagens quebradas: ' + f.imagensQuebradas.join(', '));
      if (t.mobile && f.toquesPequenos.total) itens.push('toque < 44px (' + f.toquesPequenos.total + '): ' + f.toquesPequenos.exemplos.join('; '));
      achados.forEach(a => itens.push(a.tipo + ': ' + a.texto));
      problemas += (f.rolagemLateral ? 1 : 0) + f.imagensQuebradas.length + erros.length;
      console.log('\n[' + t.nome + ' ' + t.w + 'x' + t.h + '] ' + arquivo + ' | altura da página: ' + f.alturaConteudo + 'px');
      console.log(itens.length ? itens.map(i => '  - ' + i).join('\n') : '  nenhum achado');
      if (t === TELAS[0]) {
        const basico = [];
        if (!f.lang) basico.push('sem lang no html'); if (!f.titulo) basico.push('sem title'); if (!f.descricao) basico.push('sem meta description');
        if (!f.viewportMeta) basico.push('sem meta viewport'); if (f.h1 !== 1) basico.push(f.h1 + ' h1 (esperado 1)'); if (f.imagensSemAlt) basico.push(f.imagensSemAlt + ' imagens sem alt');
        console.log('  básico: ' + (basico.length ? basico.join('; ') : 'ok'));
      }
    }
    console.log('\nResumo: ' + (problemas ? problemas + ' problema(s) a corrigir (rolagem lateral, imagem quebrada ou erro de console/rede).' : 'nenhum problema técnico encontrado nas 3 larguras.') + ' Isto não avalia o visual: olhe o print do celular.');
    limpar();
    process.exit(problemas ? 1 : 0);
  } catch (e) { console.error('ERRO: ' + e.message); limpar(); process.exit(2); }
}
main();
