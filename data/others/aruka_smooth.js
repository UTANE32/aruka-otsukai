/* アルカちゃんのおつかい 動きをなめらかにする v1.0（とくにスマホ向け）
   1. 絵を先に読み込んでおく（使う直前に取りに行くと、そのたびに止まるため）。絵を増やしたら FIRST / REST に足す
   2. 曲や効果音の読み込みを待たずに、ゲームを先へ進める
   3. 場面の切り替えを短くする
   4. 文字の表示中にタップしたら、その文章を最後まで一気に出す（すばやい連続タップも受け付ける） */
(function () {
  if (window.aruka_smooth) return;
  window.aruka_smooth = true;
  var FIRST = ["image/ui/message_window.png", "image/ui/message_frame_notab.png", "image/ui/btn_menu.png", "bgimage/title_bg.jpg", "image/ui/title_logo.png", "bgimage/home.jpg", "fgimage/chara/aruka/normal.png", "fgimage/chara/papa/normal.png", "image/ui/dice_panel.png", "image/ui/dice_success.png", "image/ui/dice_fail.png", "bgimage/home_front.jpg", "image/ui/end_overlay.png"];
  var REST = ["bgimage/road.jpg", "fgimage/chara/obaasan/normal.png", "fgimage/chara/couple/normal.png", "fgimage/chara/neko/normal.png", "fgimage/chara/neko/second.png", "bgimage/pharmacy.jpg", "fgimage/chara/yakuzaishi/normal.png", "bgimage/ambulance.jpg", "bgimage/conbini.jpg", "bgimage/maou.jpg", "bgimage/pharmacy_near.jpg", "bgimage/sky.jpg", "bgimage/space.jpg", "bgimage/toilet.jpg", "bgimage/world.jpg", "fgimage/chara/papa/longhair.png", "fgimage/chara/papa/pome.png", "fgimage/chara/papa/young.png", "image/ui/btn_menu_hover.png", "image/ui/dice_cheat.png", "image/ui/dice_crit.png", "image/ui/dice_fumble.png", "image/ui/dice_panel_gold.png", "image/ui/futon.png", "image/ui/gold_card.png", "image/ui/gold_die.png", "image/ui/manju.png", "image/ui/menu_overlay.png", "image/ui/rakuda.png", "image/ui/siren_light.png", "image/ui/system_bg.png", "fgimage/chara/tenshi/normal.png"];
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
    $.each(["bgm/aruka_normal", "bgm/aruka_dice", "bgm/aruka_select", "bgm/aruka_pharmacy", "sound/dice_success", "sound/dice_fail"], function (i, f) { setTimeout(function () { keep.push(new Howl({ src: ["./data/" + f + ext] })); }, i * 400); });
  }, 200);

  // ---- 2. 曲と効果音 ----
  // ・同じ曲が流れているあいだは、何度 [playbgm] が来ても流したままにする（iPhone では拡張子が .m4a に変わるので、拡張子を外して比べる）
  // ・違う曲に変わるときは、画面の切り替えが終わるまで前の曲を流し、次の曲と重ねながら入れかえる
  // ・前に流した曲に戻るときは、止めたところの続きから流す（「はじめから」を選んだときは最初から）
  // ・鳴り始めるのを待たずに、ゲームは先へ進める
  var play0 = tags.playbgm.start, stop0 = tags.stopbgm.start, song = "", playing = "", places = {}, turn = null, bgUntil = 0, hold = false;
  function base(f) { return String(f || "").replace(/^.*\//, "").replace(/\.\w+$/, ""); }
  function howl() { return kag.tmp.map_bgm && kag.tmp.map_bgm[0]; }
  function live() { var h = howl(); return !!h && h.playing() && !h.aruka_out; }
  function mark(h) { var at = h.seek(); if (playing && typeof at == "number") places[playing] = at; }   // 続きの場所を覚える
  function out(h, ms) { h.aruka_out = true; h.fade(h.volume(), 0, ms); setTimeout(function () { h.unload(); }, ms + 60); }
  function leave() {   // いまの曲を、続きの場所を覚えてから消す（エンド画面用）
    var h = howl(); turn = null;
    if (live()) { mark(h); delete kag.tmp.map_bgm[0]; out(h, 260); }
    song = playing = "";
  }
  function sound(pm, se) {   // 本体の再生処理。鳴ったときに本体が画面のタップを受け付け直す動きは止めておく（よけいに1つ進むため）
    var k = Object.create(kag); k.layer = Object.create(kag.layer); k.layer.showEventLayer = function () {};
    var t = Object.create(tags.playbgm); t.kag = k; pm.stop = "true"; tags.playbgm.play.call(t, pm);
    if (!se && kag.stat.current_bgm_html5 === undefined) kag.stat.current_bgm_html5 = "false";
  }
  function begin() {   // 前の曲を消しながら、次の曲を重ねて始める（あいだに無音を作らない）。天使の曲だけは、いつも出だしから鳴らす
    var a = turn, at = a.name == "aruka_angel" ? 0 : places[a.name], old = live() ? howl() : null; turn = null;
    if (old) { mark(old); old.aruka_out = true; delete kag.tmp.map_bgm[0]; }   // 本体に渡すと、すぐ止められてしまうので外しておく
    playing = a.name; sound(a.pm);
    kag.stat.current_bgm = a.name + ".ogg";   // どのブラウザで作ったセーブでも同じ書き方にする
    var h = howl(), done = false;
    function swap() { if (old && !done) { done = true; out(old, a.name == "aruka_angel" ? 300 : 700); } }
    if (h) h.once("play", function () { swap(); if (at > 0.5 && h === howl()) h.seek(at); });
    setTimeout(swap, 2000);   // 次の曲が鳴らなくても、前の曲は必ず消す
  }
  setInterval(function () {
    if (!turn) return;
    var st = kag.stat, t = kag.ftag.array_tag && kag.ftag.array_tag[kag.ftag.current_order_index], n = t ? t.name : "", now = Date.now();
    if ($(".aruka_curtain.on").length || now < bgUntil || now - turn.t < 200) return;
    if (st.is_adding_text || n == "p" || n == "l" || n == "s" || now - turn.t > 700) begin();
  }, 30);
  tags.playbgm.start = function (pm) {
    var se = pm.target == "se", go = pm.stop != "true";
    if (!kag.tmp.ready_audio || (kag.stat.is_skip === true && se)) return play0.call(this, pm);
    if (se) { if (!go) return play0.call(this, pm); sound(pm, true); }
    else {
      var name = base(pm.storage);
      if (name == playing && live()) { turn = null; song = name; }      // 変わる前に元の曲へ戻った
      else if (!(turn && turn.name == name)) {
        var first = !howl() && !kag.aruka_bgm_once; kag.aruka_bgm_once = true; song = name; pm.stop = "true"; turn = { name: name, pm: pm, t: Date.now() };
        if (first) begin();       // いちばん最初の曲は、画面をタップした流れのまま鳴らす（あとから鳴らすと止めるブラウザがある）
      }
      kag.stat.current_bgm = name + ".ogg";
    }
    if (go) { kag.layer.showEventLayer(); kag.ftag.nextOrder(); }
  };
  tags.stopbgm.start = function (pm) {
    if (pm.target == "bgm") { if (hold) { if (pm.stop == "false") kag.ftag.nextOrder(); return; } turn = null; song = playing = ""; }
    return stop0.apply(this, arguments);
  };
  window.aruka_bgm_rest = leave;                                 // エンド画面で、曲をいったん休ませる
  window.aruka_bgm = function () { return { song: song, waiting: !!turn, live: live(), at: live() ? howl().seek() : -1 }; };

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
  cap("bg", 380, function (pm) { bgUntil = Date.now() + (parseInt(pm.time) || 0) + 20; if (parseInt(pm.time) > 0) $(".chara_name_area").text(""); });
  cap("chara_show", 280, pace); cap("chara_hide", 240, pace);

  // ---- 4. タップで文章を最後まで出す ----
  var fast = false, guard = 0, stopDice = false;
  function finish() { if (!fast) return; fast = false; clearTimeout(guard); kag.stat.is_nowait = false; }
  $.each(["p", "l", "s", "glink", "wait", "bg"], function (i, n) { var s0 = tags[n].start; tags[n].start = function () { finish(); if (n == "p" || n == "l") kag.stat.is_click_text = false; var r = s0.apply(this, arguments);
    if (n == "p" || n == "l") $(".img_next").attr("src", "data:image/gif;base64,R0lGODlhAQABAIAAAAAAAP///yH5BAEAAAAALAAAAAABAAEAAAIBRAA7");   // 本体の水色のドットを透明に（ピンクの逆三角は aruka_ui.css）
    return r; }; });
  // ダイスを止めるタップは、案内の文字が出ている途中でも1回で効くようにする
  var l0 = tags.l.start;
  tags.l.start = function () {
    var r = l0.apply(this, arguments);
    if (stopDice) { stopDice = false; if (kag.stat.f.aruka_rolling === true) setTimeout(function () { if (kag.stat.f.aruka_rolling === true && !busy()) $(".layer_event_click").trigger("click"); }, 0); }
    return r;
  };
  // ---- 5. 連打に強くする ----
  // 叩き続けている途中に出てきた選択肢は、いったん手を止める（0.35秒）まで押せない。勢いで押してしまうのを防ぐ
  var born = 0, chain = 0, lastTap = { t: 0, x: 0, y: 0 }, chosen = 0;
  var g0 = tags.glink.start;
  tags.glink.start = function () { born = Date.now(); return g0.apply(this, arguments); };
  function press(e) {
    if (e.isTrusted === false) return;
    var p = (e.changedTouches && e.changedTouches[0]) || e, now = Date.now(), el = e.target, g = el && el.closest && el.closest(".glink_button");
    if (now - lastTap.t > 350 || Math.abs(p.clientX - lastTap.x) + Math.abs(p.clientY - lastTap.y) > 90) chain = now;
    lastTap = { t: now, x: p.clientX, y: p.clientY };
    if (g && (chain < born || now - chosen < 350)) { e.stopImmediatePropagation(); if (e.cancelable) e.preventDefault(); block = true; return; }
    block = false; if (g) chosen = now;
  }
  var block = false;
  window.addEventListener("touchstart", press, { capture: true, passive: false });
  window.addEventListener("mousedown", press, true);
  $.each(["touchend", "mouseup", "click"], function (i, t) {
    window.addEventListener(t, function (e) {
      if (block && e.isTrusted && e.target.closest && e.target.closest(".glink_button")) { e.stopImmediatePropagation(); if (e.cancelable) e.preventDefault(); }
    }, { capture: true, passive: false });
  });
  var opening = 0;
  function busy() {   // メニューが開いている・開きかけ・セーブ中
    if ($(".layer_menu").css("display") != "none") { opening = 0; return true; }
    if ($(".aruka_curtain.on").length) return true;
    return Date.now() - opening < 1200 || $(".aruka_saving").not(".done").length > 0;
  }
  // ずれたまま保存されたデータ（以前の版で、セーブ中に連打したときなど）を、ロードしたときに立て直す
  var load1 = kag.menu.loadGameData;
  kag.menu.loadGameData = function (d, o) {
    opening = 0; finish(); stopDice = false; if (window.aruka_skip) window.aruka_skip(false);
    hold = !!(d && d.stat && song && base(d.stat.current_bgm) == song && live()); setTimeout(function () { hold = false; }, 600);   // 同じ曲のセーブなら、流したまま
    if (d && d.stat && d.stat.is_wait) { d.stat.is_wait = false; d.stat.is_strong_stop = false; o = $.extend({}, o, { auto_next: "yes" }); }
    // 文字が出ている途中のセーブ：残りの文字を全部出して、次のタップ待ちまで進める（そのままだと、何を押しても進まない）
    var typing = !!(d && d.stat && d.stat.is_adding_text === true && d.stat.is_strong_stop !== true && d.stat.is_wait !== true);
    if (d && d.stat) { d.stat.is_click_text = false; d.stat.is_adding_text = false; d.stat.is_nowait = false; }
    var atChoice = d && d.stat && d.stat.is_strong_stop === true, r = load1.call(this, d, o);
    if (typing) { var stat = kag.stat; setTimeout(function () {
      var a = kag.ftag.array_tag && kag.ftag.array_tag[kag.ftag.current_order_index], st = kag.stat;
      if (st !== stat || st.is_adding_text || st.is_strong_stop || !a || !/^(text|emb)$/.test(a.name)) return;   // もう進んでいたら、何もしない
      $(".message_inner .current_span span").css({ opacity: 1, visibility: "visible" }); kag.ftag.nextOrder();
    }, 500); }
    setTimeout(function () {
      var st = kag.stat;
      if (atChoice && st.is_strong_stop && !st.is_wait && st.current_scenario == "aruka.ks" && st.f.cp_label && !$(".glink_button, .aruka_gold, .end_ui").length)
        { st.f.aruka_rolling = false; $(".dice_ui").remove(); kag.ftag.startTag("jump", { storage: "aruka.ks", target: "*retry" }); }
    }, 1500);
    return r;
  };
  // メニュー・セーブ・ロード・ログは、開いている最中にもう一度開かない
  $.each(["showMenu", "displaySave", "displayLoad", "displayLog"], function (i, n) {
    var f0 = kag.menu[n], opened = 0;
    kag.menu[n] = function () { if (Date.now() - opened < 400) return false; opened = Date.now();
      // 開ききるまでのすき間に、裏でゲームが進まないようにする（オートの待ち時間も止める）
      opening = opened; kag.stat.is_wait_auto = false;
      if (n == "displaySave" || n == "displayLoad") $(".aruka_sys_save, .aruka_sys_load").remove();
      var ok = f0.apply(this, arguments); if (ok === false) opening = 0; return ok; };
  });
  // セーブが終わるまで、ほかの操作を受けつけない。
  // （本体は画面を閉じてから裏で撮影するので、その間に進めると「台本の場所」と「画面」がずれたデータになり、ロードすると止まる）
  var save0 = kag.menu.doSave;
  kag.menu.doSave = function (num, cb) {
    if ($(".aruka_saving").length) return;
    var $menu = $(".layer_menu"), $s = $('<div class="aruka_saving"><b>セーブ中…</b></div>').appendTo("body"), t = setTimeout(function () { end("セーブできませんでした", false); }, 8000), over = false;
    $s.on("touchstart touchend mousedown mouseup click", function (e) { e.stopPropagation(); if (e.cancelable) e.preventDefault(); });
    // 終わったことを見せてから、表示とセーブ画面を同時に閉じる
    function end(text, ok) {
      if (over) return; over = true; clearTimeout(t); $menu.removeAttr("data-html2canvas-ignore"); $s.addClass("done").toggleClass("ng", !ok).children().text(text);
      setTimeout(function () { if (ok && $(".aruka_sys_save").length) $menu.hide().empty(); $s.remove(); }, ok ? 700 : 1600);
    }
    $menu.attr("data-html2canvas-ignore", "true");   // セーブ画面は開いたまま撮影するので、サムネイルには写らないようにする
    return save0.call(this, num, function () {
      var d = kag.menu.getSaveData().data[num], $li = $(".aruka_sys_save .save_display_area[data-num='" + num + "']");
      if (!d || !d.save_date) return end("セーブできませんでした", false);
      $li.removeClass("is_empty").find(".save_list_item_thumb").empty().append($("<img>").attr("src", d.img_data));
      $li.find(".save_list_item_date").text(d.save_date); $li.find(".save_list_item_text").text($("<div>").html(d.title).text());
      end("セーブしました！", true); if (cb) cb.apply(this, arguments);
    });
  };
  // メニューの開け閉めを速くする（本体は 0.3 秒ずつ）。画面の部品も先に取っておく
  $.each(["fadeIn", "fadeOut"], function (i, n) {
    var f0 = $.fn[n];
    $.fn[n] = function (ms) { if (this.is(".layer_menu") && ms > 100) arguments[0] = 100; return f0.apply(this, arguments); };
  });
  $.each(["menu", "save", "load", "backlog"], function (i, n) { $.get("./data/others/aruka_" + n + ".html"); });

  // ---- 幕：タイトル⇔本編の切り替え。前の画面の部品が一瞬残って見えないよう、いったん幕を閉じて、次の画面がそろってから開く ----
  function curtain(go, title) {
    var $c = $('<div class="aruka_curtain"></div>').appendTo(".tyrano_base"), t0 = Date.now(), went = 0;
    $c.on("touchstart touchend mousedown mouseup click", function (e) { e.stopPropagation(); if (e.cancelable !== false) e.preventDefault(); });
    void $c[0].offsetWidth; $c.addClass("on");
    setTimeout(function () { went = Date.now(); go(); }, 260);
    var timer = setInterval(function () {
      var st = kag.stat, t = kag.ftag.array_tag && kag.ftag.array_tag[kag.ftag.current_order_index], n = t ? t.name : "", inTitle = st.current_scenario == "aruka_title.ks";
      var ready = went && Date.now() - went > 80 && inTitle == title && ((n == "s" && $(".glink_button").length > 0) || (!title && (st.is_adding_text || n == "p" || n == "l")));
      if (!ready && Date.now() - t0 < 5000) return;
      clearInterval(timer); setTimeout(function () { $c.removeClass("on").addClass("off"); setTimeout(function () { $c.remove(); }, 380); }, 60);
    }, 30);
  }
  var jump0 = tags.jump.start;
  tags.jump.start = function (pm) {
    var me = this, to = String(pm.target || ""), title = to == "*to_title" || to == "*title";
    if (!(title || to == "*start" || (to == "*true" && kag.stat.current_scenario == "aruka_title.ks")) || !kag.tmp.ready_audio || $(".aruka_curtain").length) return jump0.apply(this, arguments);
    if (to == "*start") places = {};
    curtain(function () { jump0.call(me, pm); }, title);
  };

  // ---- 選択肢：押したらすぐ色を変え、ゲーム側の用意ができしだい1回だけ決定する ----
  // （本体は、選択肢が出そろう前に押すと何もせず捨ててしまう。スキップ直後に起きやすい）
  var down = null;
  function choose(g) {
    // エンド画面の「タイトルへ」は、メニューと同じように確認してから戻る
    if (/^(タイトルへ|Title Screen)$/.test($(g).text()) && $(".end_ui").length && !g.aruka_yes) {
      $(g).removeClass("aruka_down"); if (busy()) return;
      $.confirm("タイトルに戻りますか？<small>見つけたエンドは記録されています</small>", function () {
        if (!g.isConnected) return;
        g.aruka_yes = true; if (window.aruka_sound_click) window.aruka_sound_click({ target: g }); choose(g);
      });
      return;
    }
    var till = Date.now() + 2000;
    (function go() {
      if (!g.isConnected) return;
      if (busy()) { $(g).removeClass("aruka_down"); return; }
      if (kag.stat.is_strong_stop === true) { chosen = Date.now(); $(g).click(); return; }   // 本体の決定処理（スマホでは tap、PCでは click）
      if (Date.now() < till) setTimeout(go, 15); else $(g).removeClass("aruka_down");
    })();
  }
  function choice(e) {
    var g = e.isTrusted !== false && e.target.closest && e.target.closest(".glink_button"); if (!g) { if (e.type != "touchstart" && down) { $(down).removeClass("aruka_down"); down = null; } return; }
    if (e.defaultPrevented && block) return;
    e.stopImmediatePropagation(); if (e.cancelable) e.preventDefault();
    var p = (e.changedTouches && e.changedTouches[0]) || e;
    if (e.type == "touchstart" || e.type == "mousedown") { if (e.button) return; down = g; down.aruka_xy = [p.clientX, p.clientY]; $(g).addClass("aruka_down"); }
    else if (e.type == "touchend" || e.type == "mouseup") {
      if (down === g && g.aruka_xy && Math.abs(p.clientX - g.aruka_xy[0]) + Math.abs(p.clientY - g.aruka_xy[1]) < 60) { if (e.type == "touchend" && window.aruka_sound_click) window.aruka_sound_click({ target: g }); down = null; choose(g); }
      else $(g).removeClass("aruka_down");
    }
  }
  $.each(["touchstart", "touchend", "mousedown", "mouseup", "click"], function (i, t) { window.addEventListener(t, choice, { capture: true, passive: false }); });

  // ---- 確認の画面（タイトルに戻ります、など）の言葉と、タイトルへの戻り方 ----
  $(".remodal-cancel").text("いいえ"); $(".remodal-confirm").text("はい").insertBefore(".remodal-cancel");   // 左が「はい」、右が「いいえ」
  kag.backTitle = function () {
    $.confirm("タイトルに戻りますか？<small>セーブしていないところは消えます</small>", function () {
      kag.stat.f.aruka_rolling = false; kag.stat.is_skip = false; finish();
      $(".layer_menu").hide().empty(); if (window.aruka_hush) window.aruka_hush();
      kag.ftag.startTag("jump", { storage: "aruka.ks", target: "*to_title" });   // ページを読み込み直さないので、すぐ戻れる
    });
  };

  // ---- 6. メニューボタン：文字の途中や場面の切り替え中に押しても、開けるようになりしだい開く（本体は無視してしまう） ----
  var want = 0;
  function idle() {
    var st = kag.stat, t = kag.ftag.array_tag && kag.ftag.array_tag[kag.ftag.current_order_index], n = t ? t.name : "";
    if (st.is_adding_text || st.is_wait || Date.now() - chosen < 350 || $(".glink_button.aruka_down").length || busy()) return false;
    return ((n == "p" || n == "l") && $(".layer_event_click").css("display") != "none") || (n == "s" && st.is_strong_stop);
  }
  setInterval(function () {
    if (!want) return;
    if ($(".layer_menu").css("display") != "none" || $(".aruka_gold, .aruka_sys_list").length || Date.now() - want > 5000) { want = 0; return; }
    if (idle()) { want = 0; kag.menu.showMenu(); } else complete();
  }, 40);
  function menuButton(e) {
    if (e.isTrusted === false || !e.target.closest || !e.target.closest(".aruka_sysbtn")) return;
    e.stopImmediatePropagation(); if (e.cancelable) e.preventDefault();
    if (e.type != "touchend" && e.type != "click") return;
    if (window.aruka_sound_click) window.aruka_sound_click({ target: e.target });
    kag.stat.is_skip = false; want = Date.now();
  }
  $.each(["touchstart", "touchend", "mousedown", "click"], function (i, t) { window.addEventListener(t, menuButton, { capture: true, passive: false }); });

  // 画面のタップを受けたとき。まだ文章の途中なら最後まで出して true を返す（次へは進めない）
  function complete() {
    var st = kag.stat;
    if ($(".layer_event_click").css("display") == "none" || busy() || Date.now() - chosen < 350) return true;
    if (!kag.tmp.ready_audio || st.is_hide_message || st.is_skip === true) return false;
    var t = kag.ftag.array_tag && kag.ftag.array_tag[kag.ftag.current_order_index], n = t ? t.name : "";
    // 文章が出終わった瞬間にタップすると「途中で押した」印が残り、次へ進めなくなることがあるので、待っている間は消しておく
    if ((n == "p" || n == "l") && !st.is_adding_text) { st.is_click_text = false; return false; }    // ふつうのタップ待ち：そのまま次へ
    if (fast || !(st.is_adding_text || n == "text" || n == "r" || n == "emb")) return true;
    if (st.f.aruka_rolling === true) stopDice = true;
    fast = true; st.is_nowait = true; if (st.is_adding_text) st.is_click_text = true; guard = setTimeout(finish, 2000);
    return true;
  }
  document.addEventListener("click", function (e) {   // マウス
    if (!e.isTrusted || !e.target.classList || !e.target.classList.contains("layer_event_click")) return;
    if (complete()) { e.stopPropagation(); e.preventDefault(); }
  }, true);
  // スマホ：クリックを待たず、指を離した瞬間に自分で進める。
  // （本体は 0.35 秒以内の2回目のタップを捨て、iPhone は画面が動いていると1回目をクリックにしないことがあるため）
  var from = null, at = 0;
  function pos(e) { var t = e.changedTouches && e.changedTouches[0]; return t ? [t.clientX, t.clientY] : null; }
  var OTHER = ".remodal-confirm, .remodal-cancel";
  document.addEventListener("touchstart", function (e) { from = e.touches.length == 1 ? pos(e) : null; at = Date.now(); }, { capture: true, passive: true });
  document.addEventListener("touchend", function (e) {
    var p = pos(e), a = from, el = e.target; from = null;
    if (!a || !p || !el.classList || Math.abs(p[0] - a[0]) + Math.abs(p[1] - a[1]) > 24 || Date.now() - at > 1500) return;
    if (el.classList.contains("layer_event_click")) {
      e.preventDefault(); setTimeout(function () { kag.key_mouse.is_swipe = false; if (!complete()) $(el).trigger("click"); }, 0);   // 本体の touchend の処理が済んでから
    } else if ($(el).closest(OTHER).length) { e.preventDefault(); $(el).closest(OTHER)[0].click(); }
  }, { capture: true, passive: false });
})();
