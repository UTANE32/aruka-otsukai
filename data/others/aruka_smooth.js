/* アルカちゃんのおつかい 動きをなめらかにする v1.0（とくにスマホ向け）
   1. 絵を先に読み込んでおく（使う直前に取りに行くと、そのたびに止まるため）。絵を増やしたら FIRST / REST に足す
   2. 曲や効果音の読み込みを待たずに、ゲームを先へ進める
   3. 場面の切り替えを短くする
   4. 文字の表示中にタップしたら、その文章を最後まで一気に出す（すばやい連続タップも受け付ける） */
(function () {
  if (window.aruka_smooth) return;
  window.aruka_smooth = true;
  var FIRST = ["image/ui/message_frame.png", "image/ui/message_frame_notab.png", "image/ui/btn_menu.png", "bgimage/title_bg.jpg", "image/ui/title_logo.png", "bgimage/home.jpg", "fgimage/chara/aruka/normal.png", "fgimage/chara/papa/normal.png", "image/ui/dice_panel.png", "image/ui/dice_success.png", "image/ui/dice_fail.png", "bgimage/home_front.jpg", "image/ui/end_overlay.png"];
  var REST = ["bgimage/road.jpg", "fgimage/chara/obaasan/normal.png", "fgimage/chara/couple/normal.png", "fgimage/chara/neko/normal.png", "fgimage/chara/neko/second.png", "bgimage/pharmacy.jpg", "fgimage/chara/yakuzaishi/normal.png", "bgimage/ambulance.jpg", "bgimage/conbini.jpg", "bgimage/maou.jpg", "bgimage/pharmacy_near.jpg", "bgimage/sky.jpg", "bgimage/space.jpg", "bgimage/toilet.jpg", "bgimage/world.jpg", "fgimage/chara/papa/longhair.png", "fgimage/chara/papa/pome.png", "fgimage/chara/papa/young.png", "image/ui/btn_menu_hover.png", "image/ui/dice_cheat.png", "image/ui/dice_crit.png", "image/ui/dice_fumble.png", "image/ui/dice_panel_gold.png", "image/ui/futon.png", "image/ui/gold_card.png", "image/ui/gold_die.png", "image/ui/manju.png", "image/ui/menu_overlay.png", "image/ui/rakuda.png", "image/ui/siren_light.png", "image/ui/system_bg.png"];
  var keep = window.aruka_keep = [], kag = TYRANO.kag, tags = kag.ftag.master_tag;

  // ---- 1. 先読み。keep に持っておくと、ブラウザが忘れずにすぐ出せる ----
  function load(src, done) {
    var im = new Image(), end = function () { if (done) { var d = done; done = null; d(); } };
    im.onload = function () { if (im.decode) im.decode().then(end, end); else end(); };
    im.onerror = end; im.src = "./data/" + src; keep.push(im);
  }
  function queue(list, width, done) {
    var i = 0, live = 0;
    (function more() {
      while (live < width && i < list.length) { live++; load(list[i++], function () { live--; more(); }); }
      if (!live && i >= list.length && done) { var d = done; done = null; d(); }
    })();
  }
  queue(FIRST, 6, function () { window.aruka_first_ready = true; queue(REST, 3); });
  // よく使う曲と音は、鳴らせるようになったら先に用意しておく
  var snd = setInterval(function () {
    if (!kag.tmp.ready_audio) return;
    clearInterval(snd);
    var b = $.getBrowser(), ext = (b == "safari" || b == "edge" || b == "msie") ? ".m4a" : ".ogg";
    $.each(["bgm/aruka_normal", "bgm/aruka_dice", "sound/dice_success", "sound/dice_fail"], function (i, f) { setTimeout(function () { keep.push(new Howl({ src: ["./data/" + f + ext] })); }, i * 400); });
  }, 200);

  // ---- 2. 曲と効果音：鳴り始めるのを待たずに次へ ----
  var play0 = tags.playbgm.start;
  tags.playbgm.start = function (pm) {
    if (pm.stop == "true" || !kag.tmp.ready_audio || (kag.stat.is_skip === true && pm.target == "se")) return play0.call(this, pm);
    // 本体は「鳴ったら画面のタップを受け付ける」ので、そこだけ働かせない（あとから鳴ったときに、よけいに1つ進むのを防ぐ）
    var k = Object.create(kag); k.layer = Object.create(kag.layer); k.layer.showEventLayer = function () {};
    var t = Object.create(this); t.kag = k;
    pm.stop = "true"; tags.playbgm.play.call(t, pm);
    if (pm.target != "se" && kag.stat.current_bgm_html5 === undefined) kag.stat.current_bgm_html5 = "false";
    kag.layer.showEventLayer(); kag.ftag.nextOrder();
  };

  // ---- 3. 場面の切り替えを短く。背景が変わるときは、前の名前も消しておく ----
  function cap(name, ms, before) {
    var s0 = tags[name].start;
    tags[name].start = function (pm) {
      if (parseInt(pm.time) > ms) pm.time = String(ms);
      if (before) before(pm);
      return s0.call(this, pm);
    };
  }
  function pace() { kag.stat.chara_time = "280"; kag.stat.pos_change_time = "300"; }
  cap("bg", 380, function (pm) { if (parseInt(pm.time) > 0) $(".chara_name_area").text(""); });
  cap("chara_show", 280, pace); cap("chara_hide", 240, pace);

  // ---- 4. タップで文章を最後まで出す ----
  var fast = false, guard = 0;
  function finish() { if (!fast) return; fast = false; clearTimeout(guard); kag.stat.is_nowait = false; }
  $.each(["p", "l", "s", "glink", "wait", "bg"], function (i, n) { var s0 = tags[n].start; tags[n].start = function () { finish(); return s0.apply(this, arguments); }; });
  document.addEventListener("click", function (e) {
    var st = kag.stat, el = e.target;
    if (!e.isTrusted || !el || !el.classList || !el.classList.contains("layer_event_click")) return;
    if (!kag.tmp.ready_audio || st.is_hide_message || st.is_skip === true) return;
    var t = kag.ftag.array_tag && kag.ftag.array_tag[kag.ftag.current_order_index], n = t ? t.name : "";
    if ((n == "p" || n == "l") && !st.is_adding_text) return;          // ふつうのタップ待ち：そのまま次へ
    e.stopPropagation(); e.preventDefault();                            // まだ文章の途中：次へは進めない
    if (fast || !(st.is_adding_text || n == "text" || n == "r" || n == "emb")) return;
    fast = true; st.is_nowait = true; st.is_click_text = true; guard = setTimeout(finish, 2000);
  }, true);
  // 本体は 0.35 秒以内の2回目のタップを捨てる（拡大防止のため）。拡大は CSS の touch-action で防ぎ、タップは受け付ける
  setInterval(function () {
    $(".layer_event_click").each(function () { if (!this.aruka_tap2) { this.aruka_tap2 = true; $(this).on("touchend", function (e) { e.stopPropagation(); }); } });
  }, 500);
})();
