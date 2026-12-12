/* =====================================================================
   MODELO "COMBOS" · lógica do site
   Lê window.DADOS (dados.js). Sem bibliotecas, sem servidor.
   Seções opcionais: caldos, avulsos, depoimentos (omitir = some do site).
   ===================================================================== */
(function () {
  "use strict";
  const D = window.DADOS;
  if (!D) return;

  /* ---------- Utilidades ---------- */
  const $ = (s, r = document) => r.querySelector(s);
  const $$ = (s, r = document) => [...r.querySelectorAll(s)];
  const brl = new Intl.NumberFormat("pt-BR", { style: "currency", currency: "BRL" });
  const money = (c) => brl.format(c / 100).replace(/ /g, " ");
  const el = (tag, cls, text) => { const n = document.createElement(tag); if (cls) n.className = cls; if (text != null) n.textContent = text; return n; };
  const norm = (s) => String(s || "").normalize("NFD").replace(/[̀-ͯ]/g, "").toLowerCase();
  const clean = (s) => String(s || "").replace(/[\u0000-\u001f\u007f]/g, " ").replace(/\s+/g, " ").trim();
  const reduce = matchMedia("(prefers-reduced-motion: reduce)").matches;
  const ICON = {
    plus: '<svg viewBox="0 0 24 24" aria-hidden="true"><path d="M12 5v14M5 12h14"/></svg>',
    minus: '<svg viewBox="0 0 24 24" aria-hidden="true"><path d="M5 12h14"/></svg>',
    cart: '<svg viewBox="0 0 24 24" aria-hidden="true"><path d="M3 4h2.2l2.2 10.5h10.2L20 7.5H6.3"/><circle cx="9.5" cy="19" r="1.5"/><circle cx="16.5" cy="19" r="1.5"/></svg>'
  };
  const L = D.loja, S = D.semana, C = D.caldos || null, AV = D.avulsos || [];
  const QUEM = L.responsavel || L.nome;
  const gram = (l) => (l.gramas == null || l.gramas === "" ? "" : typeof l.gramas === "number" ? l.gramas + "g" : String(l.gramas));
  const linhaById = (id) => D.linhas.find((l) => l.id === id);
  const saborById = (id) => S.sabores.find((s) => s.id === id);
  const SIZES = (l) => Object.keys(l.combos).map(Number).sort((a, b) => a - b);
  const comboPrice = (l, n) => l.combos[n];
  const comboRef = (l, n) => (l.referencia ? l.referencia * n : l.combos[n]);
  const maxDistinct = (n) => (S.maxSaboresPor10 ? Math.max(1, Math.ceil(n / 10)) * S.maxSaboresPor10 : Infinity);
  const avIndex = new Map();
  AV.forEach((cat) => cat.itens.forEach((it) => {
    if (it.variacoes && it.variacoes.length) it.variacoes.forEach((v, i) => avIndex.set(it.id + "::" + i, { nome: it.nome, variante: v.nome, preco: v.preco }));
    else avIndex.set(it.id, { nome: it.nome, variante: it.medida || null, preco: it.preco });
  }));
  const store = {
    get(k, fb) { try { const v = JSON.parse(localStorage.getItem(k)); return v == null ? fb : v; } catch (e) { return fb; } },
    set(k, v) { try { localStorage.setItem(k, JSON.stringify(v)); } catch (e) { /* modo privado */ } }
  };
  const KEY = "pedido:" + norm(L.nome).replace(/\W+/g, "-");

  /* ---------- Tema e textos ---------- */
  if (D.tema) Object.entries(D.tema).forEach(([k, v]) => document.documentElement.style.setProperty("--" + k, v));
  if (D.tema && D.tema["green-900"]) $('meta[name="theme-color"]').setAttribute("content", D.tema["green-900"]);
  document.title = L.nome + (L.complemento ? " · " + L.complemento : "");
  if (D.previa) { $("#previa").textContent = D.previa; $("#previa").hidden = false; }
  $("#nome").textContent = L.nome; $("#complemento").textContent = L.complemento || "";
  $("#tbNome").textContent = L.nome; $("#storeLogo").alt = "Logo da " + L.nome;
  $("#descricao").textContent = L.descricao;
  $("#status").textContent = L.status; $("#tbStatus").textContent = L.status;
  $("#aPartir").textContent = L.aPartirDe || "";
  (L.selos || []).forEach((s) => $("#selos").append(el("li", "", s)));
  const BN = D.banner || {};
  $("#ban1").textContent = BN.linha1 || ""; $("#banHi").textContent = BN.destaque || ""; $("#ban2").textContent = BN.linha2 || "";
  if (!BN.destaque) $("#banHi").parentNode.hidden = true;
  $("#avisoPix").textContent = D.avisoPix || ""; $("#cPix").textContent = D.avisoPix || "";
  $("#t-semana").textContent = S.titulo; $("#semanaNota").textContent = S.nota || "";
  $("#tabSemana").textContent = S.aba || "Sabores";
  $("#rodape").textContent = L.rodape || "";
  $("#footSmall").textContent = (L.cidade ? L.cidade + " · " : "") + "Pedido confirmado pelo WhatsApp";
  $("#cKicker").textContent = L.nome;
  $("#bCarolTxt").textContent = (L.responsavel ? "A " + L.responsavel : "A loja") + " escolhe os sabores para mim";
  const waBase = "https://wa.me/" + L.whatsapp;
  $("#waLink").href = waBase; $("#dockWa").href = waBase + "?text=" + encodeURIComponent("Olá, " + QUEM + "! Tenho uma dúvida sobre os pedidos.");
  $("#igLink").href = "https://instagram.com/" + encodeURIComponent(L.instagram); $("#igLink").textContent = "@" + L.instagram;
  if (!C) { $("#caldos").remove(); $("#tabCaldos").remove(); }
  else { $("#t-caldos").textContent = C.titulo || "Caldos"; $("#tabCaldos").textContent = C.aba || "Caldos"; $("#caldosSub").textContent = (C.medida || C.gramas + "g") + " · " + money(C.preco) + " cada." + (C.avisoMinimo ? " " + C.avisoMinimo + "." : ""); }
  if (!(D.depoimentos && D.depoimentos.length)) { $("#depoimentos").remove(); $("#tabDep").remove(); }
  else { $("#depSub").textContent = D.depoimentosSub || "O que dizem os clientes."; $("#depLove").textContent = D.depoimentosFrase || ""; }

  /* ---------- Carrossel ---------- */
  const track = $("#fotos"), dots = $("#fotosDots");
  (D.fotosCarrossel || []).forEach((src, i) => {
    const img = el("img"); img.src = src; img.alt = "Marmita da " + L.nome; img.loading = "lazy"; img.width = 320; img.height = 320;
    track.append(img); dots.append(el("i", i === 0 ? "on" : ""));
  });
  if (!track.children.length) $(".photos").remove();
  let dotRaf;
  track.addEventListener("scroll", () => {
    cancelAnimationFrame(dotRaf);
    dotRaf = requestAnimationFrame(() => {
      const imgs = track.children, pad = parseFloat(getComputedStyle(track).paddingLeft); let best = 0, bestD = Infinity;
      for (let i = 0; i < imgs.length; i++) { const d = Math.abs(imgs[i].offsetLeft - track.scrollLeft - pad); if (d < bestD) { bestD = d; best = i; } }
      $$("i", dots).forEach((d, i) => d.classList.toggle("on", i === best));
    });
  }, { passive: true });
  track.addEventListener("keydown", (e) => {
    if (e.key !== "ArrowRight" && e.key !== "ArrowLeft") return;
    e.preventDefault(); track.scrollBy({ left: (e.key === "ArrowRight" ? 1 : -1) * track.children[0].offsetWidth, behavior: reduce ? "auto" : "smooth" });
  });

  /* ---------- Componente de quantidade ---------- */
  function qtyCtrl({ value, max = 99, label, onChange }) {
    const w = el("div", "qty");
    const minus = el("button"); minus.type = "button"; minus.innerHTML = ICON.minus; minus.setAttribute("aria-label", "Remover 1 " + label);
    const out = el("output"); const plus = el("button"); plus.type = "button"; plus.innerHTML = ICON.plus; plus.setAttribute("aria-label", "Adicionar 1 " + label);
    const paint = (v, m) => { out.textContent = v; minus.disabled = v <= 0; plus.disabled = v >= m; w.classList.toggle("on", v > 0); };
    minus.addEventListener("click", () => onChange(-1)); plus.addEventListener("click", () => onChange(1));
    w.append(minus, out, plus); paint(value, max); w.paint = paint;
    return w;
  }

  /* ---------- Carrinho ---------- */
  const valid = (x) => (x.type === "combo" && linhaById(x.linha) && comboPrice(linhaById(x.linha), x.size)) ||
    (x.type === "caldo" && C && C.sabores.includes(x.nome)) || (x.type === "avulso" && avIndex.has(x.ref));
  let cart = store.get(KEY, []); cart = Array.isArray(cart) ? cart.filter(valid) : [];
  const save = () => store.set(KEY, cart);
  const lineUnit = (x) => x.type === "combo" ? comboPrice(linhaById(x.linha), x.size) : x.type === "caldo" ? C.preco : avIndex.get(x.ref).preco;
  const lineName = (x) => {
    if (x.type === "combo") { const l = linhaById(x.linha); return "Combo " + l.nome + (gram(l) ? " · " + gram(l) : "") + " (" + x.size + " marmitas)"; }
    if (x.type === "caldo") return x.nome + " · " + (C.medida || C.gramas + "g");
    const a = avIndex.get(x.ref); return a.nome + (a.variante ? " · " + a.variante : "");
  };
  const totals = () => {
    let sub = 0, ref = 0, marm = 0, outros = 0;
    cart.forEach((x) => {
      sub += lineUnit(x) * x.qty;
      if (x.type === "combo") { const l = linhaById(x.linha); ref += comboRef(l, x.size) * x.qty; marm += x.size * x.qty; }
      else { ref += lineUnit(x) * x.qty; outros += x.qty; }
    });
    return { sub, save: ref - sub, marm, outros, items: marm + outros };
  };
  const badge = $("#cartBadge");
  function renderBadge(bump) {
    const t = totals();
    badge.hidden = t.items === 0; badge.textContent = t.items;
    $("#cartFab").setAttribute("aria-label", t.items ? "Abrir pedido, " + t.items + " itens, " + money(t.sub) : "Abrir pedido");
    if (bump && !reduce) { badge.classList.remove("bump"); void badge.offsetWidth; badge.classList.add("bump"); }
  }

  /* ---------- Combos ---------- */
  const chosen = {}, selo = D.selosCombo || {};
  D.linhas.forEach((l) => {
    const sz = SIZES(l); chosen[l.id] = l.padrao && l.combos[l.padrao] ? l.padrao : sz[Math.floor((sz.length - 1) / 2)];
    const card = el("article", "combo"); card.dataset.search = norm([l.nome, gram(l), "combo", l.descricao].join(" "));
    const top = el("div", "combo-top"), txt = el("div"), h3 = el("h3");
    h3.append(l.nome); if (gram(l)) { h3.append(" · "); h3.append(el("span", "", gram(l))); }
    txt.append(h3, el("p", "combo-desc", l.descricao));
    const ph = el("div", "combo-photo"); const img = el("img"); img.src = l.foto; img.alt = ""; img.loading = "lazy"; img.width = 140; img.height = 140;
    ph.append(img); if (gram(l)) ph.append(el("b", "", gram(l))); top.append(txt, ph);
    const sizes = el("div", "sizes"); sizes.setAttribute("role", "radiogroup"); sizes.setAttribute("aria-label", "Tamanho do combo " + l.nome);
    sizes.style.gridTemplateColumns = "repeat(" + sz.length + ", minmax(0, 1fr))";
    const badgeLine = el("p", "badge-line"), row = el("div", "price-row"), pr = el("div");
    const add = el("button", "add-btn"); add.type = "button"; add.innerHTML = ICON.cart; add.append("Montar"); row.append(pr, add);
    function paint() {
      const n = chosen[l.id], p = comboPrice(l, n), r = comboRef(l, n), off = Math.round((1 - p / r) * 100);
      $$(".size", sizes).forEach((b) => { const on = +b.dataset.n === n; b.setAttribute("aria-checked", on); b.tabIndex = on ? 0 : -1; });
      badgeLine.textContent = selo[n] || "";
      pr.textContent = "";
      if (r > p) { const old = el("p"); old.append(el("span", "price-old", money(r)), el("span", "price-off", "-" + off + "%")); pr.append(old); }
      pr.append(el("p", "price-now", money(p)), el("p", "price-unit", money(p / n) + " por marmita"));
      add.setAttribute("aria-label", "Montar combo " + l.nome + " com " + n + " marmitas, " + money(p));
    }
    sz.forEach((n) => {
      const b = el("button", "size"); b.type = "button"; b.dataset.n = n; b.setAttribute("role", "radio");
      b.append(el("b", "", n), el("small", "", "marmitas"));
      b.setAttribute("aria-label", n + " marmitas, " + money(comboPrice(l, n)) + (selo[n] ? ", " + selo[n] : ""));
      b.addEventListener("click", () => { chosen[l.id] = n; paint(); }); sizes.append(b);
    });
    sizes.addEventListener("keydown", (e) => {
      const i = sz.indexOf(chosen[l.id]); let j = i;
      if (e.key === "ArrowRight" || e.key === "ArrowDown") j = Math.min(sz.length - 1, i + 1);
      else if (e.key === "ArrowLeft" || e.key === "ArrowUp") j = Math.max(0, i - 1); else return;
      e.preventDefault(); chosen[l.id] = sz[j]; paint(); $$(".size", sizes)[j].focus();
    });
    add.addEventListener("click", () => openBuilder(l.id, chosen[l.id]));
    card.append(top, sizes, badgeLine, row); $("#listaCombos").append(card); paint();
  });

  /* ---------- Sabores (vitrine) ---------- */
  let lastGroup = null;
  S.sabores.forEach((s) => {
    if (s.grupo && s.grupo !== lastGroup) { $("#listaSabores").append(el("li", "group-h", s.grupo)); lastGroup = s.grupo; }
    const li = el("li", "flavor"); li.dataset.search = norm(s.nome + " " + (s.acomp || "") + " " + (s.grupo || "") + " sabor");
    if (s.foto) { const img = el("img"); img.src = s.foto; img.alt = s.nome; img.loading = "lazy"; img.width = 76; img.height = 76; li.append(img); } else li.style.gridTemplateColumns = "1fr";
    const t = el("div"); t.append(el("h3", "", s.nome)); if (s.acomp) t.append(el("p", "", s.acomp)); li.append(t);
    $("#listaSabores").append(li);
  });

  /* ---------- Itens com quantidade (caldos e avulsos) ---------- */
  const qtyRows = {};
  function itemRow(ref, title, sub, line, label) {
    const li = el("li", "soup av-item"); li.dataset.search = norm(title + " " + sub);
    const t = el("div"); t.append(el("h3", "", title), el("p", "", sub));
    const get = () => cart.find((x) => x.ref === ref);
    const q = qtyCtrl({ value: get() ? get().qty : 0, label, onChange: (d) => {
      let x = get();
      if (!x && d > 0) { x = Object.assign({ key: ref, ref, qty: 0 }, line); cart.push(x); }
      if (!x) return;
      x.qty = Math.max(0, Math.min(99, x.qty + d));
      if (x.qty === 0) cart = cart.filter((y) => y !== x);
      save(); q.paint(x.qty, 99); renderBadge(d > 0);
      if (d > 0 && x.qty === 1) toast(label + " adicionado");
    } });
    qtyRows[ref] = q; li.append(t, q); return li;
  }
  const syncRows = () => Object.entries(qtyRows).forEach(([k, q]) => { const x = cart.find((y) => y.ref === k); q.paint(x ? x.qty : 0, 99); });
  if (C) C.sabores.forEach((nome) => $("#listaCaldos").append(itemRow("caldo:" + nome, nome, (C.medida || C.gramas + "g") + " · " + money(C.preco), { type: "caldo", nome }, nome)));
  AV.forEach((cat, ci) => {
    const id = "av-" + (ci + 1), sec = el("section", "sec"); sec.id = id;
    const h2 = el("h2", "sec-title", cat.nome); h2.id = id + "-t"; sec.setAttribute("aria-labelledby", h2.id); sec.append(h2);
    if (cat.nota) sec.append(el("p", "sec-sub", cat.nota));
    const ul = el("ul", "soups");
    cat.itens.forEach((it) => {
      const desc = it.descricao ? " · " + it.descricao : "";
      if (it.variacoes && it.variacoes.length) it.variacoes.forEach((v, vi) => ul.append(itemRow(it.id + "::" + vi, it.nome, v.nome + " · " + money(v.preco) + desc, { type: "avulso" }, it.nome + " " + v.nome)));
      else ul.append(itemRow(it.id, it.nome, (it.medida ? it.medida + " · " : "") + money(it.preco) + desc, { type: "avulso" }, it.nome));
    });
    sec.append(ul); $("#avulsos").append(sec);
    const tab = el("a", "tab", cat.aba || cat.nome); tab.href = "#" + id; $("#tabsAvulsos").append(tab);
  });

  /* ---------- Depoimentos e info ---------- */
  (D.depoimentos || []).forEach((q) => {
    const c = el("figure", "quote"); c.style.margin = "0"; c.dataset.search = norm(q);
    c.append(el("span", "quote-mark", "“"), el("p", "", q), el("span", "", "Cliente da " + L.nome)); $("#listaDep").append(c);
  });
  D.pagamentos.forEach((p) => { const li = el("li", "", p.nome); if (p.nota) li.append(el("small", "", p.nota)); $("#listaPag").append(li); });
  (D.info || []).forEach((i) => { const d = el("div"); d.append(el("dt", "", i.t), el("dd", "", i.d)); $("#listaInfo").append(d); });

  /* ---------- Cabeçalho compacto e abas ---------- */
  const topbar = $("#topbar");
  if ("IntersectionObserver" in window) {
    const heroObs = new IntersectionObserver(([e]) => {
      const on = !e.isIntersecting;
      document.body.classList.toggle("compact", on); topbar.classList.toggle("is-on", on);
      topbar.setAttribute("aria-hidden", on ? "false" : "true"); $("#tbSearch").tabIndex = on ? 0 : -1;
    }, { rootMargin: "-60px 0px 0px 0px" });
    heroObs.observe($(".search"));
    const tabs = $$(".tab");
    const spy = new IntersectionObserver((entries) => {
      entries.forEach((e) => {
        if (!e.isIntersecting) return;
        tabs.forEach((t) => t.removeAttribute("aria-current"));
        const t = tabs.find((t) => t.getAttribute("href") === "#" + e.target.id);
        if (t) { t.setAttribute("aria-current", "true"); t.scrollIntoView({ inline: "center", block: "nearest", behavior: reduce ? "auto" : "smooth" }); }
      });
    }, { rootMargin: "-35% 0px -55% 0px" });
    $$(".sec").forEach((s) => spy.observe(s));
  }
  $("#tbSearch").addEventListener("click", () => {
    $("#topo").scrollIntoView({ behavior: reduce ? "auto" : "smooth" });
    setTimeout(() => $("#busca").focus({ preventScroll: true }), reduce ? 0 : 450);
  });

  /* ---------- Busca ---------- */
  const busca = $("#busca");
  function runSearch() {
    const q = norm(clean(busca.value)); $("#buscaLimpar").hidden = !q; let any = false;
    $$(".sec").forEach((sec) => {
      const items = $$("[data-search]", sec);
      if (!items.length) { sec.classList.toggle("is-hidden-search", !!q); return; }
      let vis = 0;
      items.forEach((it) => { const ok = !q || q.split(" ").every((w) => it.dataset.search.includes(w)); it.classList.toggle("is-hidden-search", !ok); if (ok) vis++; });
      $$(".group-h", sec).forEach((g) => g.classList.toggle("is-hidden-search", !!q));
      sec.classList.toggle("is-hidden-search", !!q && vis === 0); if (vis) any = true;
    });
    $("#semResultado").hidden = !q || any; $("#termo").textContent = clean(busca.value);
  }
  busca.addEventListener("input", runSearch);
  busca.addEventListener("keydown", (e) => { if (e.key === "Enter") { e.preventDefault(); busca.blur(); $("#cardapio").scrollIntoView({ behavior: reduce ? "auto" : "smooth" }); } });
  const clearSearch = () => { busca.value = ""; runSearch(); busca.focus(); };
  $("#buscaLimpar").addEventListener("click", clearSearch); $("#limpar2").addEventListener("click", clearSearch);

  /* ---------- Folhas (dialog) ---------- */
  let lastFocus = null;
  function openSheet(d) { lastFocus = document.activeElement; if (typeof d.showModal === "function") d.showModal(); else d.setAttribute("open", ""); document.documentElement.style.overflow = "hidden"; }
  function closeSheet(d) {
    if (!d.open) return;
    const done = () => { d.classList.remove("closing"); if (d.open) d.close(); };
    if (reduce) return done();
    d.classList.add("closing"); let fin = false; const f = () => { if (!fin) { fin = true; done(); } };
    d.addEventListener("animationend", f, { once: true }); setTimeout(f, 380);
  }
  $$("dialog.sheet").forEach((d) => {
    d.addEventListener("cancel", (e) => { e.preventDefault(); closeSheet(d); });
    d.addEventListener("click", (e) => { if (e.target === d) closeSheet(d); });
    d.addEventListener("close", () => { if (!$$("dialog[open]").length) document.documentElement.style.overflow = ""; if (lastFocus) lastFocus.focus({ preventScroll: true }); });
    $$("[data-close]", d).forEach((b) => b.addEventListener("click", () => closeSheet(d)));
  });

  /* ---------- Montar combo ---------- */
  const Bd = { linha: null, size: 0, pick: {}, carol: false };
  const builder = $("#builder"), bList = $("#bList"), bAdd = $("#bAdd"), pickCtrls = {};
  const picked = () => Object.values(Bd.pick).reduce((a, b) => a + b, 0);
  const distinct = () => Object.keys(Bd.pick).length;
  $("#bCarolWrap").hidden = !S.carolEscolhe;
  let lg = null;
  S.sabores.forEach((s) => {
    if (s.grupo && s.grupo !== lg) { bList.append(el("li", "group-h", s.grupo)); lg = s.grupo; }
    const li = el("li", "pick");
    if (s.foto) { const img = el("img"); img.src = s.foto; img.alt = ""; img.loading = "lazy"; img.width = 56; img.height = 56; li.append(img); } else li.style.gridTemplateColumns = "1fr auto";
    const t = el("div"); t.append(el("h3", "", s.nome)); if (s.acomp) t.append(el("p", "", s.acomp));
    const q = qtyCtrl({ value: 0, label: s.nome, onChange: (d) => {
      const cur = Bd.pick[s.id] || 0, nv = cur + d;
      if (nv < 0 || (d > 0 && picked() >= Bd.size) || (d > 0 && !cur && distinct() >= maxDistinct(Bd.size))) return;
      if (nv === 0) delete Bd.pick[s.id]; else Bd.pick[s.id] = nv;
      paintBuilder();
    } });
    pickCtrls[s.id] = q; li.append(t, q); bList.append(li);
  });
  function trimPick() {
    let over = picked() - Bd.size;
    Object.keys(Bd.pick).reverse().forEach((k) => { if (over <= 0) return; const t = Math.min(over, Bd.pick[k]); Bd.pick[k] -= t; over -= t; if (!Bd.pick[k]) delete Bd.pick[k]; });
    while (distinct() > maxDistinct(Bd.size)) delete Bd.pick[Object.keys(Bd.pick).pop()];
  }
  $("#bCarol").addEventListener("change", (e) => { Bd.carol = e.target.checked; paintBuilder(); });
  function paintSizes() {
    const l = linhaById(Bd.linha), box = $("#bSizes"); box.textContent = "";
    box.style.gridTemplateColumns = "repeat(" + SIZES(l).length + ", minmax(0, 1fr))";
    SIZES(l).forEach((n) => {
      const b = el("button", "size"); b.type = "button"; b.dataset.n = n; b.setAttribute("role", "radio");
      b.append(el("b", "", n), el("small", "", "marmitas")); b.setAttribute("aria-label", n + " marmitas");
      b.addEventListener("click", () => { Bd.size = n; trimPick(); paintBuilder(); }); box.append(b);
    });
  }
  function paintBuilder() {
    const l = linhaById(Bd.linha), n = Bd.size, p = comboPrice(l, n), r = comboRef(l, n), got = picked(), md = maxDistinct(n);
    $("#bKicker").textContent = "Montar combo"; $("#bTitle").textContent = l.nome + (gram(l) ? " · " + gram(l) : "");
    $$("#bSizes .size").forEach((b) => { const on = +b.dataset.n === n; b.setAttribute("aria-checked", on); b.tabIndex = on ? 0 : -1; });
    const bp = $("#bPrice"); bp.textContent = "";
    bp.append(el("strong", "", money(p)), el("span", "", money(p / n) + " por marmita"));
    if (r > p) bp.append(el("em", "", "Economia de " + money(r - p)));
    const ok = Bd.carol || got === n;
    const c = $("#bCounter"); c.textContent = ""; c.classList.toggle("done", ok);
    c.append(Bd.carol ? QUEM + " vai escolher os " + n + " sabores" : got === n ? "Combo completo: " + n + " de " + n + " marmitas" : got + " de " + n + " marmitas escolhidas");
    if (md !== Infinity && !Bd.carol) c.append(el("small", "", " · até " + md + " sabores diferentes (" + distinct() + " escolhidos)"));
    const bar = el("span", "bar"); const fill = el("i"); fill.style.width = (Bd.carol ? 100 : (got / n) * 100) + "%"; bar.append(fill); c.append(bar);
    bList.classList.toggle("off", Bd.carol);
    S.sabores.forEach((s) => { const cur = Bd.pick[s.id] || 0, blocked = !cur && distinct() >= md; pickCtrls[s.id].paint(cur, blocked ? 0 : cur + (n - got)); });
    bAdd.disabled = !ok; bAdd.textContent = "Adicionar combo · " + money(p);
    $("#bHint").textContent = ok ? "" : "Faltam " + (n - got) + (n - got === 1 ? " marmita" : " marmitas") + " para fechar o combo de " + n + ".";
  }
  function openBuilder(linha, size) {
    Bd.linha = linha; Bd.size = size; Bd.pick = {}; Bd.carol = false;
    $("#bCarol").checked = false; $("#bObs").value = ""; bAdd.classList.remove("ok");
    paintSizes(); paintBuilder(); openSheet(builder); $("#builder .sheet-body").scrollTop = 0;
  }
  bAdd.addEventListener("click", () => {
    if (bAdd.disabled) return;
    const pick = Bd.carol ? {} : { ...Bd.pick }, obs = clean($("#bObs").value);
    const sig = JSON.stringify([Bd.linha, Bd.size, Bd.carol, Object.entries(pick).sort(), obs]);
    const ex = cart.find((x) => x.type === "combo" && x.sig === sig);
    if (ex) ex.qty = Math.min(20, ex.qty + 1);
    else cart.push({ key: "combo:" + Date.now(), type: "combo", sig, linha: Bd.linha, size: Bd.size, carol: Bd.carol, pick, obs, qty: 1 });
    save(); renderBadge(true); bAdd.classList.add("ok"); bAdd.textContent = "Combo adicionado ✓";
    setTimeout(() => closeSheet(builder), reduce ? 0 : 450); toast("Combo adicionado ao pedido");
  });

  /* ---------- Pedido ---------- */
  const cartD = $("#cart"), form = $("#orderForm"), E = D.entrega || {};
  const modes = [{ v: "entrega", t: "Entrega" }].concat(E.retirada ? [{ v: "retirada", t: "Retirada" }] : []);
  function chips(box, name, opts, val) {
    opts.forEach((o) => { const lab = el("label", "chip"); const i = el("input"); i.type = "radio"; i.name = name; i.value = o.v; i.checked = o.v === val; lab.append(i, el("span", "", o.t)); box.append(lab); });
  }
  const F = store.get(KEY + ":form", {});
  chips($("#fModo"), "modo", modes, modes.some((m) => m.v === F.modo) ? F.modo : "entrega");
  if (modes.length === 1) $("#fModoWrap").hidden = true;
  chips($("#fPag"), "pag", D.pagamentos.map((p) => ({ v: p.id, t: p.nome })), D.pagamentos.some((p) => p.id === F.pag) ? F.pag : D.pagamentos[0].id);
  ["fNome", "fEnd", "fBairro", "fComp"].forEach((id) => { if (F[id]) $("#" + id).value = F[id]; });
  const pad = (n) => String(n).padStart(2, "0");
  const ymd = (d) => d.getFullYear() + "-" + pad(d.getMonth() + 1) + "-" + pad(d.getDate());
  const minDate = () => { const d = new Date(); d.setDate(d.getDate() + (E.antecedenciaDias || 0)); return ymd(d); };
  $("#fData").min = minDate();
  const getModo = () => (form.querySelector('input[name="modo"]:checked') || {}).value || "entrega";
  const getPag = () => D.pagamentos.find((p) => p.id === (form.querySelector('input[name="pag"]:checked') || {}).value) || D.pagamentos[0];
  function syncForm() { const m = getModo(); $("#addrBox").hidden = m !== "entrega"; $("#retiradaInfo").hidden = m !== "retirada"; $("#pagNota").textContent = getPag().nota || ""; renderSums(); }
  function persistForm() { const o = { modo: getModo(), pag: getPag().id }; ["fNome", "fEnd", "fBairro", "fComp"].forEach((id) => (o[id] = $("#" + id).value)); store.set(KEY + ":form", o); }
  form.addEventListener("change", (e) => { if (e.target.name === "modo" || e.target.name === "pag") syncForm(); persistForm(); });
  form.addEventListener("input", (e) => { if (e.target.getAttribute("aria-invalid")) setErr(e.target, ""); persistForm(); });

  function renderSums() {
    const t = totals(), s = $("#cSums"); s.textContent = "";
    const row = (a, b, cls) => { const d = el("div", cls || ""); d.append(el("dt", "", a), el("dd", "", b)); s.append(d); };
    if (t.marm) row("Total de marmitas", String(t.marm));
    if (t.outros) row("Outros itens", String(t.outros));
    row("Subtotal dos produtos", money(t.sub));
    if (t.save > 0) row("Economia dos combos", "- " + money(t.save) + " já aplicada", "save");
    row("Taxa de entrega", getModo() === "retirada" ? "Retirada (a confirmar)" : E.taxa ? money(E.taxa) : "A confirmar no WhatsApp");
    row("Total dos produtos", money(t.sub), "total");
  }
  function renderCart() {
    const box = $("#cLines"); box.textContent = "";
    const empty = cart.length === 0;
    $("#cEmpty").hidden = !empty; $("#cFull").hidden = empty; $("#cFoot").hidden = empty;
    cart.forEach((x) => {
      const li = el("li", "line"), head = el("div", "line-head"), name = el("p", "line-name");
      name.append(lineName(x));
      if (x.type === "combo") name.append(el("small", "", money(lineUnit(x) / x.size) + " por marmita"));
      head.append(name, el("p", "line-total", money(lineUnit(x) * x.qty))); li.append(head);
      if (x.type === "combo") {
        const ul = el("ul", "line-flavors");
        if (x.carol) ul.append(el("li", "", QUEM + " escolhe os sabores"));
        else Object.entries(x.pick).forEach(([id, n]) => { const s = saborById(id); ul.append(el("li", "", n + "x " + (s ? s.nome : id))); });
        li.append(ul); if (x.obs) li.append(el("p", "line-obs", "Obs.: " + x.obs));
      }
      const foot = el("div", "line-foot");
      foot.append(el("span", "line-unit", (x.type === "combo" ? "Combo: " : "Unidade: ") + money(lineUnit(x))));
      foot.append(qtyCtrl({ value: x.qty, max: x.type === "combo" ? 20 : 99, label: lineName(x), onChange: (d) => {
        x.qty += d; if (x.qty <= 0) cart = cart.filter((y) => y !== x);
        save(); renderBadge(false); renderCart(); syncRows();
      } }));
      li.append(foot); box.append(li);
    });
    syncForm();
  }
  const openCart = () => { renderCart(); clearErrs(); $("#waFallback").hidden = true; openSheet(cartD); $("#cart .sheet-body").scrollTop = 0; };
  $("#cartFab").addEventListener("click", openCart); $("#dockPedido").addEventListener("click", openCart);
  $("#cGoCombos").addEventListener("click", () => { closeSheet(cartD); setTimeout(() => $("#combos").scrollIntoView({ behavior: reduce ? "auto" : "smooth" }), 300); });
  let armed = null;
  $("#cClear").addEventListener("click", (e) => {
    const b = e.currentTarget;
    if (!armed) { b.textContent = "Toque de novo para limpar"; armed = setTimeout(() => { armed = null; b.textContent = "Limpar pedido"; }, 3000); return; }
    clearTimeout(armed); armed = null; b.textContent = "Limpar pedido";
    cart = []; save(); renderBadge(false); renderCart(); syncRows();
  });

  /* ---------- Validação e envio ---------- */
  function setErr(input, msg) { const p = $('.err[data-for="' + input.id + '"]'); if (p) p.textContent = msg; if (msg) input.setAttribute("aria-invalid", "true"); else input.removeAttribute("aria-invalid"); }
  const clearErrs = () => $$("[aria-invalid]", form).forEach((i) => setErr(i, ""));
  const dataBR = (s) => { const [y, m, d] = s.split("-"); const wd = ["domingo", "segunda", "terça", "quarta", "quinta", "sexta", "sábado"][new Date(+y, +m - 1, +d).getDay()]; return d + "/" + m + "/" + y + " (" + wd + ")"; };
  function buildMessage(f) {
    const t = totals(), M = [];
    M.push("Olá, " + QUEM + "! Quero fazer um pedido pelo site da " + L.nome + ". Pode confirmar, por favor?", "");
    M.push("*Nome:* " + f.nome, "*Entrega ou retirada:* " + (f.modo === "entrega" ? "Entrega" : "Retirada"));
    M.push("*Endereço:* " + (f.modo === "entrega" ? f.end + " · " + f.bairro + (f.comp ? " · " + f.comp : "") : "Retirada no local"));
    M.push("*Data desejada:* " + dataBR(f.data), "*Pagamento:* " + f.pag.nome, "", "*Pedido:*");
    cart.forEach((x, i) => {
      const u = lineUnit(x);
      M.push((i + 1) + ". " + x.qty + "x " + lineName(x));
      if (x.type === "combo") {
        if (x.carol) M.push("   Sabores: " + QUEM + " escolhe");
        else { M.push("   Sabores escolhidos:"); Object.entries(x.pick).forEach(([id, n]) => { const s = saborById(id); M.push("   - " + n + "x " + (s ? s.nome : id)); }); }
        if (x.obs) M.push("   Observação do item: " + x.obs);
        M.push("   Valor do combo: " + money(u) + " (" + money(u / x.size) + " por marmita)" + (x.qty > 1 ? " | Subtotal: " + money(u * x.qty) : ""));
      } else M.push("   Unitário: " + money(u) + " | Subtotal: " + money(u * x.qty));
      M.push("");
    });
    if (t.marm) M.push("*Total de marmitas:* " + t.marm);
    if (t.outros) M.push("*Outros itens:* " + t.outros);
    M.push("*Subtotal dos produtos:* " + money(t.sub));
    if (t.save > 0) M.push("*Economia dos combos:* " + money(t.save));
    M.push("*Taxa de entrega:* " + (f.modo === "retirada" ? "retirada (a confirmar)" : E.taxa ? money(E.taxa) : "a confirmar"));
    M.push("*Total dos produtos:* " + money(t.sub));
    if (f.pag.nota && /acr[eé]scimo/i.test(f.pag.nota)) M.push("*Pagamento:* ciente de que pode haver acréscimo, a confirmar.");
    M.push("", "*Observações:* " + (f.obs || "Nenhuma"), "", "Aguardo a confirmação de disponibilidade, taxa de entrega, valor final e horário. Obrigado(a)!");
    return M.join("\n");
  }
  form.addEventListener("submit", (e) => {
    e.preventDefault(); clearErrs(); if (!cart.length) return;
    const f = { nome: clean($("#fNome").value), modo: getModo(), end: clean($("#fEnd").value), bairro: clean($("#fBairro").value), comp: clean($("#fComp").value), data: $("#fData").value, pag: getPag(), obs: clean($("#fObs").value) };
    const errs = [];
    if (f.nome.length < 2) errs.push([$("#fNome"), "Digite seu nome."]);
    if (f.modo === "entrega" && f.end.length < 5) errs.push([$("#fEnd"), "Digite a rua e o número."]);
    if (f.modo === "entrega" && f.bairro.length < 2) errs.push([$("#fBairro"), "Digite o bairro."]);
    if (!f.data) errs.push([$("#fData"), "Escolha a data de entrega."]);
    else if (f.data < minDate()) errs.push([$("#fData"), "Escolha uma data a partir de " + dataBR(minDate()) + "."]);
    if (errs.length) { errs.forEach(([i, m]) => setErr(i, m)); errs[0][0].focus({ preventScroll: true }); errs[0][0].scrollIntoView({ block: "center", behavior: reduce ? "auto" : "smooth" }); return; }
    const url = waBase + "?text=" + encodeURIComponent(buildMessage(f));
    const fb = $("#waFallback"); fb.href = url; fb.hidden = false;
    const a = el("a"); a.href = url; a.target = "_blank"; a.rel = "noopener"; document.body.append(a); a.click(); a.remove();
    toast("Abrindo o WhatsApp...");
  });

  let tt;
  function toast(msg) { const t = $("#toast"); t.textContent = msg; t.classList.add("on"); clearTimeout(tt); tt = setTimeout(() => t.classList.remove("on"), 2200); }
  renderBadge(false);
})();
