/* アルカちゃんのおつかい 効果音 v1.0
   台本に [playse] を書き足さずに、画面のようす（セリフ・背景・エンド画面・ボタン）を見て音を鳴らす。
   台本の行数が変わらないので、前のセーブデータもそのまま使える。
   ・音を差し替える：data/sound/ の同じ名前の .ogg と .m4a を上書きする
   ・セリフに音を足す：下の CUES に [/セリフの一部/, "ファイル名"] を1行足す
   ・効果音をぜんぶ消す：ON を false にする */
(function () {
  if (window.aruka_sound_on) return;   // 二重に起動すると、前に鳴らした音を止められなくなる
  window.aruka_sound_on = true;
  var ON = true;
  // セリフにこの言葉が出たら鳴らす音（上から順に、最初に当たったもの）
  var CUES = [
    [/「にゃーん」「にゃーん」「にゃーん」/, "se_cats"], [/「にゃーん」「にゃーん」/, "se_meow,se_meow2"],
    [/「にゃ、にゃーん/, "se_meow2"], [/「にゃーーん/, "se_meow3"], [/「にゃ！？/, "se_meow2"], [/「にゃーん/, "se_meow"],
    [/「ワン！/, "se_bark"], [/「ワフッ/, "se_bark2"], [/「ゴロゴロゴロ/, "se_purr"],
    [/^ゴクッ|^ゴクゴク|^ゴク……/, "se_gulp"], [/お腹から不穏な音/, "se_tummy"], [/^バタンッ/, "se_door"], [/^ぷつん/, "se_snap"],
    [/目にもとまらぬ速さ|猛スピードで引き返し/, "se_run"], [/自転車に乗って走り出し/, "se_bell"], [/慌ててハンドルを切り/, "se_brake"],
    [/髪の毛がものすごい勢い/, "se_grow"], [/「すやぁ/, "se_sleep"], [/課金に使って/, "se_coin"], [/すぽっと収まり/, "se_jump"],
    [/^(数分後|10分後|1時間後|数日後|そして、3か月後|そして次の朝)/, "se_time"], [/「われは魔王アルカ/, "se_thunder"], [/宇宙を漂いながら/, "se_space"]
  ];
  var BG = { "pharmacy.jpg": "se_chime", "pharmacy_near.jpg": "se_chime", "conbini.jpg": "se_chime" };  // 背景が変わったとき
  var VOL = { se_select: 0.8 };
  var hushed = 0, left = false, cache = {}, last = { text: "", hit: "", bg: null, end: "", roll: false, siren: false };
  function kag() { return window.TYRANO && TYRANO.kag; }
  function get(name, loop) {
    if (!cache[name]) {
      var b = $.getBrowser(), ext = (b == "safari" || b == "edge" || b == "msie") ? ".m4a" : ".ogg";  // 本体と同じ選び方
      cache[name] = new Howl({ src: ["./data/sound/" + name + ext], loop: !!loop });
    }
    var v = parseInt(kag().config.defaultSeVolume); cache[name].volume((isNaN(v) ? 1 : v / 100) * (VOL[name] || 1));
    return cache[name];
  }
  // 初めて鳴る音が遅れないように、少しずつ先に読み込んでおく
  var ALL = "dodge brake bell dice_stop crit fumble jump open close time chime meow meow2 meow3 sparkle gulp shake flash smoke run door end_bad end_good end_dark end_normal cats purr tummy snap grow sleep coin bark bark2 thunder space rain timestop timego heal".split(" ");
  function preload() { if (ALL.length) get("se_" + ALL.shift()); }
  function play(names) {
    if (!ON || !kag() || !kag().tmp.ready_audio || kag().stat.is_skip === true) return;
    var turn = hushed;
    $.each(String(names).split(","), function (i, n) { setTimeout(function () { if (i && turn != hushed) return; var h = get(n); h.stop(); h.play(); }, i * 420); });
  }
  function loop(name, on) {
    if (on && ON && kag().tmp.ready_audio) { var h = get(name, true); if (!h.playing()) h.play(); }
    else if (cache[name]) cache[name].stop();
  }
  // 鳴っている効果音をすっと消す（0.15秒）。エンド画面を離れるとき、タイトルに戻るとき、ロードしたときに使う
  function hush() {
    hushed++;
    $.each(cache, function (n, h) {
      if (n == "se_select" || n == "se_close" || n == "se_open" || !h.playing()) return;
      h.fade(h.volume(), 0, 150); setTimeout(function () { h.stop(); }, 160);
    });
    var se = kag().tmp.map_se || {}; for (var b in se) if (se[b] && se[b].playing && se[b].playing()) se[b].stop();
    last.roll = last.siren = false;
  }
  window.aruka_hush = hush;
  window.aruka_se_volume = function () { $.each(cache, function (n) { get(n); }); };   // 設定で音量を変えたとき、用意ずみの音にも効かせる
  window.aruka_se = play;   // マクロから aruka_se("se_jump") のように呼ぶ

  // エンド画面：BGMを静かに消して、種類に合った短い曲を鳴らす
  function ending(txt) {
    var k = kag(), turn = hushed; if (window.aruka_bgm_rest) window.aruka_bgm_rest();
    k.stat.current_bgm = "";   // 次の [bgm_…] で必ず鳴り直すように
    setTimeout(function () { if (turn == hushed) jingle(txt); }, 420);   // エンド画面が出そろってから鳴らす
  }
  function jingle(txt) {
    play(/NORMAL/.test(txt) ? "se_end_normal" : /狂気|MADNESS|END\s*(12|18|19)/.test(txt) ? "se_end_dark" : /BAD/.test(txt) ? "se_end_bad" : "se_end_good");
  }
  function watch() {
    var k = kag(); if (!k || !k.stat || !k.stat.f || !window.$) return;
    if (ON && k.tmp.ready_audio) preload();
    // セリフ
    var t = $(".message0_fore .message_inner").text(); if (window.aruka_src) t = aruka_src(t); t = t.replace(/^\s+/, "");
    if (t !== last.text) {
      if (t.indexOf(last.text) !== 0 || last.text === "") last.hit = "";
      last.text = t;
      if (t && !last.hit) for (var i = 0; i < CUES.length; i++) if (CUES[i][0].test(t)) { last.hit = CUES[i][1]; play(last.hit); break; }
    }
    // 背景
    var m = /([\w]+\.jpg)/.exec(($(".base_fore").last()[0] || { style: {} }).style.backgroundImage || ""), bg = m ? m[1] : "";  // 裏に前の背景が残ることがあるので、いちばん手前を見る
    if (bg !== last.bg) { if (last.bg !== null && BG[bg]) (function (n, h) { setTimeout(function () { if (h == hushed) play(n); }, 340); })(BG[bg], hushed); last.bg = bg;   // 背景が出てから鳴らす
    }
    // ダイスとサイレンは、出ているあいだ鳴り続ける
    var roll = k.stat.f.aruka_rolling === true && $(".dice_num").length > 0, siren = $(".siren_light").length > 0;
    if (roll !== last.roll) { loop("se_dice_roll", roll); if (!roll) play("se_dice_stop"); last.roll = roll; }
    if (siren !== last.siren) { loop("se_siren", siren); last.siren = siren; }
    // こころ値が低いと、いつもの曲が少しずつ低く、遅くなる
    var b = k.tmp.map_bgm && k.tmp.map_bgm[0], san = k.stat.f.san;
    if (b && b.rate && !(window.aruka_bgm && aruka_bgm().waiting)) { var r = (/aruka_normal/.test(k.stat.current_bgm || "") && k.stat.f.aruka_hud !== false && san <= 30) ? (san <= 15 ? 0.8 : 0.9) : 1; if (b.rate() !== r) b.rate(r); }
    // エンド画面
    var e = $(".end_ui").map(function () { return $(this).text(); }).get().join(" ").replace(/\u00a0/g, " ");
    if (!$(".end_ui").length) left = false;
    if (left) return;                      // もうボタンを押した。画面が片づくのを待つ
    if (/END|後日談|EPILOGUE/.test(e)) { if (!last.end) { last.end = e; ending(e); } } else if (last.end) { last.end = ""; hush(); }
  }
  if (window.aruka_sound_timer) clearInterval(window.aruka_sound_timer);
  window.aruka_sound_timer = setInterval(watch, 110);
  // ボタン（選択肢・メニュー・セーブ画面など）
  document.removeEventListener("click", window.aruka_sound_click, true);
  window.aruka_sound_click = function (e) {
    var $t = $(e.target); if (!$t.closest) return;
    if ($t.closest(".glink_button").length && $(".end_ui").length && !left && !(/^(タイトルへ|Title Screen)$/.test($t.closest(".glink_button").text()) && !$t.closest(".glink_button")[0].aruka_yes)) { left = true; last.end = ""; hush(); }
    if ($t.closest(".aruka_sys_close, .menu_close").length) play("se_close");
    else if ($t.closest(".aruka_sysbtn, .aruka_gear").length) play("se_open");
    else if ($t.closest(".glink_button, .aruka_sys_btn, .save_display_area, .aruka_end.got, .aruka_reset, .aruka_gold span, .aruka_gold em, .aruka_play span, .aruka_code_go, .aruka_hint, .aruka_del, .aruka_pages span, .remodal-confirm, .remodal-cancel, .aruka_lang span, .aruka_set_pick span, .aruka_set_reset").length) play("se_select");
  };
  document.addEventListener("click", window.aruka_sound_click, true);
})();
