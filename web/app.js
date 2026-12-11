const STORAGE_KEY = 'cloudpet_web_v1';

const SPECIES = {
  cat: { name: '小橘猫', emoji: '🐱', body: '#FFB870', belly: '#FFF5E8', earInner: '#FFB3BA' },
  dog: { name: '小柴犬', emoji: '🐶', body: '#F0A15C', belly: '#FFF5E8', earInner: '#D48042' },
  rabbit: { name: '垂耳兔', emoji: '🐰', body: '#FFF5F7', belly: '#FFE3EA', earInner: '#FFB3BA' },
  panda: { name: '团子熊', emoji: '🐼', body: '#FAFAFC', belly: '#36363D', earInner: '#36363D' }
};

const THEMES = [
  { id: 'cream', name: '奶油暖阳', swatch: 'linear-gradient(135deg,#fff5ea,#ffe3c9)' },
  { id: 'sakura', name: '樱花甜梦', swatch: 'linear-gradient(135deg,#ffedf3,#ffd4e3)' },
  { id: 'mint', name: '森林薄荷', swatch: 'linear-gradient(135deg,#e8fbf0,#cff3df)' },
  { id: 'night', name: '星空夜色', swatch: 'linear-gradient(135deg,#232a45,#38335c)' }
];

const ITEMS = [
  { id: 'snack', name: '小饼干', emoji: '🍪', price: 15, hunger: 20, happy: 8, energy: 0, desc: '松脆香甜，补充少量饱食度' },
  { id: 'feast', name: '豪华便当', emoji: '🍱', price: 35, hunger: 45, happy: 20, energy: 5, desc: '营养均衡大餐，心情也变好' },
  { id: 'toy', name: '毛线球', emoji: '🧶', price: 25, hunger: -5, happy: 30, energy: -8, desc: '超解压玩具，快乐值飙升' },
  { id: 'candy', name: '元气糖果', emoji: '🍬', price: 30, hunger: 5, happy: 15, energy: 35, desc: '快速恢复精力，元气满满' }
];

const QUOTES = [
  '今天也要元气满满哦~',
  '主人摸摸头，最喜欢你啦！',
  '有没有偷偷想我呀？',
  '记得多喝水休息一下~',
  '陪你一起加油鸭！'
];

function defaultState() {
  return {
    name: '团子',
    species: 'cat',
    theme: 'cream',
    hunger: 80,
    happiness: 85,
    energy: 90,
    isSleeping: false,
    level: 1,
    exp: 0,
    coins: 60,
    inventory: { snack: 2 },
    diary: [{ time: Date.now(), text: '来到了你的手机小窝，请多多关照~' }],
    lastCheckInDay: null,
    focusEndTime: null,
    lastUpdated: Date.now()
  };
}

let state = loadState();
let selectedSpecies = state.species;
let bubbleTimer = null;
let toastTimer = null;

function loadState() {
  try {
    const raw = localStorage.getItem(STORAGE_KEY);
    if (!raw) return defaultState();
    const parsed = JSON.parse(raw);
    return applyDecay({ ...defaultState(), ...parsed });
  } catch {
    return defaultState();
  }
}

function saveState() {
  localStorage.setItem(STORAGE_KEY, JSON.stringify(state));
}

function applyDecay(s) {
  const now = Date.now();
  if (s.focusEndTime && s.focusEndTime <= now) {
    s.focusEndTime = null;
    gainProgress(s, 30, 25);
    addDiary(s, '一起完成了专注时光，获得 25 金币和 30 经验！');
  }
  const hours = Math.max(0, (now - s.lastUpdated) / 3600000);
  if (hours >= 0.05) {
    s.hunger = clamp(s.hunger - Math.floor(hours * 6));
    s.happiness = clamp(s.happiness - Math.floor(hours * 5));
    s.energy = clamp(s.energy + (s.isSleeping ? Math.floor(hours * 15) : -Math.floor(hours * 4)));
    if (s.isSleeping && s.energy >= 100) s.isSleeping = false;
    s.lastUpdated = now;
  }
  return s;
}

function clamp(v) { return Math.max(0, Math.min(100, v)); }

function stageTitle(level) {
  if (level <= 2) return '幼崽期';
  if (level <= 5) return '元气期';
  if (level <= 9) return '调皮期';
  return '守护星';
}

function getMood(s) {
  if (s.isSleeping || s.energy < 25) return { key: 'sleepy', label: '困了', badge: '💤' };
  if (s.hunger < 35) return { key: 'hungry', label: '饿了', badge: '🍖' };
  if (s.happiness < 45) return { key: 'playful', label: '想玩', badge: '✨' };
  return { key: 'happy', label: '开心', badge: '♥' };
}

function getStatusText(s, mood) {
  if (s.focusEndTime && s.focusEndTime > Date.now()) return `${s.name}正在安静陪你专注中...`;
  if (s.isSleeping) return `${s.name}正在呼呼大睡...`;
  if (mood.key === 'hungry') return `${s.name}肚子咕咕叫啦`;
  if (mood.key === 'sleepy') return `${s.name}打了个大哈欠`;
  if (mood.key === 'playful') return `${s.name}想和你一起玩！`;
  return `${s.name}心情超好，蹭了蹭你`;
}

function gainProgress(s, expGain, coinGain) {
  s.coins += coinGain;
  s.exp += expGain;
  while (s.exp >= s.level * 100) {
    s.exp -= s.level * 100;
    s.level += 1;
    addDiary(s, `升级到 Lv.${s.level}（${stageTitle(s.level)}）啦！`);
  }
}

function addDiary(s, text) {
  s.diary.unshift({ time: Date.now(), text });
  if (s.diary.length > 20) s.diary = s.diary.slice(0, 20);
}

function renderPetSVG(speciesKey, mood, isSleeping) {
  const sp = SPECIES[speciesKey] || SPECIES.cat;
  const outline = '#4A3328';
  const eyeColor = speciesKey === 'panda' ? '#1E1E22' : outline;
  const sleeping = isSleeping || mood.key === 'sleepy';

  let ears = '';
  if (speciesKey === 'rabbit') {
    ears = `
      <rect x="44" y="6" width="16" height="44" rx="8" fill="${sp.body}" stroke="${outline}" stroke-width="3.5" transform="rotate(-10 52 28)"/>
      <rect x="48" y="14" width="8" height="26" rx="4" fill="${sp.earInner}" transform="rotate(-10 52 28)"/>
      <rect x="100" y="6" width="16" height="44" rx="8" fill="${sp.body}" stroke="${outline}" stroke-width="3.5" transform="rotate(10 108 28)"/>
      <rect x="104" y="14" width="8" height="26" rx="4" fill="${sp.earInner}" transform="rotate(10 108 28)"/>
    `;
  } else if (speciesKey === 'panda') {
    ears = `
      <circle cx="42" cy="40" r="15" fill="${sp.belly}"/>
      <circle cx="118" cy="40" r="15" fill="${sp.belly}"/>
    `;
  } else {
    ears = `
      <rect x="34" y="24" width="24" height="26" rx="8" fill="${sp.body}" stroke="${outline}" stroke-width="3.5" transform="rotate(-16 46 37)"/>
      <rect x="40" y="30" width="12" height="14" rx="4" fill="${sp.earInner}" transform="rotate(-16 46 37)"/>
      <rect x="102" y="24" width="24" height="26" rx="8" fill="${sp.body}" stroke="${outline}" stroke-width="3.5" transform="rotate(16 114 37)"/>
      <rect x="108" y="30" width="12" height="14" rx="4" fill="${sp.earInner}" transform="rotate(16 114 37)"/>
    `;
  }

  let markings = '';
  if (speciesKey === 'dog') {
    markings = `<ellipse cx="80" cy="84" rx="34" ry="20" fill="${sp.belly}"/>`;
  } else if (speciesKey === 'cat') {
    markings = `
      <rect x="70" y="42" width="4" height="10" rx="2" fill="${outline}" opacity="0.35"/>
      <rect x="78" y="40" width="4" height="13" rx="2" fill="${outline}" opacity="0.35"/>
      <rect x="86" y="42" width="4" height="10" rx="2" fill="${outline}" opacity="0.35"/>
    `;
  } else if (speciesKey === 'panda') {
    markings = `
      <ellipse cx="62" cy="70" rx="12" ry="9" fill="${sp.belly}" transform="rotate(-18 62 70)"/>
      <ellipse cx="98" cy="70" rx="12" ry="9" fill="${sp.belly}" transform="rotate(18 98 70)"/>
    `;
  }

  const eyes = sleeping
    ? `<rect x="55" y="69" width="13" height="3.5" rx="2" fill="${speciesKey === 'panda' ? '#fff' : outline}"/>
       <rect x="92" y="69" width="13" height="3.5" rx="2" fill="${speciesKey === 'panda' ? '#fff' : outline}"/>`
    : `<circle cx="62" cy="70" r="6" fill="${eyeColor}"/><circle cx="60" cy="68" r="2" fill="#fff"/>
       <circle cx="98" cy="70" r="6" fill="${eyeColor}"/><circle cx="96" cy="68" r="2" fill="#fff"/>`;

  const mouth = mood.key === 'hungry' && !isSleeping
    ? `<circle cx="80" cy="83" r="4.5" fill="#eb737a" stroke="${outline}" stroke-width="2"/>`
    : (speciesKey === 'cat' || speciesKey === 'rabbit'
      ? `<path d="M72 82 Q76 88 80 82 Q84 88 88 82" fill="none" stroke="${outline}" stroke-width="3" stroke-linecap="round"/>`
      : `<path d="M74 82 Q80 88 86 82" fill="none" stroke="${outline}" stroke-width="3" stroke-linecap="round"/>`);

  return `
    <svg viewBox="0 0 160 160" width="100%" height="100%">
      <ellipse cx="122" cy="118" rx="14" ry="7" fill="${sp.body}" stroke="${outline}" stroke-width="3" transform="rotate(-25 122 118)"/>
      <ellipse cx="80" cy="116" rx="34" ry="26" fill="${sp.body}" stroke="${outline}" stroke-width="3.5"/>
      <ellipse cx="80" cy="118" rx="20" ry="15" fill="${sp.belly}" opacity="0.9"/>
      ${ears}
      <rect x="32" y="38" width="96" height="76" rx="40" fill="${sp.body}" stroke="${outline}" stroke-width="3.5"/>
      ${markings}
      ${eyes}
      <ellipse cx="50" cy="80" rx="7.5" ry="5" fill="#FF949E" opacity="0.65"/>
      <ellipse cx="110" cy="80" rx="7.5" ry="5" fill="#FF949E" opacity="0.65"/>
      ${mouth}
      <text x="128" y="34" font-size="22">${isSleeping ? '💤' : mood.badge}</text>
    </svg>
  `;
}

function render() {
  document.body.className = `theme-${state.theme}`;
  const mood = getMood(state);

  document.getElementById('coins').textContent = state.coins;
  document.getElementById('pet-name').textContent = state.name;
  document.getElementById('pet-level').textContent = `Lv.${state.level} ${stageTitle(state.level)}`;
  document.getElementById('pet-status').textContent = getStatusText(state, mood);
  document.getElementById('pet-mood').textContent = mood.label;
  document.getElementById('exp-bar').style.width = `${Math.min(100, (state.exp / (state.level * 100)) * 100)}%`;

  document.getElementById('pet-svg-wrap').innerHTML = renderPetSVG(state.species, mood, state.isSleeping);

  document.getElementById('bar-hunger').style.width = `${state.hunger}%`;
  document.getElementById('val-hunger').textContent = `${state.hunger}%`;
  document.getElementById('bar-happiness').style.width = `${state.happiness}%`;
  document.getElementById('val-happiness').textContent = `${state.happiness}%`;
  document.getElementById('bar-energy').style.width = `${state.energy}%`;
  document.getElementById('val-energy').textContent = `${state.energy}%`;

  document.getElementById('btn-sleep').textContent = state.isSleeping ? '☀️ 唤醒' : '🌙 睡觉';

  renderShop();
  renderFocusAndDiary();
}

function renderShop() {
  const invEl = document.getElementById('inventory-list');
  const owned = ITEMS.filter((it) => (state.inventory[it.id] || 0) > 0);
  invEl.innerHTML = owned.length
    ? owned.map((it) => `
      <div class="list-item">
        <div class="list-item-left">
          <span class="item-emoji">${it.emoji}</span>
          <div><strong>${it.name}</strong> <span class="sub-text">x${state.inventory[it.id]}</span></div>
        </div>
        <button class="primary-btn" onclick="useItem('${it.id}')">使用</button>
      </div>
    `).join('')
    : '<p class="sub-text">背包空空的，去下面买点零食或玩具吧~</p>';

  document.getElementById('shop-list').innerHTML = ITEMS.map((it) => `
    <div class="list-item">
      <div class="list-item-left">
        <span class="item-emoji">${it.emoji}</span>
        <div>
          <strong>${it.name}</strong>
          <p class="sub-text">${it.desc}</p>
        </div>
      </div>
      <button class="primary-btn" onclick="buyItem('${it.id}')">🪙 ${it.price}</button>
    </div>
  `).join('');

  document.getElementById('theme-list').innerHTML = THEMES.map((t) => `
    <div class="theme-chip ${state.theme === t.id ? 'selected' : ''}" onclick="setTheme('${t.id}')">
      <span class="theme-swatch" style="background:${t.swatch}"></span>
      <span>${t.name}</span>
    </div>
  `).join('');
}

function renderFocusAndDiary() {
  const running = state.focusEndTime && state.focusEndTime > Date.now();
  document.getElementById('focus-idle').classList.toggle('hidden', !!running);
  document.getElementById('focus-running').classList.toggle('hidden', !running);
  if (running) {
    const left = Math.max(0, Math.floor((state.focusEndTime - Date.now()) / 1000));
    const mm = String(Math.floor(left / 60)).padStart(2, '0');
    const ss = String(left % 60).padStart(2, '0');
    document.getElementById('focus-timer').textContent = `${mm}:${ss}`;
  }

  document.getElementById('diary-list').innerHTML = state.diary.map((d) => `
    <div class="diary-entry">
      <p class="diary-text">${d.text}</p>
      <span class="diary-time">${new Date(d.time).toLocaleString('zh-CN', { hour12: false })}</span>
    </div>
  `).join('');
}

function showBubble(text) {
  const el = document.getElementById('speech-bubble');
  const petEl = document.getElementById('pet-svg-wrap');
  el.textContent = text;
  el.classList.remove('hidden');
  petEl.classList.add('bounce');
  clearTimeout(bubbleTimer);
  bubbleTimer = setTimeout(() => {
    el.classList.add('hidden');
    petEl.classList.remove('bounce');
  }, 1500);
}

function showToast(text) {
  const el = document.getElementById('toast');
  el.textContent = text;
  el.classList.remove('hidden');
  clearTimeout(toastTimer);
  toastTimer = setTimeout(() => el.classList.add('hidden'), 2200);
}

window.buyItem = (id) => {
  const item = ITEMS.find((i) => i.id === id);
  if (!item || state.coins < item.price) return showToast('金币不足，快去互动或专注赚金币吧！');
  state.coins -= item.price;
  state.inventory[id] = (state.inventory[id] || 0) + 1;
  saveState(); render();
  showToast(`已购买 ${item.emoji}${item.name}`);
};

window.useItem = (id) => {
  const item = ITEMS.find((i) => i.id === id);
  if (!item || !(state.inventory[id] > 0)) return;
  state.inventory[id] -= 1;
  state.isSleeping = false;
  state.hunger = clamp(state.hunger + item.hunger);
  state.happiness = clamp(state.happiness + item.happy);
  state.energy = clamp(state.energy + item.energy);
  gainProgress(state, 20, 0);
  addDiary(state, `使用了${item.emoji}${item.name}，超级满足！`);
  saveState(); render();
  showToast(`使用了 ${item.emoji}${item.name}！`);
};

window.setTheme = (id) => {
  state.theme = id;
  saveState(); render();
};

document.getElementById('pet-stage').addEventListener('click', () => {
  state.isSleeping = false;
  state.happiness = clamp(state.happiness + 12);
  gainProgress(state, 8, 2);
  saveState(); render();
  showBubble(QUOTES[Math.floor(Math.random() * QUOTES.length)]);
});

document.getElementById('btn-feed').addEventListener('click', () => {
  state.isSleeping = false;
  state.hunger = clamp(state.hunger + 25);
  state.happiness = clamp(state.happiness + 10);
  gainProgress(state, 12, 3);
  addDiary(state, '吃了一顿香喷喷的加餐，饱食度满满！');
  saveState(); render();
  showBubble('真香！饱饱的~');
});

document.getElementById('btn-play').addEventListener('click', () => {
  if (state.energy < 10) return showToast('太累啦，先让它睡一觉吧~');
  state.isSleeping = false;
  state.happiness = clamp(state.happiness + 22);
  state.energy = clamp(state.energy - 15);
  state.hunger = clamp(state.hunger - 8);
  gainProgress(state, 15, 8);
  addDiary(state, '和你开心地玩耍了一会儿！');
  saveState(); render();
  showBubble('好耶，最喜欢玩了！');
});

document.getElementById('btn-sleep').addEventListener('click', () => {
  state.isSleeping = !state.isSleeping;
  if (state.isSleeping) {
    state.energy = clamp(state.energy + 10);
    addDiary(state, '钻进被窝准备睡觉啦。');
  } else {
    addDiary(state, '伸了个懒腰醒过来啦！');
  }
  saveState(); render();
});

document.getElementById('btn-checkin').addEventListener('click', () => {
  const today = new Date().toISOString().slice(0, 10);
  if (state.lastCheckInDay === today) return showToast('今天已经签过到啦，明天再来吧~');
  state.lastCheckInDay = today;
  gainProgress(state, 25, 40);
  addDiary(state, '完成今日打卡，领到了 40 金币零花钱！');
  saveState(); render();
  showToast('签到成功！+40 金币，+25 经验');
});

document.querySelectorAll('.focus-btns button').forEach((btn) => {
  btn.addEventListener('click', () => {
    const mins = Number(btn.dataset.mins);
    state.isSleeping = false;
    state.focusEndTime = Date.now() + mins * 60000;
    addDiary(state, `开启了 ${mins} 分钟专注陪伴模式！`);
    saveState(); render();
    showToast('专注陪伴已开启，加油！');
  });
});

document.getElementById('btn-stop-focus').addEventListener('click', () => {
  state.focusEndTime = null;
  addDiary(state, '提前结束了本次专注。');
  saveState(); render();
});

document.querySelectorAll('.tab-item').forEach((tab) => {
  tab.addEventListener('click', () => {
    document.querySelectorAll('.tab-item').forEach((t) => t.classList.remove('active'));
    document.querySelectorAll('.tab-panel').forEach((p) => p.classList.remove('active'));
    tab.classList.add('active');
    document.getElementById(tab.dataset.tab).classList.add('active');
  });
});

document.getElementById('open-settings').addEventListener('click', () => {
  selectedSpecies = state.species;
  document.getElementById('input-name').value = state.name;
  document.getElementById('species-picker').innerHTML = Object.entries(SPECIES).map(([k, v]) => `
    <div class="species-chip ${selectedSpecies === k ? 'selected' : ''}" data-sp="${k}">${v.emoji} ${v.name}</div>
  `).join('');
  document.querySelectorAll('.species-chip').forEach((c) => {
    c.addEventListener('click', () => {
      selectedSpecies = c.dataset.sp;
      document.querySelectorAll('.species-chip').forEach((x) => x.classList.toggle('selected', x === c));
    });
  });
  document.getElementById('settings-modal').classList.remove('hidden');
});

const closeSettings = () => document.getElementById('settings-modal').classList.add('hidden');
document.getElementById('btn-cancel-settings').addEventListener('click', closeSettings);
document.getElementById('close-settings-bg').addEventListener('click', closeSettings);
document.getElementById('btn-save-settings').addEventListener('click', () => {
  const n = document.getElementById('input-name').value.trim();
  if (n) state.name = n;
  state.species = selectedSpecies;
  saveState(); render(); closeSettings();
});

setInterval(() => {
  if (state.focusEndTime) {
    if (state.focusEndTime <= Date.now()) {
      state = applyDecay(state);
      saveState(); render();
      showToast('专注完成！获得 25 金币 + 30 经验');
    } else {
      renderFocusAndDiary();
    }
  }
}, 1000);

if ('serviceWorker' in navigator) {
  navigator.serviceWorker.register('./sw.js').catch(() => {});
}

render();
