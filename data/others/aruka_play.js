/* アルカちゃんのおつかい オート・スキップのボタン v1.0
   ・オート　：文字の長さに合わせて待ってから、自動でタップしたのと同じように進む。選択肢とダイスでは待つ
   ・スキップ：もう一度押すまで続く。選択肢・ダイス・エンド画面・メニューでは待ち、そのあとまた自動で続ける（タイトルに戻る・ロードすると切れる）
   見た目は aruka_ui.css の .aruka_play */
(function () {
  if (window.aruka_play_on) return;
  window.aruka_play_on = true;
  var AUTO_BASE = 1200, AUTO_PER_CHAR = 65;   // オートの待ち時間（ミリ秒）：基本 ＋ 1文字あたり
  var auto = false, skip = false, key = "", since = 0, result = 0;
  function kag() { return window.TYRANO && TYRANO.kag; }
  // 「タップ待ち」になっているか（[p] か [l] で止まっていて、押せる状態）
  function waiting(k) {
    var t = k.ftag.array_tag && k.ftag.array_tag[k.ftag.current_order_index];
    return !!t && (t.name == "p" || t.name == "l") && $(".layer_event_click").css("display") != "none" && !k.stat.is_adding_text && !k.stat.is_strong_stop && !k.stat.is_wait;
  }
  // ボタンを出す場面か（タイトルとエンド画面だけ隠す。選択肢・ダイス・メニューの間も出しておく）
  function shown(k) {
    return k.stat.f.aruka_hud !== false && $(".message0_fore").css("display") != "none" && !k.stat.is_hide_message && !$(".end_ui, .aruka_tap").length;
  }
  function open() { return $(".layer_menu").css("display") != "none" || $(".remodal-overlay").css("display") == "block"; }   // メニューや確認の画面
  // 自動で進めず、プレイヤーを待つ場面か
  function hold(k) { return open() || k.stat.f.aruka_rolling === true || $(".glink_button, .end_ui, .aruka_gold, .aruka_tap, .aruka_curtain, .aruka_saving").length > 0; }
  function tap() { $(".layer_event_click").trigger("click"); }
  function setAuto(on) { auto = on; key = ""; }
  function setSkip(on) { skip = on; result = 0; kag().stat.is_skip = false; if (on) setAuto(false); }
  window.aruka_skip = setSkip;
  function build() {
    var $b = $('<div class="aruka_play" data-html2canvas-ignore="true">'   // セーブのサムネイルには写さない
      + '<span class="auto" title="オート" role="button" aria-label="オート"><svg viewBox="0 0 24 24"><path class="play" d="M8 5.5v13l10.5-6.5z"/><path class="pause" d="M8.5 6v12M15.5 6v12"/></svg></span>'
      + '<span class="skip" title="スキップ" role="button" aria-label="スキップ"><svg viewBox="0 0 24 24"><path d="M4.5 6.5v11l7.5-5.5zM13 6.5v11l7.5-5.5z"/></svg></span></div>');
    // ゲーム本体に「画面をタップした」と思われないように、ここで止める
    $b.on("mousedown mouseup touchstart touchend click", function (e) { e.stopPropagation(); });
    window.aruka_press($b.find("span"), function () {
      var k = kag(), $t = $(this); if (!shown(k) || open()) return;
      if ($t.hasClass("auto")) { setSkip(false); setAuto(!auto); } else setSkip(!skip);
      draw(k);
    });
    $(".tyrano_base").append($b); return $b;
  }
  function draw(k) {
    var $b = $(".aruka_play"); if (!$b.length) $b = build();
    $b.toggle(shown(k)); $b.find(".auto").toggleClass("on", auto); $b.find(".skip").toggleClass("on", skip);
  }
  function tick() {
    var k = kag(); if (!k || !k.stat || !k.stat.f || !$(".tyrano_base").length) return;
    if (k.stat.f.aruka_hud === false) { setAuto(false); skip = false; }                // タイトルに戻ったら切る
    var dice = $(".dice_ui").length > 0;
    if (!skip || dice || hold(k) || $(".aruka_frozen").length) k.stat.is_skip = false;   // 天使の説明は飛ばさず、1つずつ読んでもらう
    else { k.stat.is_skip = true; if (waiting(k)) tap(); }
    // スキップ中でも、ダイスの結果は少しだけ見せてから進む
    if (skip && dice && !hold(k) && waiting(k)) { if (!result) result = Date.now(); else if (Date.now() - result > 1100) { result = 0; tap(); } } else result = 0;
    draw(k);
    if (!auto || skip || !shown(k) || hold(k) || !waiting(k)) { key = ""; return; }
    var s = $(".message0_fore .message_inner").text(), now = k.stat.current_scenario + ":" + k.ftag.current_order_index + ":" + s;
    if (now !== key) { key = now; since = Date.now(); return; }
    if (Date.now() - since > AUTO_BASE + AUTO_PER_CHAR * s.length) { key = ""; tap(); }
  }
  if (window.aruka_play_timer) clearInterval(window.aruka_play_timer);
  $(".aruka_play").remove();
  window.aruka_play_timer = setInterval(tick, 100);
})();
/* 残像を引きながら、移動しつつ現れる（aruka_macro.ks の [zanzou mode="in"] から呼ぶ） */
window.aruka_dash = function ($c, name, dx) {
  var to = parseInt($c.css("left")) || 0, from = to + dx, T = 480, N = 6;
  $c.stop(true).css({ left: from + "px", opacity: 0 }).animate({ left: to, opacity: 1 }, { duration: T, easing: "easeOutCubic", complete: function () { $c.css({ left: to + "px", opacity: 1 }); } });
  for (var i = 1; i <= N; i++) setTimeout(function () {   // 通ったあとに、うすい残像を置いていく
    var $g = $c.clone().removeAttr("id").removeClass("tyrano_chara").removeClass(name).addClass("aruka_zanzou");
    $g.css({ left: $c.css("left"), opacity: parseFloat($c.css("opacity")) * 0.45, display: "block", filter: "brightness(1.15) saturate(0.7)" }).insertBefore($c);
    setTimeout(function () { $g.css({ transition: "opacity 0.35s", opacity: 0 }); setTimeout(function () { $g.remove(); }, 380); }, 60);
  }, i * T / (N + 2));
};
