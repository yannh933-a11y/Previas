// Testa o pedido completo de uma prévia do modelo "combos". Uso: node ferramentas/testar.js pasta-do-cliente [print.png]
const { chromium, devices } = require('playwright'); const path = require('path');
(async () => {
  const dir = path.resolve(__dirname, '..', process.argv[2]); const shot = process.argv[3];
  const b = await chromium.launch(); const ctx = await b.newContext({ ...devices['iPhone 13'] }); const p = await ctx.newPage();
  const errs = []; p.on('pageerror', e => errs.push(String(e))); p.on('console', m => m.type() === 'error' && !/fonts\.g/.test(m.text()) && errs.push(m.text()));
  let wa = null; await ctx.route('https://wa.me/**', r => { wa = r.request().url(); r.fulfill({ body: 'ok' }); });
  await p.goto('file://' + dir + '/index.html'); await p.waitForTimeout(800);
  if (shot) await p.screenshot({ path: shot });
  await p.click('.combo .add-btn'); await p.waitForTimeout(400);
  for (let i = 0; i < 40 && await p.isDisabled('#bAdd'); i++) await p.locator('#bList .qty button:last-child:not([disabled])').first().click();
  console.log('combo:', (await p.textContent('#bCounter')).trim());
  await p.click('#bAdd'); await p.waitForTimeout(700);
  if (await p.locator('.soup').count()) { const n = await p.evaluate(() => (DADOS.caldos && DADOS.caldos.minimoPorSabor) || 1); for (let i = 0; i < n; i++) await p.locator('.soup .qty button:last-child').first().click(); }
  await p.click('#cartFab'); await p.waitForTimeout(400);
  await p.fill('#fNome', 'Teste'); if (await p.isVisible('#fEnd')) { await p.fill('#fEnd', 'Rua Teste, 10'); await p.fill('#fBairro', 'Centro'); }
  const d = new Date(); d.setDate(d.getDate() + 4); const pad = n => String(n).padStart(2, '0');
  await p.fill('#fData', d.getFullYear() + '-' + pad(d.getMonth() + 1) + '-' + pad(d.getDate()));
  await p.click('#cSend'); await p.waitForTimeout(600);
  console.log(wa ? '--- mensagem ---\n' + decodeURIComponent(wa.split('text=')[1]) : 'ERRO: WhatsApp não abriu ' + JSON.stringify(await p.locator('.err:not(:empty)').allTextContents()));
  console.log('rolagem lateral:', await p.evaluate(() => document.documentElement.scrollWidth > innerWidth), '| erros:', errs.length ? errs : 'nenhum');
  await b.close();
})();
