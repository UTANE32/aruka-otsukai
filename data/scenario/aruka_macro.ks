; アルカちゃんのおつかい マクロ定義
; ティラノスクリプト V6想定 / UTF-8
; aruka.ks の *start と make.ks（セーブデータをロードしたとき）の両方から [call] で読み込む。
; マクロはセーブデータにも保存されるため、古いセーブをロードしても最新の定義になるようにしている。
; ---- ウィンドウ切替マクロ：会話＝名前タブあり／ダイス・選択肢＝タブなし ----
[macro name="win_talk"]
[position layer="message0" page="fore" frame="ui/message_window.png" marginl="48" margint="68" marginr="56" marginb="16"]
[endmacro]
[macro name="win_system"]
[position layer="message0" page="fore" frame="ui/message_frame_notab.png" marginl="48" margint="52" marginr="56" marginb="16"]
[endmacro]
; ※ 本体はタグの値の中の半角スペースを消してしまうため、表示用の空白には消えない空白(U+00A0)を使っている
; ---- エンド画面マクロ：type=種別 title=タイトル color=種別の文字色 ----
; 見たエンドの番号（type の末尾2文字）を sf.aruka_ends に記録する。sf はセーブとは別に残り続ける
[macro name="end_screen"]
[iscript]
(function () {
  TYRANO.kag.stat.is_skip = false; var id = String(mp.type || "").slice(-2);
  if (!sf.aruka_ends) sf.aruka_ends = {};
  if (/^[0-9][0-9]$/.test(id)) sf.aruka_ends[id] = 1;
  tf.aruka_count = Object.keys(sf.aruka_ends).length;
})();
[endscript]
[layopt layer="message0" visible="false"]
[layopt layer="2" visible="true"]
[image layer="2" name="end_ui" folder="image" storage="ui/end_overlay.png" left="0" top="0" time="600"]
[ptext face="ArukaMaru" layer="2" name="end_ui" x="0" y="170" width="1280" align="center" size="34" bold="bold" color="%color|0xd9706a" text="%type"]
[ptext face="ArukaMaru" layer="2" name="end_ui" x="0" y="225" width="1280" align="center" size="60" bold="bold" color="0x4a3b36" text="%title"]
[ptext face="ArukaMaru" layer="2" name="end_ui" x="0" y="372" width="1280" align="center" size="26" color="0x4a3b36" text="&'最終SAN値　' + f.san + ' / 100　　見つけたエンド　' + tf.aruka_count + ' / 23'"]
[endmacro]
; ---- エンド画面の後片付け ----
; ---- ダイスロール演出 ----
; 結果のハンコが大きい状態から押される動き
[keyframe name="aruka_stamp"]
[frame p="0%" scale="2.4" rotate="-8deg" opacity="0"]
[frame p="70%" scale="0.92" rotate="-8deg" opacity="1"]
[frame p="100%" scale="1" rotate="-8deg" opacity="1"]
[endkeyframe]
; ダイスを回し、プレイヤーのクリックで止める。止めた時点で f.aruka_dice（出目）と f.aruka_success（成否）を決める
[macro name="dice_roll"]
[eval exp="f.aruka_target = Math.min(100, f.san + (f.aruka_bonus || 0))"]
[layopt layer="2" visible="true"]
[if exp="f.aruka_pick > 0"]
[image layer="2" name="dice_ui" folder="image" storage="ui/dice_panel_gold.png" left="460" top="36" time="200"]
[else]
[image layer="2" name="dice_ui" folder="image" storage="ui/dice_panel.png" left="460" top="36" time="200"]
[endif]
[ptext face="ArukaMaru" layer="2" name="dice_ui" x="460" y="62" width="360" align="center" size="30" bold="bold" color="0xd9706a" text="1D100"]
[ptext face="ArukaMaru" layer="2" name="dice_ui,dice_num" x="460" y="114" width="360" align="center" size="96" bold="bold" color="0x4a3b36" text="--"]
[ptext face="ArukaMaru" layer="2" name="dice_ui,dice_goal" x="460" y="248" width="360" align="center" size="24" bold="bold" color="0x4a3b36" text="&'目標：' + f.aruka_target + ' 以下で成功'"]
; 数字を回し始める（実際に回すのはファイル末尾のタイマー。f に入れておくので、ロードしても回り続ける）
[eval exp="f.aruka_rolling = true; TYRANO.kag.stat.is_skip = false"]
[cm]
画面をクリックしてダイスを止めよう！[l]
[cm]
; クリックした瞬間に出目を決めて、ピタッと止める
[iscript]
f.aruka_rolling = false;
// 金のダイスで選んだ出目（f.aruka_pick）があれば、必ずその目で止まる
f.aruka_dice = f.aruka_pick > 0 ? f.aruka_pick : Math.floor(Math.random() * 100) + 1;
f.aruka_pick = 0;
// ランク：1〜5はクリティカル（必ず成功）、96〜100はファンブル（必ず失敗）
f.aruka_rank = f.aruka_dice <= 5 ? "crit" : f.aruka_dice >= 96 ? "fumble" : f.aruka_dice <= f.aruka_target ? "ok" : "ng";
f.aruka_success = (f.aruka_rank == "crit" || f.aruka_rank == "ok");
if (f.aruka_cheat === true) { f.aruka_rank = "cheat"; f.aruka_success = true; f.aruka_cheat = false; }
$(".dice_num").text(String(f.aruka_dice));
[endscript]
[wait time="300"]
[if exp="f.aruka_rank == 'cheat'"]
[ptext layer="2" x="460" y="248" name="dice_goal" overwrite="true" color="0xc98a12" text="&f.aruka_dice + '！　指定どおり！'"]
[image layer="2" name="dice_ui,dice_stamp" folder="image" storage="ui/dice_cheat.png" left="480" top="284"]
[playse storage="dice_success.ogg"]
[kanim name="dice_stamp" keyframe="aruka_stamp" time="350"]
[elsif exp="f.aruka_rank == 'crit'"]
[ptext layer="2" x="460" y="248" name="dice_goal" overwrite="true" color="0xe0608f" text="&f.aruka_dice + '！　クリティカル！'"]
[image layer="2" name="dice_ui,dice_stamp" folder="image" storage="ui/dice_crit.png" left="480" top="284"]
[playse storage="se_crit.ogg"]
[kanim name="dice_stamp" keyframe="aruka_stamp" time="350"]
[elsif exp="f.aruka_rank == 'fumble'"]
[ptext layer="2" x="460" y="248" name="dice_goal" overwrite="true" color="0x7b5ea7" text="&f.aruka_dice + '……ファンブル……'"]
[playse storage="se_fumble.ogg"]
[quake time="300" count="3" hmax="7" vmax="2"]
[image layer="2" name="dice_ui,dice_stamp" folder="image" storage="ui/dice_fumble.png" left="480" top="284"]
[kanim name="dice_stamp" keyframe="aruka_stamp" time="350"]
[elsif exp="f.aruka_success"]
[ptext layer="2" x="460" y="248" name="dice_goal" overwrite="true" color="0xc98a12" text="&f.aruka_dice + ' ≦ ' + f.aruka_target + '　目標クリア！'"]
[image layer="2" name="dice_ui,dice_stamp" folder="image" storage="ui/dice_success.png" left="480" top="284"]
[playse storage="dice_success.ogg"]
[kanim name="dice_stamp" keyframe="aruka_stamp" time="350"]
[else]
[ptext layer="2" x="460" y="248" name="dice_goal" overwrite="true" color="0x5f7189" text="&f.aruka_dice + ' ＞ ' + f.aruka_target + '　目標オーバー…'"]
; 揺れ（quake）は画面の部品を付け替えるため、札のアニメが再生し直されてしまう。先に揺らしてから札を押す
[playse storage="dice_fail.ogg"]
[quake time="250" count="2" hmax="4" vmax="2"]
[image layer="2" name="dice_ui,dice_stamp" folder="image" storage="ui/dice_fail.png" left="480" top="284"]
[kanim name="dice_stamp" keyframe="aruka_stamp" time="350"]
[endif]
[wait time="600"]
[endmacro]
; 判定結果の表示とSAN値の増減。
;   ok / ng     = 成功 / 失敗のときの行き先
;   cri / fum   = クリティカル / ファンブル専用の行き先（省略すると ok / ng と同じ）
;   crit/fumble = 特別な一文
;   perk        = クリティカルのごほうび fire:次の判定の目標+20 / steel:次のSAN値減少を1回防ぐ / truth:SAN値が100になる
; クリティカル +20／成功 −5／失敗 −10／ファンブル −20（やり直すときは、減ったあとの値から続く）。失敗で0になったら *end12（正気喪失）
[macro name="dice_result"]
[iscript]
f.aruka_before = f.san;
f.aruka_bonus = 0;
var rk = f.aruka_rank, dl = { crit: 20, ok: -5, ng: -10, fumble: -20 }[rk], extra = "";
if (dl < 0 && f.aruka_guard === true) { dl = 0; f.aruka_guard = false; extra = "　鋼の意志が守ってくれた！"; }
if (rk == "crit" && mp.perk == "fire") f.aruka_bonus = 20;
if (rk == "crit" && mp.perk == "steel") f.aruka_guard = true;
if (rk == "crit" && mp.perk == "truth") dl = 100;
f.san = Math.max(0, Math.min(100, f.san + dl));
f.aruka_next = rk == "crit" ? (mp.cri || mp.ok) : rk == "fumble" ? (mp.fum || mp.ng) : f.san <= 0 ? (f.aruka_angel0 === true ? "*end12" : "*angel_zero") : rk == "ok" ? mp.ok : mp.ng;
f.aruka_msg = { crit: "クリティカル！　" + mp.crit, ok: "成功！", ng: "失敗……", fumble: "ファンブル！　" + mp.fumble }[rk];
var df = f.san - f.aruka_before;
f.aruka_sign = (df > 0 ? "+" : df < 0 ? "−" : "±") + Math.abs(df) + extra;
[endscript]
#
出目：[emb exp="f.aruka_dice"][r]
[emb exp="f.aruka_msg"][r]
SAN値：[emb exp="f.aruka_before"] → [emb exp="f.san"]（[emb exp="f.aruka_sign"]）[p]
[dice_clear]
[endmacro]
[macro name="dice_clear"]
[free layer="2" name="dice_ui"]
[endmacro]
; ---- BGM切替マクロ（同じ曲が流れていれば何もしない）----
; data/bgm/ に .ogg と .m4a（Safari・Edge用。本体が自動で切替）を置いている
[macro name="bgm_normal"]
[if exp="TYRANO.kag.stat.current_bgm != 'aruka_normal.ogg'"]
[playbgm storage="aruka_normal.ogg" fadein="true" time="600"]
[endif]
[endmacro]
[macro name="bgm_dice"]
[if exp="TYRANO.kag.stat.current_bgm != 'aruka_dice.ogg'"]
[playbgm storage="aruka_dice.ogg" fadein="true" time="600"]
[endif]
[endmacro]
; ---- 残像マクロ：name=キャラ名 mode=in（残像を引いて登場）/dodge（残像を残してよける） dx=移動距離 ----
[macro name="zanzou"]
[iscript]
(function () {
  if (window.aruka_se) aruka_se("se_dodge"); var name = mp.name || "obaasan", mode = mp.mode || "dodge", dx = parseInt(mp.dx || 200);
  var $c = $(".layer_fore").find("." + name + ".tyrano_chara").first();
  if (!$c.length) return;
  $("#aruka_ready").remove(); if (mode == "in") return window.aruka_dash($c, name, dx); var base = parseInt($c.css("left")) || 0, n = 5;
  var from = (mode == "in") ? base + dx : base, to = (mode == "in") ? base : base + dx;
  for (var i = 0; i < n; i++) {
    var t = i / n, x = from + (to - from) * t;
    var op = (mode == "in") ? 0.12 + 0.45 * t : 0.6 - 0.45 * t;
    var $g = $c.clone().removeClass("tyrano_chara").removeClass(name).addClass("aruka_zanzou");
    $g.css({ left: x + "px", opacity: op, display: "block", filter: "brightness(1.15) saturate(0.7)" });
    $g.insertBefore($c);
    // よけるときは元の位置の残像を長めに残す（「それは残像だよ」）
    var delay = (mode == "dodge" && i == 0) ? 900 : 150 + i * 70;
    (function ($g, d) {
      setTimeout(function () { $g.css({ transition: "opacity 0.5s", opacity: 0 }); setTimeout(function () { $g.remove(); }, 550); }, d);
    })($g, delay);
  }
  $c.stop(true).css({ left: from + "px", opacity: 1 }).animate({ left: to }, 140);
})();
[endscript]
[wait time="700"]
[endmacro]
; ---- キャラ演出マクロ：name=キャラ名 fx=jump/shake/glow/sparkle/smoke/flash/clear wait=待つ時間(ms) ----
; 見た目は aruka_ui.css の .fx_* で定義
[macro name="chara_fx"]
[iscript]
(function () {
  var name = mp.name || "papa", fx = mp.fx || "jump"; if (/^(ride|takeoff|loop)$/.test(fx)) { if (window.aruka_fly) aruka_fly(fx); return; }   // 猫にまたがって飛ぶ（data/others/aruka_fly.js）
  if (window.aruka_se && fx != "clear" && fx != "glow") aruka_se("se_" + fx);
  var $c = $(".layer_fore").find("." + name + ".tyrano_chara").first();
  if (fx == "flash") {
    var $f = $('<div class="fx_flash"></div>'); $(".tyrano_base").append($f);
    setTimeout(function () { $f.remove(); }, 900); return;
  }
  if (!$c.length) return;
  if (fx == "jump")    { $c.removeClass("fx_jump"); void $c[0].offsetWidth; $c.addClass("fx_jump"); setTimeout(function () { $c.removeClass("fx_jump"); }, 950); }
  if (fx == "shake")   { $c.addClass("fx_shake"); }
  if (fx == "glow")    { $c.find("img").addClass("fx_glow"); }
  if (fx == "clear")   { $c.removeClass("fx_shake fx_jump"); $c.find("img").removeClass("fx_glow"); }
  if (fx == "smoke") {
    var cw = $c.width() || 400, ch = $c.height() || 600, cl = parseInt($c.css("left")) || 0, ct = $c.position().top;
    for (var k = 0; k < 26; k++) {
      var d = 130 + Math.random() * 130;
      var $m = $('<span class="fx_smoke"></span>');
      $m.css({ left: (cl + cw * (0.1 + Math.random() * 0.8) - d / 2) + "px", top: (ct + ch * (0.05 + Math.random() * 0.6) - d / 2) + "px", width: d + "px", height: d + "px", "animation-delay": (Math.random() * 0.35) + "s" });
      $c.parent().append($m); (function ($m) { setTimeout(function () { $m.remove(); }, 2300); })($m);
    }
  }
  if (fx == "sparkle") {
    var w = $c.width() || 400, h = $c.height() || 600;
    for (var i = 0; i < 10; i++) {
      var $s = $('<span class="fx_star"></span>');
      var sz = 18 + Math.random() * 22;
      $s.css({ left: (Math.random() * (w - sz)) + "px", top: (40 + Math.random() * h * 0.55) + "px", width: sz + "px", height: sz + "px", "animation-delay": (i * 0.07) + "s" });
      $c.append($s); (function ($s) { setTimeout(function () { $s.remove(); }, 2000); })($s);
    }
  }
})();
[endscript]
[wait time="%wait|1"]
[endmacro]
; ---- 猫で画面を埋め尽くす（レイヤー1に20匹。[end_clear] で消える） ----
[macro name="neko_party"]
[layopt layer="1" visible="true"]
[iscript]
(function () {
  if (window.aruka_se) aruka_se("se_cats"); var $L = TYRANO.kag.layer.getLayer("1", "fore"), n = 0, order = [];
  var tone = ["none", "grayscale(1) brightness(0.62)", "saturate(1.5) hue-rotate(-14deg)", "none", "grayscale(0.85) brightness(1.08)", "sepia(0.5) brightness(0.8)"];
  $L.find(".aruka_cats").remove();
  $.each([[6, -58, 112], [7, 66, 0], [7, 188, 48]], function (r, row) {
    for (var i = 0; i < row[0]; i++) {
      var second = (i + r) % 3 == 1;
      var $c = $('<img class="aruka_cats">').attr("src", "./data/fgimage/chara/neko/" + (second ? "second" : "normal") + ".png");
      $c.css({ left: (row[2] - 50 + i * 186) + "px", top: (row[1] + (i % 2) * 16) + "px", filter: second ? "none" : tone[(i * 2 + r) % 6] });
      $L.append($c); order.push($c); n++;
    }
  });
  order.sort(function () { return Math.random() - 0.5; });
  $.each(order, function (k, $c) { $c.css("animation-delay", (k * 0.09) + "s, " + (k * 0.09 + 0.45) + "s"); });
})();
[endscript]
[wait time="2400"]
[endmacro]
; ---- 金のダイス：出目を選ぶ画面。ok=決めたときの行き先 cancel=やめたときの行き先（省略するとやめるボタンなし） ----
[macro name="gold_picker"]
[iscript]
(function () {
  var ok = mp.ok, cancel = mp.cancel, n = 77;
  var $w = $('<div class="aruka_gold"><div class="aruka_gold_card"><h3>出目を選んでね</h3>'
    + '<div class="aruka_gold_row"><span data-to="1">1</span><span data-d="-10">−10</span><span data-d="-1">−1</span><b></b><span data-d="1">＋1</span><span data-d="10">＋10</span><span data-to="100">100</span></div>'
    + '<div class="aruka_gold_tell"></div><div class="aruka_gold_bar"><i><u></u></i></div><div class="aruka_gold_row"><em class="go">この目で振る</em><em class="no">やめる</em></div></div></div>');
  function set(v) { n = Math.max(1, Math.min(100, v)); $w.find("b").text(n); $w.find(".aruka_gold_bar u").css("width", (n - 1) / 99 * 100 + "%");
    var f = TYRANO.kag.stat.f, goal = Math.min(100, f.san + (f.aruka_bonus || 0));
    $w.find(".aruka_gold_tell").text(!cancel ? "どの目でも大成功！" : n <= 5 ? "→ クリティカル！" : n >= 96 ? "→ ファンブル……" : n <= goal ? "→ 成功" : "→ 失敗");
  }
  function go(to) { stop(); $(document).off(".gold"); $w.remove(); $(".aruka_sysbtn").show(); TYRANO.kag.ftag.startTag("jump", { target: to }); }
  // バーと＋−は、指が触れた瞬間に動かす。（本体は画面全体で指の動きを止めているので、ブラウザ標準のバーはスマホで動かない）
  var timer = 0, drag = false, touched = 0;
  function stop() { clearTimeout(timer); drag = false; }
  function at(e) { var o = e.originalEvent || e, p = (o.touches && o.touches[0]) || (o.changedTouches && o.changedTouches[0]) || o, r = $w.find(".aruka_gold_bar i")[0].getBoundingClientRect(); set(Math.round(1 + (p.clientX - r.left) / r.width * 99)); }
  function step(el) { var to = $(el).attr("data-to"); set(to ? parseInt(to) : n + parseInt($(el).attr("data-d"))); }
  $w.on("contextmenu keydown click", function (e) { e.stopPropagation(); });
  $w.on("touchstart mousedown", function (e) {
    e.stopPropagation(); if (e.type == "touchstart") touched = Date.now(); else if (Date.now() - touched < 800 || e.which > 1) return;
    var bar = $(e.target).closest(".aruka_gold_bar")[0], b = $(e.target).closest("span")[0]; if (!bar && !b) return;
    if (e.cancelable !== false) e.preventDefault();
    stop(); if (bar) { drag = true; at(e); return; }
    if (window.aruka_sound_click) window.aruka_sound_click({ target: b }); step(b);
    if ($(b).attr("data-d")) timer = setTimeout(function rep() { step(b); timer = setTimeout(rep, 90); }, 450);   // 押しっぱなしで続けて動く
  });
  $w.on("touchmove", function (e) { if (drag) at(e); });
  $(document).off(".gold").on("mousemove.gold", function (e) { if (drag) at(e); }).on("mouseup.gold touchend.gold touchcancel.gold", stop);
  $w.on("touchend touchcancel", stop);
  aruka_press($w.find(".go"), function () { TYRANO.kag.stat.f.aruka_pick = n; go(ok); });
  if (cancel) aruka_press($w.find(".no"), function () { go(cancel); }); else $w.find(".no").remove();
  $(".aruka_gold").remove(); $(".aruka_sysbtn").hide(); set(n); $(".tyrano_base").append($w);
})();
[endscript]
[endmacro]
; ---- 選んだ数だけラムネが降る（レイヤー1。[end_clear] で消える） ----
[macro name="ramune_rain"]
[layopt layer="1" visible="true"]
[iscript]
(function () {
  if (window.aruka_se) aruka_se("se_rain"); var $L = TYRANO.kag.layer.getLayer("1", "fore"), col = ["#F9C9C2", "#FFF3B8", "#BFE8DC", "#C9E3F8", "#E3D6F5"];
  $L.find(".aruka_ramune").remove();
  for (var i = 0; i < f.aruka_dice; i++) {
    var $r = $('<span class="aruka_ramune"></span>');
    $r.css({ left: (20 + Math.random() * 1190) + "px", top: (250 + Math.random() * 150) + "px", background: col[i % 5], "animation-delay": (Math.random() * 1.6) + "s" });
    $L.append($r);
  }
})();
[endscript]
[wait time="2300"]
[endmacro]
[macro name="end_clear"]
[free layer="1" name="aruka_prop"]
[free layer="1" name="aruka_ramune"]
[free layer="1" name="gold_die"]
[free layer="1" name="gold_card"]
[free layer="1" name="aruka_cats"]
[free layer="1" name="siren_light"]
[free layer="2" name="end_ui"]
[free layer="2" name="dice_ui"]
[layopt layer="message0" visible="true"]
[endmacro]

; ---- ダイスの数字を回すタイマー（f.aruka_rolling が true のあいだ） ----
[iscript]
if (window.aruka_dice_timer) clearInterval(window.aruka_dice_timer);
window.aruka_dice_timer = setInterval(function () {
  if (TYRANO.kag.stat.f.aruka_rolling === true) $(".dice_num").text(String(Math.floor(Math.random() * 100) + 1));
}, 50);
[endscript]
; ---- 左上のSAN値ゲージと、SAN値30以下のときの紫のもや（15以下＝狂気で濃くなる）。90以上は覚醒で金色。タイトルでは f.aruka_hud=false で隠す ----
[iscript]
if (window.aruka_san_timer) clearInterval(window.aruka_san_timer);
window.aruka_san_timer = setInterval(function () {
  var st = TYRANO.kag.stat, san = st.f.san, $b = $(".tyrano_base"), $h = $b.children(".aruka_san");
  if (!$h.length) {
    $b.append('<div class="aruka_mist"></div><div class="aruka_san"><span class="aruka_san_label">SAN</span><span class="aruka_san_bar"><i></i></span><b></b><em></em></div>');
    $h = $b.children(".aruka_san");
  }
  var on = st.f.aruka_hud !== false && san !== undefined && !$(".end_ui").length;
  // SAN値が100を超えたら（チートエンドの999）、画面を突き抜ける長〜いゲージに変える
  var over = on && san > 100, $o = $b.children(".aruka_over");
  if (over && !$o.length) {
    $b.append('<div class="aruka_over"><div class="r1"><u>SAN</u></div><div class="r2"></div><div class="r3"><b>100</b><em>超覚醒</em></div></div>');
    var from = Date.now(), $n = $b.find(".aruka_over b"), cnt = setInterval(function () {
      var p = Math.min(1, (Date.now() - from) / 3000); $n.text(Math.floor(100 + (san - 100) * p)); if (p >= 1) clearInterval(cnt);
    }, 40);
  }
  if (!over) $o.remove();
  // 変わっていないときは何も書き換えない（スマホの負担を減らす）
  var now = [on, over, san].join(); if ($h[0].aruka_now === now) return; $h[0].aruka_now = now;
  $h.toggle(on && !over);
  $b.children(".aruka_mist").toggle(on && san <= 30).toggleClass("deep", san <= 15);
  if (!on) return;
  $h.toggleClass("mad", san <= 30).toggleClass("wake", san >= 90).find("i").css("width", Math.min(100, san) + "%");
  $h.find("b").text(san); $h.find("em").text(san <= 15 ? "狂気" : san <= 30 ? "不安定" : san >= 90 ? "覚醒" : "正気");
}, 150);
[endscript]
; ---- メニューの「エンディング一覧」用 ----
[loadjs storage="aruka_endings.js"]
; ---- 効果音（中身は data/others/aruka_sound.js） ----
[loadjs storage="aruka_smooth.js"][loadjs storage="aruka_sound.js"][loadjs storage="aruka_play.js"][loadjs storage="aruka_code.js"][loadjs storage="aruka_fly.js"][loadjs storage="aruka_angel.js"]

; ---- 場面用のBGM（同じ曲が流れていれば何もしない）----
[macro name="bgm_mad"]
[if exp="TYRANO.kag.stat.current_bgm != 'aruka_mad.ogg' && TYRANO.kag.stat.current_bgm != 'aruka_mad.m4a'"]
[playbgm storage="aruka_mad.ogg" fadein="true" time="600"]
[endif]
[endmacro]
[macro name="bgm_sky"]
[if exp="TYRANO.kag.stat.current_bgm != 'aruka_sky.ogg' && TYRANO.kag.stat.current_bgm != 'aruka_sky.m4a'"]
[playbgm storage="aruka_sky.ogg" fadein="true" time="600"]
[endif]
[endmacro]
[macro name="bgm_after"]
[if exp="TYRANO.kag.stat.current_bgm != 'aruka_after.ogg' && TYRANO.kag.stat.current_bgm != 'aruka_after.m4a'"]
[playbgm storage="aruka_after.ogg" fadein="true" time="600"]
[endif]
[endmacro]
[macro name="bgm_neko"]
[if exp="TYRANO.kag.stat.current_bgm != 'aruka_neko.ogg' && TYRANO.kag.stat.current_bgm != 'aruka_neko.m4a'"]
[playbgm storage="aruka_neko.ogg" fadein="true" time="600"]
[endif]
[endmacro]
[macro name="win_neko"]
[win_talk]
[bgm_neko]
[endmacro]

; ---- END 17：砂漠に着いたら砂漠の曲、家に帰ったらいつもの曲（背景とBGMをまとめて切り替える） ----
[macro name="sabaku_in"]
[playbgm storage="aruka_sabaku.ogg" fadein="true" time="300"]
[bg storage="world.jpg" time="800"]
[endmacro]
[macro name="sabaku_out"]
[bgm_normal]
[bg storage="home.jpg" time="700"]
[endmacro]

; ---- 登場の準備：まだ見えない状態で立たせておく。次の [zanzou mode="in"] で、移動しながら現れる ----
[macro name="chara_ready"]
[iscript]
$("#aruka_ready").remove();
$("head").append('<style id="aruka_ready">.' + mp.name + '.tyrano_chara { visibility: hidden !important; }</style>');
[endscript]
[chara_show name="%name" time="0"]
[endmacro]

; ---- 薬局とセレクトのBGM、薬局からの帰り道 ----
[macro name="bgm_select"]
[playbgm storage="aruka_select.ogg" fadein="true" time="600"]
[endmacro]
[macro name="bgm_pharmacy"]
[playbgm storage="aruka_pharmacy.ogg" fadein="true" time="600"]
[endmacro]
[macro name="win_normal"]
[win_talk]
[bgm_normal]
[endmacro]
[macro name="win_pharmacy"]
[win_talk]
[bgm_pharmacy]
[endmacro]
[macro name="road_in"]
[bgm_normal]
[bg storage="road.jpg" time="500"]
[endmacro]
[macro name="near_in"]
[bgm_pharmacy]
[bg storage="pharmacy_near.jpg" time="800"]
[endmacro]
; 薬局 → 道路 → （このあと家）。go_home はいつもの曲に戻す。go_home_bg は曲をそのままにして、家の背景まで出す
[macro name="go_walk"]
#アルカ
「よし、家に帰ろう！」[p]
[bg storage="road.jpg" time="500"]
[iscript]
$(".aruka.tyrano_chara img").addClass("fx_walk");
[endscript]
#
アルカ移動中・・・[p]
[iscript]
$(".fx_walk").removeClass("fx_walk");
[endscript]
[endmacro]
[macro name="go_home"]
[bgm_normal]
[go_walk]
[endmacro]
[macro name="go_home_bg"]
[go_walk]
[bg storage="home.jpg" time="600"]
[endmacro]

; ---- 天使の救済：SAN値が0になったら、最初の1回だけ「正気喪失」の代わりに助けてくれる。SAN値の説明役 ----
; 動きは data/others/aruka_angel.js。見たかどうかは f.aruka_angel0 に残る（「はじめから」を選ぶと、また出るようになる。セーブデータごとに覚えている）
[macro name="win_check"]
[if exp="f.san <= 0 && f.aruka_angel0 !== true"]
[angel_scene]
[endif]
[win_system]
[endmacro]
[macro name="angel_scene"]
[win_talk]
[eval exp="f.aruka_song = TYRANO.kag.stat.current_bgm"]
[iscript]
aruka_angel("stop");
[endscript]
[wait time="1300"]
#
その瞬間、時間が止まりました。[p]
#アルカ
「えっ……なにこれ、止まってる！？」[p]
[playbgm storage="aruka_angel.ogg" fadein="true" time="800"]
[iscript]
aruka_angel("come");
[endscript]
[wait time="2000"]
#天使
「だいじょうぶ、こわがらないで。わたしは、おつかいの天使です」[p]
「アルカちゃんの心がからっぽになってしまったので、時間を止めて会いに来ました」[p]
[iscript]
aruka_angel("gauge");
[endscript]
「左上を見てください。これがSAN値。アルカちゃんの、心の元気です」[p]
「ダイスは、出た目がSAN値以下なら成功。だから、減るほど成功しにくくなります」[p]
「ダイスに失敗したり、悪いエンドからやり直したりすると、減ってしまいます」[p]
「本当は、0になると『正気喪失』。そこで、おつかいは終わりです」[p]
[iscript]
aruka_angel("gauge_end");
[endscript]
「でも、とても低いときや、とても高いときにしか見えない道もあるんですよ」[p]
「それでは、特別に……えいっ！」[p]
[eval exp="f.aruka_low = f.san; f.san = 100; f.cp_san = 100; f.aruka_angel0 = true"]
[iscript]
aruka_angel("heal");
[endscript]
[wait time="1600"]
#
SAN値が全回復しました！（[emb exp="f.aruka_low"] → [emb exp="f.san"]）[p]
#アルカ
「すごい……！　なんだか、元気が出てきた！」[p]
#天使
「わたしが助けられるのは、1回のおつかいで一度だけです」[p]
「次からは、やり直すたびにSAN値が減っていきます。0になったら、そこでおしまいですよ」[p]
「お父さんに、お薬を届けてあげてくださいね」[p]
[iscript]
aruka_angel("leave");
[endscript]
[wait time="1300"]
[iscript]
aruka_angel("go");
[endscript]
[wait time="700"]
[playbgm storage="&f.aruka_song || 'aruka_normal.ogg'" fadein="true" time="600"]
#
[cm]
[endmacro]

[return]
