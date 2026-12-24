/* アルカちゃんのおつかい 設定画面 v1.0
   ・全体の音量／BGM／効果音：0〜100
   ・文字の速さ：4段階。1文字あたりの時間（ミリ秒）は SPEED で変える
   ・設定はこのブラウザに保存する（セーブデータとは別なので、ロードしても、エンドの記録をリセットしても変わらない）
   見た目は aruka_ui.css の .aruka_set */
(function () {
  if (window.aruka_config) return;
  var kag = TYRANO.kag, KEY = "aruka_config", FIRST = { all: 100, bgm: 100, se: 100, text: 1 };
  // ゆっくり・ふつう・はやい・いっきに（英語は文字数が多いので、1文字を速くする。3未満だと一度に全部出る）
  var SPEED = { ja: [60, 30, 14, 0], en: [30, 15, 7, 0] }, NAME = ["ゆっくり", "ふつう", "はやい", "いっきに"];
  var now = $.extend({}, FIRST);
  try {
    var old = JSON.parse(localStorage.getItem(KEY) || "{}");
    $.each(FIRST, function (k) { var v = old && old[k]; if (typeof v == "number" && v >= 0 && v <= (k == "text" ? 3 : 100)) now[k] = Math.round(v); });
  } catch (e) {}
  function save() { try { localStorage.setItem(KEY, JSON.stringify(now)); } catch (e) {} }
  function lang() { return window.aruka_lang && aruka_lang.get() == "en" ? "en" : "ja"; }
  function speed() { return SPEED[lang()][now.text]; }
  function apply() {
    kag.config.defaultBgmVolume = String(now.bgm); kag.config.defaultSeVolume = String(now.se); kag.config.chSpeed = String(speed());
    if (window.Howler) Howler.volume(now.all / 100);
    var h = kag.tmp.map_bgm && kag.tmp.map_bgm[0]; if (h && h.volume && !h.aruka_out && Math.abs(h.volume() - now.bgm / 100) > 0.001) h.volume(now.bgm / 100);   // いま流れている曲にも、すぐ効かせる
    if (window.aruka_se_volume) aruka_se_volume();
  }

  function show($parent) {
    $(".aruka_set").remove();
    function bar(k, name) { return '<div class="aruka_set_row"><label>' + name + '</label><div class="aruka_set_bar" data-k="' + k + '" role="slider" aria-label="' + name + '" aria-valuemin="0" aria-valuemax="100"><i><u></u><em></em></i></div><b></b></div>'; }
    var $w = $('<div class="aruka_sys aruka_set"><img class="aruka_sys_bg" src="./data/image/ui/system_bg.png"><div class="aruka_sys_title">設定</div><div class="aruka_sys_close">×</div>'
      + '<div class="aruka_set_body">' + bar("all", "全体の音量") + bar("bgm", "BGM") + bar("se", "効果音")
      + '<div class="aruka_set_row"><label>文字の速さ</label><div class="aruka_set_pick">' + $.map(NAME, function (n, i) { return '<span data-i="' + i + '">' + n + "</span>"; }).join("") + "</div></div>"
      + '<div class="aruka_set_try"></div></div><div class="aruka_set_reset">はじめの設定に戻す</div></div>');
    var drag = null, typing = 0;
    function draw() {
      $w.find(".aruka_set_bar").each(function () { var v = now[$(this).attr("data-k")]; $(this).attr("aria-valuenow", v).find("u").css("width", v + "%"); $(this).find("em").css("left", v + "%"); $(this).next("b").text(v); });
      $w.find(".aruka_set_pick span").removeClass("on").eq(now.text).addClass("on");
    }
    function sample() {   // 選んだ速さで、見本の文を出してみせる
      clearInterval(typing);
      var s = "文字は、このくらいの速さで表示されます。", $t = $w.find(".aruka_set_try").empty(), ms = speed(), n = 0, t0 = Date.now(); if (window.aruka_lang) s = aruka_lang.tr(s);
      var $c = $($.map(s.split(""), function (c) { return $("<span>").text(c).css("opacity", ms < 3 ? 1 : 0)[0]; })); $t.append($c);
      if (ms >= 3) typing = setInterval(function () { var to = Math.min(s.length, Math.ceil((Date.now() - t0) / ms)); while (n < to) $c.eq(n++).css("opacity", 1); if (n >= s.length || !$t[0].isConnected) clearInterval(typing); }, 15);
    }
    function move(e) {
      var o = e.originalEvent || e, p = (o.touches && o.touches[0]) || (o.changedTouches && o.changedTouches[0]) || o, r = $(drag).find("i")[0].getBoundingClientRect(), k = $(drag).attr("data-k");
      var v = Math.max(0, Math.min(100, Math.round((p.clientX - r.left) / r.width * 20) * 5)); if (v === now[k]) return;
      now[k] = v; apply(); draw();
    }
    // 画面のうしろ（ゲーム本体）に、押したことが伝わらないようにする
    $w.on("touchstart mousedown", function (e) { e.stopPropagation(); var b = $(e.target).closest(".aruka_set_bar")[0]; if (!b || e.button) return; if (e.cancelable !== false) e.preventDefault(); drag = b; $(b).addClass("hold"); move(e); });
    $w.on("touchend mouseup click", function (e) { e.stopPropagation(); });
    function moving(e) { if (!$w[0].isConnected) return off(); if (!drag) return; if (e.cancelable) e.preventDefault(); e.stopPropagation(); move(e); }
    function up() {
      if (!$w[0].isConnected) return off(); if (!drag) return;
      var k = $(drag).removeClass("hold").attr("data-k"); drag = null; save();
      if (k != "bgm" && window.aruka_se) aruka_se("se_select");   // 効果音の大きさは、1回鳴らして確かめてもらう
    }
    function each(f) { $.each([["touchmove", moving], ["mousemove", moving], ["touchend", up], ["touchcancel", up], ["mouseup", up]], function (i, a) { window[f](a[0], a[1], { capture: true, passive: false }); }); }
    function off() { each("removeEventListener"); clearInterval(typing); }
    each("addEventListener");
    aruka_press($w.find(".aruka_set_pick span"), function () { now.text = +$(this).attr("data-i"); apply(); save(); draw(); sample(); });
    aruka_press($w.find(".aruka_set_reset"), function () { now = $.extend({}, FIRST); apply(); save(); draw(); sample(); });
    aruka_press($w.find(".aruka_sys_close"), function () { off(); $w.remove(); });
    draw(); $parent.append($w); sample();
  }

  // タイトル画面のボタン（言語ボタンの左）
  setInterval(function () {
    var on = kag.stat.current_scenario == "aruka_title.ks" && $(".glink_button").length > 0, $b = $(".aruka_gear");
    if (!on) { if ($b.length) $b.remove(); return; }
    if ($b.length || !window.aruka_press) return;
    $b = $('<div class="aruka_gear"><svg viewBox="0 0 24 24"><path d="M4 7h9M19 7h1M4 17h1M11 17h9"/><circle cx="16" cy="7" r="2.6"/><circle cx="8" cy="17" r="2.6"/></svg><span>設定</span></div>').appendTo(".tyrano_base");
    aruka_press($b, function () { show($(".tyrano_base")); });
  }, 120);
  window.aruka_config = { apply: apply, show: show, get: function () { return $.extend({}, now); } };
  apply();
})();
