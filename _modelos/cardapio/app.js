/* =====================================================================
   CARDÁPIO · lógica
   Lê window.CARDAPIO (config.js), monta a página, controla o pedido
   e gera a mensagem do WhatsApp. Sem bibliotecas externas.
   ===================================================================== */
(function () {
  "use strict";

  const C = window.CARDAPIO;
  if (!C) { document.getElementById("menu").textContent = "Arquivo config.js não encontrado."; return; }

  /* ---------- Temas ---------- */
  const PRESETS = {
    confeitaria: { bg: "#F5EEE3", surface: "#FBF7F0", ink: "#2B1B15", muted: "#7A6659", line: "#E2D6C6", accent: "#A8322A", "on-accent": "#FFFFFF", ok: "#3F7D4E" },
    marmita:     { bg: "#EFEDE4", surface: "#F8F7F1", ink: "#1E2A20", muted: "#5F6B5F", line: "#D9D8CB", accent: "#2F6B3A", "on-accent": "#FFFFFF", ok: "#2F6B3A" },
    noite:       { bg: "#16110E", surface: "#201914", ink: "#F3EAE0", muted: "#A8988A", line: "#3A2F28", accent: "#E0A458", "on-accent": "#1A120C", ok: "#7FBF8A" }
  };
  const theme = Object.assign({}, PRESETS[(C.tema && C.tema.preset) || "confeitaria"] || PRESETS.confeitaria, (C.tema && C.tema.cores) || {});
  Object.entries(theme).forEach(([k, v]) => document.documentElement.style.setProperty("--" + k, v));
  document.querySelector('meta[name="theme-color"]').setAttribute("content", theme.bg);

  /* ---------- Utilidades ---------- */
  const $ = (s, r = document) => r.querySelector(s);
  const brl = new Intl.NumberFormat("pt-BR", { style: "currency", currency: "BRL" });
  const money = (cents) => brl.format(cents / 100).replace(/ /g, " ");
  const el = (tag, cls, text) => { const n = document.createElement(tag); if (cls) n.className = cls; if (text != null) n.textContent = text; return n; };
  const reduceMotion = window.matchMedia("(prefers-reduced-motion: reduce)").matches;
  const DAYS = ["dom", "seg", "ter", "qua", "qui", "sex", "sab"];
  const DAY_NAMES = ["Domingo", "Segunda", "Terça", "Quarta", "Quinta", "Sexta", "Sábado"];
  const loja = C.loja || {};
  const entrega = C.entrega || {};
  const STORE_KEY = "cardapio:" + (loja.nome || "loja");

  /* Catálogo plano: chave "itemId" ou "itemId::índiceDaVariação" */
  const catalog = new Map();
  (C.categorias || []).forEach((cat) => (cat.itens || []).forEach((it) => {
    if (it.variacoes && it.variacoes.length) {
      it.variacoes.forEach((v, i) => catalog.set(it.id + "::" + i, { name: it.nome, variant: v.nome, price: v.preco, out: !!it.esgotado }));
    } else {
      catalog.set(it.id, { name: it.nome, variant: null, price: it.preco, out: !!it.esgotado });
    }
  }));

  /* ---------- Estado do pedido (salvo no aparelho) ---------- */
  let bag = {};
  try {
    const saved = JSON.parse(localStorage.getItem(STORE_KEY) || "{}");
    Object.entries(saved).forEach(([k, q]) => { if (catalog.has(k) && !catalog.get(k).out && q > 0) bag[k] = Math.min(99, q | 0); });
  } catch (e) { bag = {}; }
  const persist = () => { try { localStorage.setItem(STORE_KEY, JSON.stringify(bag)); } catch (e) { /* modo privado */ } };

  const count = () => Object.values(bag).reduce((a, b) => a + b, 0);
  const subtotal = () => Object.entries(bag).reduce((a, [k, q]) => a + catalog.get(k).price * q, 0);

  /* ---------- Horário ---------- */
  const toMin = (hhmm) => { const [h, m] = hhmm.split(":").map(Number); return h * 60 + m; };
  function openState(now = new Date()) {
    const d = now.getDay(), mins = now.getHours() * 60 + now.getMinutes();
    const h = C.horarios && C.horarios[DAYS[d]];
    if (h && mins >= toMin(h[0]) && mins < toMin(h[1])) return { open: true, text: "Aberto agora · até " + h[1] };
    if (h && mins < toMin(h[0])) return { open: false, text: "Fechado · abre hoje às " + h[0] };
    for (let i = 1; i <= 7; i++) {
      const nd = (d + i) % 7, nh = C.horarios && C.horarios[DAYS[nd]];
      if (nh) return { open: false, text: "Fechado · abre " + (i === 1 ? "amanhã" : DAY_NAMES[nd].toLowerCase()) + " às " + nh[0] };
    }
    return { open: false, text: "Fechado no momento" };
  }

  /* ---------- Cabeçalho ---------- */
  document.title = (loja.nome || "Cardápio") + " · Cardápio";
  $("#demoBar").hidden = !C.demo;
  $("#brandName").textContent = loja.nome || "";
  $("#brandDesc").textContent = loja.descricao || "";
  $("#footName").textContent = loja.nome || "";
  $("#factCity").textContent = loja.cidade || "";
  $("#factOrder").textContent = [entrega.delivery && "Entrega", entrega.retirada && "Retirada"].filter(Boolean).join(" ou ") || "Pelo WhatsApp";
  if (loja.aviso) { $("#notice").textContent = loja.aviso; $("#notice").hidden = false; }
  if (loja.instagram) {
    const a = $("#igLink"); a.href = "https://instagram.com/" + encodeURIComponent(loja.instagram); a.textContent = "@" + loja.instagram; $("#igWrap").hidden = false;
  }

  function renderStatus() {
    const s = openState();
    const box = $("#status");
    box.classList.toggle("is-open", s.open);
    box.classList.toggle("is-closed", !s.open);
    $("#statusText").textContent = s.text;
  }
  renderStatus();
  setInterval(renderStatus, 60 * 1000);

  const tbody = $("#hoursTable tbody");
  const today = new Date().getDay();
  [1, 2, 3, 4, 5, 6, 0].forEach((d) => {
    const h = C.horarios && C.horarios[DAYS[d]];
    const tr = el("tr", d === today ? "is-today" : "");
    tr.append(el("td", "", DAY_NAMES[d]), el("td", "", h ? h[0] + " às " + h[1] : "Fechado"));
    tbody.append(tr);
  });

  /* ---------- Controle de quantidade (reutilizado no cardápio e na folha) ---------- */
  const ICON_PLUS = '<svg viewBox="0 0 16 16" aria-hidden="true"><path d="M8 3v10M3 8h10" stroke="currentColor" stroke-width="1.6" stroke-linecap="round"/></svg>';
  const ICON_MINUS = '<svg viewBox="0 0 16 16" aria-hidden="true"><path d="M3 8h10" stroke="currentColor" stroke-width="1.6" stroke-linecap="round"/></svg>';
  const controls = new Map(); // chave -> lista de elementos .qty

  function makeQty(key, label) {
    const wrap = el("div", "qty");
    wrap.dataset.key = key;
    const minus = el("button", "minus"); minus.type = "button"; minus.innerHTML = ICON_MINUS; minus.setAttribute("aria-label", "Remover 1 " + label);
    const n = el("span", "n"); n.setAttribute("aria-live", "polite");
    const plus = el("button", "plus"); plus.type = "button"; plus.innerHTML = ICON_PLUS; plus.setAttribute("aria-label", "Adicionar 1 " + label);
    minus.addEventListener("click", () => change(key, -1));
    plus.addEventListener("click", () => change(key, +1));
    wrap.append(minus, n, plus);
    if (!controls.has(key)) controls.set(key, []);
    controls.get(key).push(wrap);
    paintQty(wrap);
    return wrap;
  }
  function paintQty(wrap) {
    const q = bag[wrap.dataset.key] || 0;
    wrap.classList.toggle("is-active", q > 0);
    wrap.querySelector(".n").textContent = q > 0 ? q : "";
    wrap.querySelector(".minus").tabIndex = q > 0 ? 0 : -1;
    wrap.querySelector(".plus").disabled = q >= 99;
  }

  function change(key, delta) {
    const item = catalog.get(key);
    if (!item || item.out) return;
    const q = Math.max(0, Math.min(99, (bag[key] || 0) + delta));
    if (q === 0) delete bag[key]; else bag[key] = q;
    persist();
    (controls.get(key) || []).forEach(paintQty);
    renderBar(delta > 0);
    if (sheet.open) renderSheet();
  }

  /* ---------- Cardápio ---------- */
  const main = $("#menu");
  const catList = $("#catList");
  const sections = [];

  (C.categorias || []).forEach((cat, ci) => {
    const id = "cat-" + (ci + 1);
    const sec = el("section", "cat reveal");
    sec.id = id;
    sec.setAttribute("aria-labelledby", id + "-t");

    const head = el("div", "cat-head");
    head.append(el("span", "cat-num", String(ci + 1).padStart(2, "0")));
    const h2 = el("h2", "cat-title", cat.nome); h2.id = id + "-t";
    head.append(h2);
    sec.append(head);
    if (cat.nota) sec.append(el("p", "cat-note", cat.nota));

    const ul = el("ul");
    (cat.itens || []).forEach((it) => {
      const li = el("li", "item" + (it.foto ? " has-photo" : "") + (it.esgotado ? " is-out" : ""));
      if (it.foto) {
        const img = el("img", "item-photo");
        img.src = it.foto; img.alt = ""; img.loading = "lazy"; img.decoding = "async";
        img.addEventListener("error", () => { img.remove(); li.classList.remove("has-photo"); });
        li.append(img);
      }
      const box = el("div", "item-main");
      const row = el("div", "item-row");
      row.append(el("h3", "item-name", it.nome));
      const hasVar = it.variacoes && it.variacoes.length;
      if (!hasVar) { row.append(el("span", "leader"), el("span", "price", money(it.preco))); }
      box.append(row);
      if (it.descricao) box.append(el("p", "item-desc", it.descricao));
      if (it.destaque && !it.esgotado) box.append(el("span", "tag", it.destaque));
      li.append(box);

      if (it.esgotado) {
        li.append(el("span", "out-label", "Esgotado"));
      } else if (!hasVar) {
        const ctrl = el("div", "item-ctrl"); ctrl.append(makeQty(it.id, it.nome)); li.append(ctrl);
      }

      if (hasVar) {
        const vs = el("div", "variants");
        it.variacoes.forEach((v, vi) => {
          const vr = el("div", "variant");
          const r = el("div", "item-row");
          r.append(el("span", "", v.nome), el("span", "leader"), el("span", "price", money(v.preco)));
          vr.append(r);
          if (it.esgotado) vr.append(el("span"));
          else vr.append(makeQty(it.id + "::" + vi, it.nome + " " + v.nome));
          vs.append(vr);
        });
        li.append(vs);
      }
      ul.append(li);
    });
    sec.append(ul);
    main.append(sec);
    sections.push(sec);

    const a = el("a", "", cat.nome); a.href = "#" + id;
    const navLi = el("li"); navLi.append(a); catList.append(navLi);
  });

  if (!sections.length) main.append(el("p", "empty", "Cardápio em atualização."));

  /* Categoria ativa na navegação + entrada das seções */
  const navLinks = [...catList.querySelectorAll("a")];
  if ("IntersectionObserver" in window) {
    const spy = new IntersectionObserver((entries) => {
      entries.forEach((e) => {
        if (!e.isIntersecting) return;
        navLinks.forEach((l) => l.removeAttribute("aria-current"));
        const link = navLinks.find((l) => l.getAttribute("href") === "#" + e.target.id);
        if (link) {
          link.setAttribute("aria-current", "true");
          link.scrollIntoView({ inline: "center", block: "nearest", behavior: reduceMotion ? "auto" : "smooth" });
        }
      });
    }, { rootMargin: "-30% 0px -60% 0px" });
    sections.forEach((s) => spy.observe(s));

    const rev = new IntersectionObserver((entries) => {
      entries.forEach((e) => { if (e.isIntersecting) { e.target.classList.add("is-in"); rev.unobserve(e.target); } });
    }, { rootMargin: "0px 0px -8% 0px" });
    sections.forEach((s) => rev.observe(s));
  } else {
    sections.forEach((s) => s.classList.add("is-in"));
  }

  /* ---------- Barra do pedido ---------- */
  const bar = $("#bagBar"), barBtn = $("#bagOpen"), barCount = $("#bagCount");
  function renderBar(bump) {
    const n = count();
    bar.classList.toggle("is-visible", n > 0);
    bar.setAttribute("aria-hidden", n > 0 ? "false" : "true");
    barBtn.tabIndex = n > 0 ? 0 : -1;
    barCount.textContent = n;
    $("#bagTotal").textContent = money(subtotal());
    barBtn.setAttribute("aria-label", "Ver pedido, " + n + (n === 1 ? " item" : " itens") + ", " + money(subtotal()));
    if (bump && !reduceMotion) { barCount.classList.remove("bump"); void barCount.offsetWidth; barCount.classList.add("bump"); }
  }
  renderBar(false);

  /* ---------- Folha do pedido ---------- */
  const sheet = $("#sheet");
  const form = $("#orderForm");
  const modes = [];
  if (entrega.delivery) modes.push({ v: "entrega", t: "Entrega" + (entrega.taxa ? " · " + money(entrega.taxa) : " grátis") });
  if (entrega.retirada) modes.push({ v: "retirada", t: "Retirar no local" });
  if (!modes.length) modes.push({ v: "combinar", t: "Combinar pelo WhatsApp" });

  function chips(container, name, opts) {
    opts.forEach((o, i) => {
      const lab = el("label", "chip");
      const inp = el("input"); inp.type = "radio"; inp.name = name; inp.value = o.v; if (i === 0) inp.checked = true;
      lab.append(inp, el("span", "", o.t));
      container.append(lab);
    });
  }
  chips($("#modeChips"), "modo", modes);
  if (modes.length === 1) $("#modeField").hidden = modes[0].v === "combinar";
  chips($("#payChips"), "pagamento", (C.pagamentos && C.pagamentos.length ? C.pagamentos : ["Combinar"]).map((p) => ({ v: p, t: p })));

  const getMode = () => (form.querySelector('input[name="modo"]:checked') || {}).value;
  const getPay = () => (form.querySelector('input[name="pagamento"]:checked') || {}).value || "";
  const isCash = () => /dinheiro/i.test(getPay());
  const fee = () => (getMode() === "entrega" ? entrega.taxa || 0 : 0);

  /* Restaura nome e endereço da última compra neste aparelho */
  try {
    const p = JSON.parse(localStorage.getItem("cardapio:cliente") || "{}");
    if (p.nome) $("#fName").value = p.nome;
    if (p.endereco) $("#fAddr").value = p.endereco;
  } catch (e) { /* ignora */ }

  function syncFields() {
    const m = getMode();
    $("#addrField").hidden = m !== "entrega";
    const pick = $("#pickupInfo");
    pick.hidden = m !== "retirada" || !entrega.enderecoRetirada;
    pick.textContent = entrega.enderecoRetirada ? "Retirada: " + entrega.enderecoRetirada : "";
    $("#changeField").hidden = !isCash();
    renderSums();
  }
  form.addEventListener("change", (e) => { if (e.target.name === "modo" || e.target.name === "pagamento") syncFields(); });

  function renderSums() {
    const sub = subtotal(), f = fee();
    $("#sumSub").textContent = money(sub);
    $("#sumFeeRow").hidden = getMode() !== "entrega";
    $("#sumFee").textContent = f ? money(f) : "Grátis";
    $("#sumTotal").textContent = money(sub + f);
    const min = entrega.pedidoMinimo || 0;
    const warn = $("#minWarn");
    warn.hidden = !(min && sub > 0 && sub < min);
    warn.textContent = "Pedido mínimo de " + money(min) + ". Faltam " + money(Math.max(0, min - sub)) + ".";
  }

  function renderSheet() {
    const lines = $("#lines");
    controls.forEach((list, k) => controls.set(k, list.filter((w) => !lines.contains(w))));
    lines.textContent = "";
    Object.entries(bag).forEach(([k, q]) => {
      const it = catalog.get(k);
      const li = el("li", "line");
      li.append(el("span", "line-name", it.name + (it.variant ? " · " + it.variant : "")));
      li.append(makeQty(k, it.name + (it.variant ? " " + it.variant : "")));
      li.append(el("span", "line-sub", money(it.price) + " cada · " + money(it.price * q)));
      lines.append(li);
    });
    const empty = count() === 0;
    $("#linesEmpty").hidden = !empty;
    $("#sums").hidden = empty;
    $("#sendBtn").disabled = empty;
    syncFields();
  }

  function openSheet() {
    hideError();
    $("#waFallback").hidden = true;
    renderSheet();
    if (typeof sheet.showModal === "function") sheet.showModal(); else sheet.setAttribute("open", "");
    document.body.style.overflow = "hidden";
  }
  function closeSheet() {
    if (!sheet.open) return;
    const done = () => { sheet.classList.remove("is-closing"); if (sheet.open) sheet.close(); document.body.style.overflow = ""; };
    if (reduceMotion) return done();
    sheet.classList.add("is-closing");
    let finished = false;
    const fin = () => { if (finished) return; finished = true; done(); };
    sheet.addEventListener("animationend", fin, { once: true });
    setTimeout(fin, 400);
  }
  barBtn.addEventListener("click", openSheet);
  $("#sheetClose").addEventListener("click", closeSheet);
  sheet.addEventListener("cancel", (e) => { e.preventDefault(); closeSheet(); }); // tecla Esc
  sheet.addEventListener("click", (e) => { if (e.target === sheet) closeSheet(); }); // toque fora
  sheet.addEventListener("close", () => { document.body.style.overflow = ""; barBtn.focus({ preventScroll: true }); });

  /* Limpar pede um segundo toque (confirm() é bloqueado em alguns visualizadores) */
  const clearBtn = $("#clearBtn");
  let clearArmed = null;
  clearBtn.addEventListener("click", () => {
    if (!count()) return;
    if (!clearArmed) {
      clearBtn.textContent = "Toque de novo para limpar";
      clearArmed = setTimeout(() => { clearArmed = null; clearBtn.textContent = "Limpar pedido"; }, 3000);
      return;
    }
    clearTimeout(clearArmed); clearArmed = null; clearBtn.textContent = "Limpar pedido";
    const keys = Object.keys(bag);
    bag = {}; persist();
    keys.forEach((k) => (controls.get(k) || []).forEach(paintQty));
    renderBar(false); renderSheet();
  });

  /* ---------- Validação e envio ---------- */
  function showError(msg, field) {
    const box = $("#formError"); box.textContent = msg; box.hidden = false;
    form.querySelectorAll("[aria-invalid]").forEach((n) => n.removeAttribute("aria-invalid"));
    if (field) { field.setAttribute("aria-invalid", "true"); field.focus(); }
    else box.scrollIntoView({ block: "nearest" });
  }
  function hideError() { $("#formError").hidden = true; form.querySelectorAll("[aria-invalid]").forEach((n) => n.removeAttribute("aria-invalid")); }
  form.addEventListener("input", (e) => { if (e.target.getAttribute("aria-invalid")) e.target.removeAttribute("aria-invalid"); });

  const clean = (s) => String(s || "").replace(/[\u0000-\u001f\u007f]/g, " ").replace(/\s+/g, " ").trim();

  function buildMessage(d) {
    const L = [];
    L.push("*Pedido · " + (loja.nome || "Cardápio") + "*", "");
    Object.entries(bag).forEach(([k, q]) => {
      const it = catalog.get(k);
      L.push(q + "x " + it.name + (it.variant ? ", " + it.variant : "") + " · " + money(it.price * q));
    });
    L.push("", "Subtotal: " + money(d.sub));
    if (d.mode === "entrega") L.push("Entrega: " + (d.fee ? money(d.fee) : "grátis"));
    L.push("*Total: " + money(d.sub + d.fee) + "*", "");
    L.push("Nome: " + d.name);
    if (d.mode === "entrega") L.push("Receber: entrega", "Endereço: " + d.addr);
    else if (d.mode === "retirada") L.push("Receber: retirada no local");
    L.push("Pagamento: " + d.pay + (d.change ? " (troco para " + d.change + ")" : ""));
    if (d.note) L.push("Obs.: " + d.note);
    return L.join("\n");
  }

  form.addEventListener("submit", (e) => {
    e.preventDefault();
    hideError();
    const sub = subtotal();
    if (!count()) return showError("Adicione pelo menos um item.");
    const min = entrega.pedidoMinimo || 0;
    if (min && sub < min) return showError("O pedido mínimo é " + money(min) + ".");
    if (!C.aceitarForaDoHorario && !openState().open) return showError("A loja está fechada agora. " + openState().text + ".");

    const name = clean($("#fName").value);
    if (name.length < 2) return showError("Digite seu nome.", $("#fName"));
    const mode = getMode();
    const addr = clean($("#fAddr").value);
    if (mode === "entrega" && addr.length < 8) return showError("Digite o endereço completo para entrega.", $("#fAddr"));

    let change = "";
    if (isCash() && clean($("#fChange").value)) {
      let raw = clean($("#fChange").value).replace(/[^\d,.]/g, "");
      if (raw.includes(",")) raw = raw.replace(/\./g, "").replace(",", ".");
      const val = Math.round(parseFloat(raw) * 100);
      if (!isFinite(val) || val <= 0) return showError("Digite o valor do troco só com números. Ex.: 50", $("#fChange"));
      if (val < sub + fee()) return showError("O valor para troco é menor que o total do pedido.", $("#fChange"));
      change = money(val);
    }

    const msg = buildMessage({ sub, fee: fee(), name, mode, addr, pay: getPay(), change, note: clean($("#fNote").value) });
    try { localStorage.setItem("cardapio:cliente", JSON.stringify({ nome: name, endereco: addr })); } catch (err) { /* ignora */ }

    const phone = String(loja.whatsapp || "").replace(/\D/g, "");
    const url = (phone ? "https://wa.me/" + phone : "https://wa.me/") + "?text=" + encodeURIComponent(msg);
    const fallback = $("#waFallback");
    fallback.href = url; fallback.hidden = false; // link de reserva caso o navegador bloqueie a abertura
    const link = el("a"); link.href = url; link.target = "_blank"; link.rel = "noopener";
    document.body.append(link); link.click(); link.remove();
    toast(openState().open ? "Abrindo o WhatsApp..." : "Abrindo o WhatsApp. A loja responde quando abrir.");
  });

  let toastTimer;
  function toast(text) {
    const t = $("#toast"); t.textContent = text; t.classList.add("is-visible");
    clearTimeout(toastTimer); toastTimer = setTimeout(() => t.classList.remove("is-visible"), 2600);
  }
})();
