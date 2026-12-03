// Dashboard generik DWO: membaca window.DASH (config.js), memanggil REST API Cube Core, menggambar dengan Chart.js.
// Anda TIDAK perlu mengubah file ini. Semua isi dashboard diatur di config.js.
const C = window.DASH;
const PAL = ['#0072B2', '#E69F00', '#009E73', '#D55E00', '#CC79A7', '#56B4E9', '#F0E442', '#000000']; // Okabe–Ito
const state = { filters: {}, month: '', drill: {} };
const charts = {};
Chart.defaults.animation.duration = 400;
const el = (id) => document.getElementById(id);

async function cubeLoad(query) {
  const res = await fetch(C.apiUrl + '/load', {
    method: 'POST',
    headers: { 'Content-Type': 'application/json', Authorization: C.token },
    body: JSON.stringify({ query }),
  });
  const json = await res.json();
  if (json.error) throw new Error(json.error);
  return json.data;
}

const FMT = {
  rp: (v) => 'Rp ' + Math.round(+v).toLocaleString('id-ID'),
  jt: (v) => 'Rp ' + (+v / 1e6).toLocaleString('id-ID', { maximumFractionDigits: 1 }) + ' jt',
  int: (v) => Math.round(+v).toLocaleString('id-ID'),
  dec: (v) => (+v).toLocaleString('id-ID', { maximumFractionDigits: 2 }),
  kg: (v) => (+v).toLocaleString('id-ID', { maximumFractionDigits: 1 }) + ' kg',
  pct: (v) => (+v).toLocaleString('id-ID', { maximumFractionDigits: 1 }) + ' %',
  hari: (v) => (+v).toLocaleString('id-ID', { maximumFractionDigits: 1 }) + ' hari',
};
const fmt = (f, v) => (v === null || v === undefined || v === '' ? '–' : (FMT[f] || FMT.dec)(v));
const cubeOf = (m) => m.split('.')[0];

function range() {
  if (!state.month) return C.range;
  const [y, m] = state.month.split('-').map(Number);
  const last = new Date(y, m, 0).getDate();
  return [`${state.month}-01`, `${state.month}-${String(last).padStart(2, '0')}`];
}

// Susun query Cube: filter global hanya dipasang pada cube yang terhubung dengan dimensi filter itu.
function q({ measures, dimensions = [], time, granularity, extraFilters = [], order, limit }) {
  const cube = cubeOf(measures[0]);
  const filters = [...extraFilters];
  for (const f of C.filters) {
    const v = state.filters[f.id];
    if (v && (!f.cubes || f.cubes.includes(cube))) filters.push({ member: f.member, operator: 'equals', values: [v] });
  }
  const query = { measures, dimensions, filters };
  const t = time || C.time[cube];
  if (t) query.timeDimensions = [{ dimension: t, dateRange: range(), ...(granularity ? { granularity } : {}) }];
  if (order) query.order = order;
  if (limit) query.limit = limit;
  return query;
}

async function buildFilters() {
  const box = el('filters');
  for (const f of C.filters) {
    const lab = document.createElement('label');
    lab.textContent = f.label;
    const sel = document.createElement('select');
    sel.innerHTML = '<option value="">Semua</option>';
    try {
      const rows = await cubeLoad({ dimensions: [f.member], order: { [f.member]: 'asc' } });
      rows.forEach((r) => { const o = document.createElement('option'); o.textContent = r[f.member]; sel.appendChild(o); });
    } catch (e) { console.error(e); }
    sel.onchange = () => { state.filters[f.id] = sel.value; refresh(); };
    lab.appendChild(sel); box.appendChild(lab);
  }
  const lab = document.createElement('label');
  lab.textContent = 'Bulan';
  const sel = document.createElement('select');
  sel.innerHTML = '<option value="">Semua (' + C.range[0].slice(0, 7) + ' s.d. ' + C.range[1].slice(0, 7) + ')</option>' +
    C.months.map((m) => `<option value="${m[0]}">${m[1]}</option>`).join('');
  sel.onchange = () => { state.month = sel.value; refresh(); };
  lab.appendChild(sel); box.appendChild(lab);
}

function buildLayout() {
  el('judul').textContent = C.title; el('subjudul').textContent = C.subtitle;
  document.title = C.title;
  el('kpis').innerHTML = C.kpis.map((k, i) =>
    `<div class="kpi"><span class="lbl">${k.label}</span><span class="val" id="kpi${i}">…</span><span class="note">${k.note || ''}</span></div>`).join('');
  el('charts').innerHTML = C.charts.map((c) =>
    `<div class="card ${c.wide ? 'wide' : ''}"><h2 id="t-${c.id}">${c.title} <small>${c.subtitle || ''}</small></h2><div id="w-${c.id}" style="flex:1;min-height:0;min-width:0;display:flex;position:relative"><canvas id="${c.id}"></canvas></div></div>`).join('');
}

async function loadKpi(k, i) {
  try {
    const rows = await cubeLoad(q({ measures: [k.measure], time: k.time }));
    el('kpi' + i).textContent = fmt(k.fmt, (rows[0] || {})[k.measure]);
  } catch (e) { el('kpi' + i).innerHTML = '<span class="err">' + e.message.slice(0, 120) + '</span>'; }
}

function setBody(c, html) {
  if (charts[c.id]) { charts[c.id].destroy(); delete charts[c.id]; }
  el('w-' + c.id).innerHTML = html || `<canvas id="${c.id}"></canvas>`;
}

function draw(c, type, labels, datasets, onClick) {
  setBody(c);
  const horizontal = type === 'barh';
  charts[c.id] = new Chart(el(c.id), {
    type: horizontal ? 'bar' : type,
    data: { labels, datasets },
    options: {
      maintainAspectRatio: false, indexAxis: horizontal ? 'y' : 'x', onClick,
      plugins: { legend: { display: datasets.length > 1, position: 'bottom' },
        tooltip: { callbacks: { label: (x) => `${x.dataset.label}: ${fmt(c.fmt, horizontal ? x.parsed.x : x.parsed.y)}` } } },
      scales: { [horizontal ? 'x' : 'y']: { beginAtZero: true, ticks: { callback: (v) => fmt(c.axisFmt || c.fmt, v) } } },
    },
  });
}

const timeLabel = (iso, g) => g === 'month' ? new Date(iso).toLocaleDateString('id-ID', { month: 'short', year: 'numeric' })
  : new Date(iso).toLocaleDateString('id-ID', { day: 'numeric', month: 'short' });

async function loadChart(c) {
  try {
    // Grafik tujuan drill-down: tunggu sampai pengguna mengklik grafik induk
    let extra = [];
    if (c.drillFrom) {
      const v = state.drill[c.drillFrom.chart];
      if (!v) { setBody(c, `<p class="hint">Klik salah satu batang pada grafik “${C.charts.find((x) => x.id === c.drillFrom.chart).title}” untuk melihat rinciannya.</p>`); return; }
      extra = [{ member: c.drillFrom.member, operator: 'equals', values: [v] }];
      el('t-' + c.id).innerHTML = `${c.title}: ${v} <small>${c.subtitle || ''}</small>`;
    }
    const series = c.series || [{ measure: c.measure, label: c.label || c.title }];
    if (c.granularity) {
      // Sumbu X = waktu. Satu query per seri (boleh dari cube berbeda = drill-across), atau pivot per seriesBy.
      const results = await Promise.all(series.map((s) => cubeLoad(q({
        measures: [s.measure], dimensions: c.seriesBy ? [c.seriesBy] : [], time: s.time, granularity: c.granularity, extraFilters: extra,
      }))));
      const tkey = (s) => (s.time || C.time[cubeOf(s.measure)]) + '.' + c.granularity;
      const xs = [...new Set(results.flatMap((rows, i) => rows.map((r) => r[tkey(series[i])])))].filter(Boolean).sort();
      let datasets = [];
      if (c.seriesBy) {
        const rows = results[0]; const s = series[0];
        const groups = [...new Set(rows.map((r) => r[c.seriesBy]))].sort();
        datasets = groups.map((g, i) => ({ label: g, borderColor: PAL[i % 8], backgroundColor: PAL[i % 8], tension: 0, pointRadius: c.granularity === 'day' ? 0 : 3,
          data: xs.map((x) => +((rows.find((r) => r[c.seriesBy] === g && r[tkey(s)] === x) || {})[s.measure] || 0)) }));
      } else {
        datasets = series.map((s, i) => ({ label: s.label, borderColor: PAL[i % 8], backgroundColor: PAL[i % 8], tension: 0, pointRadius: c.granularity === 'day' ? 0 : 3,
          data: xs.map((x) => +((results[i].find((r) => r[tkey(s)] === x) || {})[s.measure] || 0)) }));
      }
      draw(c, c.type, xs.map((x) => timeLabel(x, c.granularity)), datasets);
      return;
    }
    // Sumbu X = kategori (dimensi)
    const results = await Promise.all(series.map((s) => cubeLoad(q({
      measures: [s.measure], dimensions: [c.dimension], time: s.time, extraFilters: extra,
      order: { [s.measure]: 'desc' }, limit: c.limit,
    }))));
    let labels = results[0].map((r) => r[c.dimension]);
    let datasets;
    if (c.compute === 'ratio') {
      // drill-across: nilai = seri pertama / seri kedua x 100, per anggota dimensi yang sama
      const num = Object.fromEntries(results[0].map((r) => [r[c.dimension], +r[series[0].measure]]));
      const den = Object.fromEntries(results[1].map((r) => [r[c.dimension], +r[series[1].measure]]));
      labels = Object.keys(den).filter((k) => den[k] > 0).sort((a, b) => (num[b] || 0) / den[b] - (num[a] || 0) / den[a]);
      datasets = [{ label: c.label || c.title, backgroundColor: PAL[0], data: labels.map((k) => 100 * (num[k] || 0) / den[k]) }];
    } else {
      datasets = series.map((s, i) => ({ label: s.label, data: labels.map((l) => +((results[i].find((r) => r[c.dimension] === l) || {})[s.measure] || 0)),
        backgroundColor: c.drillTo ? labels.map((l) => (l === state.drill[c.id] ? PAL[1] : PAL[0])) : PAL[i % 8] }));
    }
    const onClick = c.drillTo ? (evt, els) => {
      if (!els.length) return;
      const v = labels[els[0].index];
      state.drill[c.id] = state.drill[c.id] === v ? null : v;
      loadChart(c); C.charts.filter((x) => x.drillFrom && x.drillFrom.chart === c.id).forEach(loadChart);
    } : undefined;
    draw(c, c.type, labels, datasets, onClick);
  } catch (e) { setBody(c, '<p class="err">' + e.message.slice(0, 300) + '</p>'); }
}

async function refresh() {
  await Promise.all([...C.kpis.map(loadKpi), ...C.charts.map(loadChart)]);
  document.body.dataset.ready = '1';
}

buildLayout();
buildFilters().then(refresh);
