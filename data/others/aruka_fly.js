/* 覚醒 END 21：猫にまたがって空を飛ぶ動き v1.0
   台本では [chara_fx name="neko" fx="ride"]（乗る）→ fx="takeoff"（飛び立つ。背景が sky.jpg に変わると空で飛び始める）→ fx="loop"（宙返り）
   動きの形は aruka_ui.css の fly_*。大きさと位置は下の PAIR で変えられる */
(function () {
  if (window.aruka_fly) return;
  // s=大きさ, ox・oy=絵の中で「2人の中心」にあたる場所（0〜1）。GROUND・SKY=その中心を画面のどこに置くか
  var PAIR = { neko: { s: 0.46, ox: 0.5, oy: 0.16, z: 3, hop: "0px" }, aruka: { s: 0.46, ox: 0.5, oy: 0.52, z: 2, hop: "-190px" } };
  var GROUND = [560, 235], SKY = [620, 218];
  function each(fn) { $.each(PAIR, function (n, p) { var $c = $(".layer_fore ." + n + ".tyrano_chara").first(); if ($c.length) fn($c, p); }); }
  function pose($c, name) { $c.removeClass("fly_ride fly_off fly_air fly_loop fly_bob fx_jump"); void $c[0].offsetWidth; $c.addClass("fly_on " + name); }
  function se(n) { if (window.aruka_se) window.aruka_se(n); }
  function setup() {
    each(function ($c, p) {
      var x = $c[0].offsetLeft + $c[0].offsetWidth * p.ox, y = $c[0].offsetTop + $c[0].offsetHeight * p.oy, st = $c[0].style;
      st.transformOrigin = p.ox * 100 + "% " + p.oy * 100 + "%"; st.zIndex = p.z;
      st.setProperty("--s", p.s); st.setProperty("--hop", p.hop);
      st.setProperty("--gx", GROUND[0] - x + "px"); st.setProperty("--gy", GROUND[1] - y + "px"); st.setProperty("--dx", SKY[0] - x + "px"); st.setProperty("--dy", SKY[1] - y + "px");
    });
  }
  // 流れる雲（奥はゆっくり小さく、手前は速く大きく）と、風の線
  function clouds($to, front) {
    var $w = $('<div class="aruka_fly"></div>').css("z-index", front ? 5 : 1), n = front ? 2 : 6;
    for (var i = 0; i < n; i++) {
      var w = front ? 300 + i * 90 : 90 + i * 24, sec = front ? 2.6 + i * 1.1 : 7.5 - i * 0.7;
      $w.append($('<i class="c"></i>').css({ width: w, height: w * 0.32, top: front ? 330 - i * 370 : 60 + (i * 137) % 300, opacity: front ? 0.55 : 0.9, "animation-duration": sec + "s", "animation-delay": -(i * 0.37 % 1) * sec + "s" }));
    }
    if (front) for (i = 0; i < 7; i++) $w.append($('<i class="w"></i>').css({ width: 90 + (i * 53) % 130, top: 40 + (i * 71) % 380, "animation-duration": 0.8 + (i % 4) * 0.22 + "s", "animation-delay": -i * 0.19 + "s" }));
    $to.append($w);
  }
  function sky() {
    var $b = $(".base_fore").last(); $b.addClass("fly_town");
    var $L = $(".layer_fore .neko.tyrano_chara").first().parent(); $(".aruka_fly").remove(); clouds($L, false); clouds($L, true);
    $L.find(".neko img").removeClass("fx_glow");
    each(function ($c) { pose($c, "fly_air"); }); se("se_sparkle");
  }
  window.aruka_fly = function (fx) {
    if (fx == "ride") { setup(); each(function ($c) { pose($c, "fly_ride"); }); se("se_jump"); }
    if (fx == "takeoff") {
      each(function ($c) { pose($c, "fly_off"); }); setTimeout(function () { se("se_dodge"); }, 380);
      var t0 = Date.now(), t = setInterval(function () {
        var ok = /sky\.jpg/.test($(".base_fore").last().css("background-image") || "");
        if (!ok && Date.now() - t0 < 8000) return;
        clearInterval(t); if (ok) sky();
      }, 30);
    }
    if (fx == "loop") {
      each(function ($c) { pose($c, "fly_air fly_loop"); }); se("se_sparkle");
      setTimeout(function () { each(function ($c) { if ($c.hasClass("fly_loop")) pose($c, "fly_bob"); }); }, 1520);
    }
  };
  // 飛んでいる2人がいなくなったら、雲も片づける
  setInterval(function () { if ($(".aruka_fly").length && !$(".fly_on").length) $(".aruka_fly").remove(); }, 200);
})();
