# seed-roulette
SEED抽選ルーレット
<!DOCTYPE html>
<html lang="ja">
<head>
<meta charset="UTF-8">
<title>SEED 抽選ルーレット</title>
<style>
  body {
    font-family: system-ui, -apple-system, BlinkMacSystemFont, "Segoe UI", sans-serif;
    text-align: center;
    padding: 20px;
    background: #f5f5f5;
  }
  h1 {
    margin-bottom: 10px;
  }
  #roulette {
    font-size: 48px;
    font-weight: bold;
    margin: 40px auto 10px;
    padding: 30px;
    width: 80%;
    max-width: 600px;
    background: white;
    border-radius: 16px;
    box-shadow: 0 4px 16px rgba(0,0,0,0.1);
    min-height: 80px;
  }
  #winner {
    font-size: 32px;
    font-weight: bold;
    margin-top: 20px;
    min-height: 40px;
  }
  .buttons {
    margin: 16px 0;
  }
  button {
    font-size: 18px;
    padding: 10px 24px;
    margin: 4px 6px;
    border-radius: 999px;
    border: none;
    cursor: pointer;
  }
  #startBtn {
    background: #2e7d32;
    color: white;
  }
  #stopBtn {
    background: #c62828;
    color: white;
  }
  #resetBtn {
    background: #455a64;
    color: white;
  }
  #historyResetBtn {
    background: #6a1b9a;
    color: white;
  }
  #manualResetBtn {
    background: #00838f;
    color: white;
  }
  #adminPanel {
    display: none;
  }
  body.admin-mode #adminPanel {
    display: block;
  }
  #manualAdjust {
    text-align: left;
    margin: 10px auto 12px;
    max-width: 680px;
    background: white;
    padding: 12px 16px;
    border-radius: 12px;
    box-shadow: 0 2px 8px rgba(0,0,0,0.06);
    font-size: 13px;
    line-height: 1.6;
  }
  .adjust-row {
    display: grid;
    grid-template-columns: 1fr 130px 70px;
    gap: 8px;
    align-items: center;
    padding: 4px 0;
    border-bottom: 1px solid #eee;
  }
  .adjust-row:last-child {
    border-bottom: none;
  }
  .adjust-row select {
    font-size: 13px;
    padding: 3px 6px;
  }
  .adjust-rate {
    text-align: right;
    color: #555;
  }
  #probabilityInfo {
    text-align: left;
    margin: 10px auto 20px;
    max-width: 680px;
    background: #fff8e1;
    padding: 12px 16px;
    border-radius: 12px;
    box-shadow: 0 2px 8px rgba(0,0,0,0.06);
    font-size: 13px;
    line-height: 1.6;
  }
  #members {
    text-align: left;
    margin: 20px auto;
    max-width: 680px;
    background: white;
    padding: 16px;
    border-radius: 12px;
    box-shadow: 0 2px 8px rgba(0,0,0,0.08);
    max-height: 280px;
    overflow-y: auto;
    font-size: 14px;
  }
  #members h2 {
    font-size: 16px;
    margin-top: 0;
  }
  .member-row {
    display: flex;
    align-items: center;
    gap: 4px;
    margin-bottom: 4px;
  }
  .member-row input[type="text"] {
    flex: 1;
    min-width: 0;
    font-size: 13px;
    padding: 2px 4px;
  }
  .member-row label {
    white-space: nowrap;
    font-size: 12px;
  }
  .member-row button.remove {
    font-size: 11px;
    padding: 2px 8px;
    border-radius: 999px;
    background: #eeeeee;
  }
  #addMemberBtn {
    font-size: 13px;
    padding: 4px 12px;
    border-radius: 999px;
    border: none;
    background: #1976d2;
    color: white;
    cursor: pointer;
    margin-top: 6px;
  }
  small {
    color: #555;
  }

  /* 🎊紙吹雪風クラッカー */
  #confetti-container {
    position: fixed;
    pointer-events: none;
    inset: 0;
    overflow: hidden;
    z-index: 999;
  }
  .confetti-piece {
    position: absolute;
    top: -10vh;
    opacity: 0.9;
    animation-name: confetti-fall;
    animation-timing-function: linear;
  }
  @keyframes confetti-fall {
    0% {
      transform: translate3d(0, 0, 0) rotateZ(0deg);
      opacity: 1;
    }
    100% {
      transform: translate3d(20px, 110vh, 0) rotateZ(720deg);
      opacity: 0;
    }
  }
</style>
</head>
<body>

<h1 id="title">🎯 SEED 抽選ルーレット 🎯</h1>
<div id="roulette">スタンバイ中</div>

<div class="buttons">
  <button id="startBtn">▶ スタート</button>
  <button id="stopBtn">⏹ ストップ</button>
  <button id="resetBtn">🔁 リセット</button>
</div>

<div id="winner"></div>

<div id="adminPanel">
  <div id="manualAdjust">
    <strong>手動の確率調整</strong><br>
    <small>特定の人だけ当たりにくくできます。0%にすると除外に近い扱いです。</small>
    <div id="manualAdjustList"></div>
  </div>
  <div id="probabilityInfo"></div>
  <div class="buttons">
    <button id="historyResetBtn">📊 当選履歴リセット</button>
    <button id="manualResetBtn">⚙️ 手動調整リセット</button>
  </div>
  <small>管理モード中：タイトルを素早く5回タップ、または Ctrl + Shift + A で非表示にできます。</small>
</div>

<div id="members">
  <h2>メンバー一覧（除外＆追加可能）</h2>
  <small>
    ※ 名前は自由に書き換えOK。チェックを入れた人は抽選から外れます。<br>
    ※「＋メンバー追加」で人数を増やせます。
  </small>
  <div id="memberList"></div>
  <button id="addMemberBtn">＋ メンバー追加</button>
</div>

<div id="confetti-container"></div>

<!-- 🔊 ファンファーレ -->
<!-- 同じフォルダに fanfare.mp3 を置くと当選時に再生されます -->
<audio id="fanfare" src="fanfare.mp3"></audio>

<script>
  // ▼ 初期メンバー23人（必要に応じて書き換えOK）
  let baseMembers = [
    "石川", "井上", "小川", "上平", "内海",  "門野",
    "許", "近藤", "斉尾", "砂原", "辻",
    "竹内", "竹治", "寺本", "中川", "樋富",
    "平澤",　"藤田",　"藤野", "淵本", "水野", 
　　"Yuuki", "山下", "吉田"
  ];

  // 除外フラグ（trueなら除外）
  let excludedFlags = baseMembers.map(() => false);

  const rouletteEl = document.getElementById("roulette");
  const winnerEl = document.getElementById("winner");
  const memberListEl = document.getElementById("memberList");
  const startBtn = document.getElementById("startBtn");
  const stopBtn = document.getElementById("stopBtn");
  const resetBtn = document.getElementById("resetBtn");
  const addMemberBtn = document.getElementById("addMemberBtn");
  const historyResetBtn = document.getElementById("historyResetBtn");
  const manualResetBtn = document.getElementById("manualResetBtn");
  const probabilityInfoEl = document.getElementById("probabilityInfo");
  const manualAdjustListEl = document.getElementById("manualAdjustList");
  const titleEl = document.getElementById("title");
  const confettiContainer = document.getElementById("confetti-container");
  const fanfareAudio = document.getElementById("fanfare");

  let activeMembers = [];
  let currentIndex = 0;
  let running = false;
  let stopping = false;
  let speed = 60; // 切り替え速度(ms)
  let timerId = null;

  // ▼ 当選確率調整用の履歴
  // winCounts: 各メンバーの当選回数
  // lastWinner: 前回当選者
  // manualRates: 手動倍率。1=通常、0.5=半分、0.25=1/4、0=ほぼ当たらない
  const HISTORY_KEY = "seedRouletteHistory_v1";
  let winCounts = {};
  let lastWinner = null;
  let manualRates = {};

  // 調整値：数字を変えると当たりやすさを調整できます
  const LAST_WINNER_RATE = 0.25;   // 前回当選者は通常の25%まで下げる
  const COUNT_POWER = 1.2;         // 当選回数が多い人ほど下げる強さ。1.0〜1.5くらいがおすすめ

  function loadHistory() {
    try {
      const saved = JSON.parse(localStorage.getItem(HISTORY_KEY) || "{}");
      winCounts = saved.winCounts || {};
      lastWinner = saved.lastWinner || null;
      manualRates = saved.manualRates || {};
    } catch (e) {
      winCounts = {};
      lastWinner = null;
      manualRates = {};
    }
  }

  function saveHistory() {
    localStorage.setItem(HISTORY_KEY, JSON.stringify({
      winCounts,
      lastWinner,
      manualRates
    }));
  }

  function recordWinner(name) {
    winCounts[name] = (winCounts[name] || 0) + 1;
    lastWinner = name;
    saveHistory();
  }

  function resetWinHistory() {
    if (!confirm("当選履歴をリセットしますか？\n※満遍なく当てるための記録が消えます。")) return;
    winCounts = {};
    lastWinner = null;
    saveHistory();
    updateProbabilityInfo();
    loadHistory();
  renderMemberList();
  updateProbabilityInfo();
  renderManualAdjustList();
  }

  // ▼ 重み付き抽選
  // 当選回数が少ない人ほど当たりやすく、前回当選者はさらに当たりにくくする
  function pickWeightedWinner(members) {
    if (members.length === 1) return members[0];

    const weighted = members.map(name => {
      return { name, weight: getCurrentWeight(name) };
    });

    let total = weighted.reduce((sum, item) => sum + item.weight, 0);

    // 全員を0%にしてしまった場合の保険
    if (total <= 0) {
      total = members.length;
      weighted.forEach(item => item.weight = 1);
    }
    let r = Math.random() * total;

    for (const item of weighted) {
      r -= item.weight;
      if (r <= 0) return item.name;
    }

    return weighted[weighted.length - 1].name;
  }

  function getCurrentWeight(name) {
    const count = winCounts[name] || 0;
    let weight = 1 / Math.pow(count + 1, COUNT_POWER);
    if (name === lastWinner) weight *= LAST_WINNER_RATE;

    // 手動倍率を反映
    const manualRate = manualRates[name];
    if (manualRate !== undefined) {
      weight *= Number(manualRate);
    }

    return weight;
  }

  function updateProbabilityInfo() {
    updateActiveMembers();

    if (activeMembers.length === 0) {
      probabilityInfoEl.innerHTML = "抽選対象が0人です。";
      return;
    }

    const totalWeight = activeMembers.reduce((sum, name) => sum + getCurrentWeight(name), 0);

    const rows = activeMembers
      .map(name => {
        const count = winCounts[name] || 0;
        const rate = (getCurrentWeight(name) / totalWeight * 100).toFixed(1);
        const lastMark = name === lastWinner ? "（前回）" : "";
        return `${name}${lastMark}：${rate}% / 当選${count}回`;
      })
      .join("　｜　");

    probabilityInfoEl.innerHTML =
      `<strong>現在の当選確率目安</strong><br>` +
      `前回当選者は約${Math.round(LAST_WINNER_RATE * 100)}%に減少。` +
      `当選回数が多い人も少しずつ下がります。<br>` +
      rows;
  }


  function renderManualAdjustList() {
    updateActiveMembers();
    manualAdjustListEl.innerHTML = "";

    activeMembers.forEach(name => {
      const row = document.createElement("div");
      row.className = "adjust-row";

      const nameEl = document.createElement("div");
      nameEl.textContent = name;

      const select = document.createElement("select");
      select.dataset.name = name;

      const options = [
        { label: "通常 100%", value: "1" },
        { label: "少し下げる 75%", value: "0.75" },
        { label: "半分 50%", value: "0.5" },
        { label: "かなり下げる 25%", value: "0.25" },
        { label: "ほぼ当てない 10%", value: "0.1" },
        { label: "手動除外 0%", value: "0" }
      ];

      options.forEach(opt => {
        const option = document.createElement("option");
        option.value = opt.value;
        option.textContent = opt.label;
        select.appendChild(option);
      });

      select.value = String(manualRates[name] ?? 1);

      const rateEl = document.createElement("div");
      rateEl.className = "adjust-rate";

      select.addEventListener("change", (e) => {
        const selectedName = e.target.dataset.name;
        const value = Number(e.target.value);

        if (value === 1) {
          delete manualRates[selectedName];
        } else {
          manualRates[selectedName] = value;
        }

        saveHistory();
        updateProbabilityInfo();
        renderManualAdjustList();
      });

      const totalWeight = activeMembers.reduce((sum, n) => sum + getCurrentWeight(n), 0);
      const rate = totalWeight > 0 ? (getCurrentWeight(name) / totalWeight * 100).toFixed(1) : "0.0";
      rateEl.textContent = `${rate}%`;

      row.appendChild(nameEl);
      row.appendChild(select);
      row.appendChild(rateEl);
      manualAdjustListEl.appendChild(row);
    });
  }

  function resetManualRates() {
    if (!confirm("手動の確率調整をすべて通常100%に戻しますか？")) return;
    manualRates = {};
    saveHistory();
    updateProbabilityInfo();
    renderManualAdjustList();
  }

  // ▼ 管理モード
  // 通常は確率目安と当選履歴リセットを非表示。
  // タイトルを素早く5回タップ、または Ctrl + Shift + A で表示/非表示を切替。
  let titleTapCount = 0;
  let titleTapTimer = null;

  function toggleAdminMode() {
    document.body.classList.toggle("admin-mode");
    updateProbabilityInfo();
    renderManualAdjustList();
  }

  function handleTitleSecretTap() {
    titleTapCount++;

    clearTimeout(titleTapTimer);
    titleTapTimer = setTimeout(() => {
      titleTapCount = 0;
    }, 1200);

    if (titleTapCount >= 5) {
      titleTapCount = 0;
      clearTimeout(titleTapTimer);
      toggleAdminMode();
    }
  }

  document.addEventListener("keydown", (e) => {
    if (e.ctrlKey && e.shiftKey && e.key.toLowerCase() === "a") {
      toggleAdminMode();
    }
  });


  function renderMemberList() {
    memberListEl.innerHTML = "";
    baseMembers.forEach((name, idx) => {
      const row = document.createElement("div");
      row.className = "member-row";

      const text = document.createElement("input");
      text.type = "text";
      text.value = name;
      text.dataset.index = idx;

      const label = document.createElement("label");
      const check = document.createElement("input");
      check.type = "checkbox";
      check.dataset.index = idx;
      check.checked = excludedFlags[idx] || false;
      label.appendChild(check);
      label.appendChild(document.createTextNode(" 除外"));

      const removeBtn = document.createElement("button");
      removeBtn.textContent = "削除";
      removeBtn.className = "remove";
      removeBtn.dataset.index = idx;

      // 名前変更
      text.addEventListener("input", (e) => {
        const i = Number(e.target.dataset.index);
        baseMembers[i] = e.target.value || `No.${i+1}`;
        updateProbabilityInfo();
      });

      // 除外ON/OFF
      check.addEventListener("change", (e) => {
        const i = Number(e.target.dataset.index);
        excludedFlags[i] = e.target.checked;
        updateProbabilityInfo();
      });

      // メンバー削除
      removeBtn.addEventListener("click", (e) => {
        const i = Number(e.target.dataset.index);
        baseMembers.splice(i, 1);
        excludedFlags.splice(i, 1);
        renderMemberList();
        updateProbabilityInfo();
        renderManualAdjustList();
      });

      row.appendChild(text);
      row.appendChild(label);
      row.appendChild(removeBtn);
      memberListEl.appendChild(row);
    });
  }

  renderMemberList();

  function addMember() {
    baseMembers.push(`新メンバー${baseMembers.length + 1}`);
    excludedFlags.push(false);
    renderMemberList();
    updateProbabilityInfo();
  }

  function updateActiveMembers() {
    activeMembers = [];
    baseMembers.forEach((name, idx) => {
      if (!excludedFlags[idx] && name.trim() !== "") {
        activeMembers.push(name.trim());
      }
    });
  }

  function tickRoulette() {
    if (!running || activeMembers.length === 0) return;

    currentIndex = (currentIndex + 1) % activeMembers.length;
    rouletteEl.textContent = activeMembers[currentIndex];

    if (stopping) {
      speed += 25; // 減速量
      if (speed >= 420) { // 一定以上遅くなったら停止
        stopFinal();
        return;
      }
    }

    timerId = setTimeout(tickRoulette, speed);
  }

  function startRoulette() {
    if (running) return;

    updateActiveMembers();

    if (activeMembers.length === 0) {
      alert("抽選対象が0人です。メンバーと除外チェックを確認してください。");
      return;
    }

    // ▼ スタートごとにルーレット順をランダム化
    activeMembers = shuffleArray(activeMembers);

    running = true;
    stopping = false;
    speed = 60;
    winnerEl.textContent = "";
    clearConfetti();

    currentIndex = Math.floor(Math.random() * activeMembers.length);
    rouletteEl.textContent = activeMembers[currentIndex];


    tickRoulette();
  }

  function requestStop() {
    if (!running) return;
    stopping = true;
  }

  function stopFinal() {
    running = false;
    stopping = false;
    clearTimeout(timerId);
    timerId = null;

    // ▼ 最終当選者は、ここで重み付き抽選により決定
    // 画面上のルーレット表示ではなく、履歴を考慮した確率で選びます
    const finalName = pickWeightedWinner(activeMembers);
    currentIndex = activeMembers.indexOf(finalName);

    rouletteEl.textContent = finalName;
    winnerEl.textContent = `当選：${finalName} さん 🎉`;

    recordWinner(finalName);
    updateProbabilityInfo();

    // ファンファーレ
    if (fanfareAudio) {
      fanfareAudio.currentTime = 0;
      fanfareAudio.play().catch(() => {});
    }

    fireConfetti();
  }

  function resetRoulette() {
    running = false;
    stopping = false;
    clearTimeout(timerId);
    timerId = null;
    rouletteEl.textContent = "スタンバイ中";
    winnerEl.textContent = "";
    clearConfetti();

  }

  // 🎊紙吹雪演出
  function fireConfetti() {
    clearConfetti();
    const colors = ["#ff5252", "#ffb300", "#4caf50", "#42a5f5", "#ab47bc", "#ffeb3b"];
    const count = 150;

    for (let i = 0; i < count; i++) {
      const piece = document.createElement("div");
      piece.className = "confetti-piece";

      const size = 6 + Math.random() * 8; // 6〜14px
      piece.style.width = size + "px";
      piece.style.height = (size * (0.5 + Math.random())) + "px";
      piece.style.left = Math.random() * 100 + "vw";

      const color = colors[Math.floor(Math.random() * colors.length)];
      piece.style.backgroundColor = color;

      const duration = 2 + Math.random() * 2; // 2〜4秒
      const delay = Math.random() * 0.5;
      piece.style.animationDuration = duration + "s";
      piece.style.animationDelay = delay + "s";

      piece.style.transform = `translate3d(0,0,0) rotateZ(${Math.random()*360}deg)`;

      confettiContainer.appendChild(piece);

      setTimeout(() => {
        piece.remove();
      }, (duration + delay) * 1000);
    }
  }

  function clearConfetti() {
    confettiContainer.innerHTML = "";
  }

  // ▼ 配列をランダムに並び替える（Fisher-Yates Shuffle）
  function shuffleArray(arr) {
    const newArr = [...arr];
    for (let i = newArr.length - 1; i > 0; i--) {
      const j = Math.floor(Math.random() * (i + 1));
      [newArr[i], newArr[j]] = [newArr[j], newArr[i]];
    }
    return newArr;
  }


  // ▼ 保存済みの当選履歴・手動調整を起動時に読み込む
  loadHistory();
  updateProbabilityInfo();
  renderManualAdjustList();

  // イベント
  startBtn.addEventListener("click", startRoulette);
  stopBtn.addEventListener("click", requestStop);
  resetBtn.addEventListener("click", resetRoulette);
  addMemberBtn.addEventListener("click", addMember);
  historyResetBtn.addEventListener("click", resetWinHistory);
  manualResetBtn.addEventListener("click", resetManualRates);
  titleEl.addEventListener("click", handleTitleSecretTap);
</script>

</body>
</html>

