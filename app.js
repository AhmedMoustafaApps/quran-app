const API = 'https://api.alquran.cloud/v1';
const $ = id => document.getElementById(id);
const store = {
  get(k, d) { try { return JSON.parse(localStorage.getItem(k)) ?? d; } catch { return d; } },
  set(k, v) { localStorage.setItem(k, JSON.stringify(v)); }
};
let surahs = [], current = null, fs = store.get('fs', 28), bookmarks = store.get('bm', []);
let playingIdx = -1, ayahList = [];

document.body.classList.toggle('dark', store.get('dark', false));
document.documentElement.style.setProperty('--fs', fs + 'px');

async function getJSON(url, cacheKey) {
  const cached = store.get(cacheKey, null);
  if (cached) return cached;
  const r = await fetch(url);
  if (!r.ok) throw new Error('network');
  const j = (await r.json()).data;
  try { store.set(cacheKey, j); } catch {}
  return j;
}

async function init() {
  try { surahs = await getJSON(API + '/surah', 'surahs'); }
  catch { $('surahs').innerHTML = '<li>تعذر التحميل، تأكد من الاتصال بالإنترنت</li>'; return; }
  renderList('');
  const last = store.get('last', null);
  if (last) {
    const s = surahs[last.n - 1];
    const el = $('resume');
    el.textContent = `متابعة القراءة: سورة ${s.name.replace('سُورَةُ ', '')} - آية ${last.a}`;
    el.classList.remove('hidden');
    el.onclick = () => openSurah(last.n, last.a);
  }
}

function renderList(q) {
  q = q.trim().toLowerCase();
  const ul = $('surahs'); ul.innerHTML = '';
  surahs.filter(s => !q || String(s.number) === q || s.name.includes(q) ||
      s.englishName.toLowerCase().includes(q) || s.englishNameTranslation.toLowerCase().includes(q))
    .forEach(s => {
      const li = document.createElement('li');
      li.innerHTML = `<span class="num">${s.number}</span>
        <span class="nm"><b>${s.name}</b><small>${s.englishName} - ${s.numberOfAyahs} آية - ${s.revelationType === 'Meccan' ? 'مكية' : 'مدنية'}</small></span>`;
      li.onclick = () => openSurah(s.number);
      ul.appendChild(li);
    });
}

async function openSurah(n, scrollTo) {
  current = n;
  $('listView').classList.add('hidden');
  $('readView').classList.remove('hidden');
  $('back').classList.remove('hidden');
  const s = surahs[n - 1];
  $('title').textContent = s.name;
  $('status').textContent = 'جاري التحميل...';
  $('ayahs').innerHTML = '';
  $('player').src = `https://cdn.islamic.network/quran/audio-surah/128/ar.alafasy/${n}.mp3`;
  $('bismillah').classList.toggle('hidden', n === 1 || n === 9);
  try {
    const ar = await getJSON(`${API}/surah/${n}/quran-uthmani`, 'ar' + n);
    let tr = null;
    try { tr = await getJSON(`${API}/surah/${n}/en.sahih`, 'en' + n); } catch {}
    ayahList = ar.ayahs;
    ar.ayahs.forEach((a, i) => {
      let text = a.text;
      if (i === 0 && n !== 1 && n !== 9) text = text.split(' ').slice(4).join(' ');
      const bm = bookmarks.some(b => b.n === n && b.a === a.numberInSurah);
      const d = document.createElement('div');
      d.className = 'ayah'; d.id = 'a' + a.numberInSurah;
      d.innerHTML = `<div class="ar">${text} ﴿${a.numberInSurah.toLocaleString('ar-EG')}﴾</div>
        <div class="tr ${$('showTr').checked ? '' : 'hidden'}">${tr ? tr.ayahs[i].text : ''}</div>
        <div class="act"><button class="play">▶ استماع</button><button class="bm ${bm ? 'on' : ''}">${bm ? '★' : '☆'} علامة</button></div>`;
      d.querySelector('.play').onclick = () => playAyah(i);
      d.querySelector('.bm').onclick = e => toggleBookmark(a.numberInSurah, e.target);
      d.addEventListener('click', () => store.set('last', { n, a: a.numberInSurah }));
      $('ayahs').appendChild(d);
    });
    $('status').textContent = '';
    if (scrollTo) $('a' + scrollTo)?.scrollIntoView();
    else store.set('last', { n, a: 1 });
  } catch {
    $('status').textContent = 'تعذر التحميل، تأكد من الاتصال بالإنترنت';
  }
}

function playAyah(i) {
  const p = $('player');
  playingIdx = i;
  p.src = `https://cdn.islamic.network/quran/audio/128/ar.alafasy/${ayahList[i].number}.mp3`;
  p.play();
  document.querySelectorAll('.ayah').forEach(e => e.classList.remove('playing'));
  const el = $('a' + ayahList[i].numberInSurah);
  el.classList.add('playing'); el.scrollIntoView({ block: 'center', behavior: 'smooth' });
}
$('player').addEventListener('ended', () => {
  if (playingIdx >= 0 && playingIdx + 1 < ayahList.length) playAyah(playingIdx + 1);
});

function toggleBookmark(a, btn) {
  const i = bookmarks.findIndex(b => b.n === current && b.a === a);
  if (i >= 0) bookmarks.splice(i, 1); else bookmarks.push({ n: current, a });
  store.set('bm', bookmarks);
  const on = i < 0;
  btn.classList.toggle('on', on); btn.textContent = (on ? '★' : '☆') + ' علامة';
}

$('back').onclick = () => {
  $('player').pause(); playingIdx = -1;
  $('readView').classList.add('hidden'); $('listView').classList.remove('hidden');
  $('back').classList.add('hidden'); $('title').textContent = 'القرآن الكريم';
};
$('search').oninput = e => renderList(e.target.value);
$('showTr').onchange = e => document.querySelectorAll('.ayah .tr').forEach(t => t.classList.toggle('hidden', !e.target.checked));
$('bigger').onclick = () => setFs(fs + 2);
$('smaller').onclick = () => setFs(fs - 2);
function setFs(v) { fs = Math.max(18, Math.min(56, v)); store.set('fs', fs); document.documentElement.style.setProperty('--fs', fs + 'px'); }
$('themeBtn').onclick = () => { document.body.classList.toggle('dark'); store.set('dark', document.body.classList.contains('dark')); };

init();
