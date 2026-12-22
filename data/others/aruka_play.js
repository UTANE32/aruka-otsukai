/* アルカちゃんのおつかい オート・スキップのボタン v1.0
   ・オート　：文字の長さに合わせて待ってから、自動でタップしたのと同じように進む。選択肢とダイスでは待つ
   ・スキップ：本体のスキップを使う。選択肢・ダイス・エンド画面で自動的に止まる
   見た目は aruka_ui.css の .aruka_play */
(function () {
  if (window.aruka_play_on) return;
  window.aruka_play_on = true;
  var AUTO_BASE = 1200, AUTO_PER_CHAR = 65;   // オートの待ち時間（ミリ秒）：基本 ＋ 1文字あたり
  var auto = false, key = "", since = 0;
  function kag() { return window.TYRANO && TYRANO.kag; }
  // 「タップ待ち」になっているか（[p] か [l] で止まっていて、押せる状態）
  function waiting(k) {
    var t = k.ftag.array_tag && k.ftag.array_tag[k.ftag.current_order_index];
    return !!t && (t.name == "p" || t.name == "l") && $(".layer_event_click").css("display") != "none" && !k.stat.is_adding_text && !k.stat.is_strong_stop && !k.stat.is_wait;
  }
  // ボタンを出す場面か（タイトル・選択肢・ダイス・エンド画面では隠す。メニューを開いている間は、後ろにそのまま見せておく）
  function shown(k) {
    return k.stat.f.aruka_hud !== false && $(".message0_fore").css("display") != "none" && !k.stat.is_hide_message && !k.stat.f.aruka_rolling
      && !$(".glink_button, .end_ui, .aruka_gold, .aruka_tap").length;
  }
  function talking(k) { return shown(k) && $(".layer_menu").css("display") == "none"; }   // いま会話を進められるか
  function tap() { $(".layer_event_click").trigger("click"); }
  function setAuto(on) { auto = on; key = ""; }
  function setSkip(on) {
    var k = kag(); k.stat.is_skip = on;
    if (on) { setAuto(false); if (waiting(k)) tap(); }
  }
  function build() {
    var $b = $('<div class="aruka_play" data-html2canvas-ignore="true">'   // セーブのサムネイルには写さない
      + '<span class="auto" title="オート" role="button" aria-label="オート"><svg viewBox="0 0 24 24"><path class="play" d="M8 5.5v13l10.5-6.5z"/><path class="pause" d="M8.5 6v12M15.5 6v12"/></svg></span>'
      + '<span class="skip" title="スキップ" role="button" aria-label="スキップ"><svg viewBox="0 0 24 24"><path d="M4.5 6.5v11l7.5-5.5zM13 6.5v11l7.5-5.5z"/></svg></span></div>');
    // ゲーム本体に「画面をタップした」と思われないように、ここで止める
    $b.on("mousedown mouseup touchstart touchend click", function (e) { e.stopPropagation(); });
    window.aruka_press($b.find("span"), function () {
      var k = kag(), $t = $(this); if (!talking(k)) return;
      if ($t.hasClass("auto")) { k.stat.is_skip = false; setAuto(!auto); } else setSkip(k.stat.is_skip !== true);
      draw(k);
    });
    $(".tyrano_base").append($b); return $b;
  }
  function draw(k) {
    var $b = $(".aruka_play"); if (!$b.length) $b = build();
    $b.toggle(shown(k)); $b.find(".auto").toggleClass("on", auto); $b.find(".skip").toggleClass("on", k.stat.is_skip === true);
  }
  function tick() {
    var k = kag(); if (!k || !k.stat || !k.stat.f || !$(".tyrano_base").length) return;
    if (k.stat.f.aruka_hud === false) setAuto(false);                                   // タイトルに戻ったら切る
    if (k.stat.is_skip === true && $(".glink_button, .end_ui, .aruka_gold").length) k.stat.is_skip = false;
    draw(k);
    if (!auto || k.stat.is_skip === true || !talking(k) || !waiting(k)) { key = ""; return; }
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
