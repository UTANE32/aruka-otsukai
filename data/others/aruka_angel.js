/* 天使の救済 v1.0：SAN値が20以下で選択肢かダイスの場面に来たとき、一度だけ時間が止まり、天使が降りてくる
   台本は data/scenario/aruka_macro.ks の [win_check]・[angel_scene]。ここは動きだけ。見た目は aruka_ui.css の .aruka_angel_* */
(function () {
  if (window.aruka_angel) return;
  function kag() { return TYRANO.kag; }
  function se(n) { if (window.aruka_se) window.aruka_se(n); }
  function others() { return $(".base_fore").last().add($(".layer_fore .tyrano_chara").not(".aruka").children("img")); }   // アルカ以外は止まって灰色になる
  window.aruka_angel = function (step) {
    var $L = kag().layer.getLayer("0", "fore"), $b = $(".tyrano_base");
    if (step == "stop") {          // 時間が止まる：白い輪が広がり、世界が灰色になる
      $(".aruka_angel_all").remove(); if (window.aruka_bgm_rest) window.aruka_bgm_rest(); se("se_timestop");
      var $r = $('<div class="aruka_angel_ring"></div><div class="aruka_angel_ring two"></div>').appendTo($b); setTimeout(function () { $r.remove(); }, 1500);
      others().addClass("aruka_frozen"); $(".aruka_san").addClass("stop");
    }
    if (step == "come") {          // 光の柱と一緒に、天使がゆっくり降りてくる
      var one = $L.find(".tyrano_chara:visible").length < 2, $a = $('<div class="aruka_angel_all"><div class="aruka_angel_dim"></div><div class="aruka_angel_beam"></div><div class="aruka_angel_halo"></div><div class="aruka_angel_body"><img src="./data/fgimage/chara/tenshi/normal.png"></div></div>');
      $a.toggleClass("side", one);
      for (var i = 0; i < 14; i++) $a.append($('<i class="aruka_angel_feather"></i>').css({ left: 60 + (i * 97) % 480, "animation-delay": -(i * 0.61 % 5) + "s", "animation-duration": 4.2 + (i % 4) * 0.7 + "s", width: 12 + (i % 3) * 5, height: 26 + (i % 3) * 8 }));
      $L.append($a); $L.find(".aruka.tyrano_chara").addClass("aruka_lit"); se("se_sparkle");
    }
    if (step == "gauge") { $(".aruka_san").addClass("look"); se("se_time"); }
    if (step == "gauge_end") $(".aruka_san").removeClass("look");
    if (step == "heal") {          // 光の粒がゲージへ飛んでいって、SAN値が回復する
      se("se_heal"); $(".aruka_san").addClass("heal"); setTimeout(function () { $(".aruka_san").removeClass("heal"); }, 1700);
      var side = $(".aruka_angel_all").hasClass("side");
      for (i = 0; i < 16; i++) (function (i) {
        var $s = $('<span class="aruka_angel_spark"></span>').css({ left: (side ? 930 : 640) + (i * 37) % 120 - 60, top: 230 + (i * 53) % 120 - 60 }).appendTo($b);
        setTimeout(function () { $s.css({ transform: "translate(" + (170 - parseInt($s.css("left"))) + "px," + (34 - parseInt($s.css("top"))) + "px) scale(0.5)", opacity: 0.2 }); }, 60 + i * 45); setTimeout(function () { $s.remove(); }, 1100 + i * 45);
      })(i);
    }
    if (step == "leave") { $(".aruka_angel_all").addClass("leave"); se("se_sparkle"); }
    if (step == "go") {            // 時間が動き出す
      $(".aruka_angel_all").remove(); if (window.aruka_bgm_rest) window.aruka_bgm_rest(); se("se_timego");
      var $g = $('<div class="aruka_angel_ring back"></div>').appendTo($b); setTimeout(function () { $g.remove(); }, 1000);
      $(".aruka_frozen").removeClass("aruka_frozen"); $(".aruka_lit").removeClass("aruka_lit"); $(".aruka_san").removeClass("stop look");
    }
  };
})();
