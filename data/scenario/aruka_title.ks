; アルカちゃんのおつかい タイトル画面 v5.2
; ティラノスクリプト V6想定 / UTF-8
; first.ks からジャンプしてくる。「はじめから」で aruka.ks の *start へ。

*title
; ---- 日本語／英語の切り替え（英文も data/others/aruka_lang.js に入っている）。最初の画面から使うので、いちばん先に読み込む ----
[loadjs storage="aruka_lang.js"]
; ---- 「タップしてはじめる」：タイトルより先に出して、裏でタイトルを準備する ----
; ブラウザは一度触られるまで音を鳴らせないので、最初に1回だけタップしてもらい、そこで曲を鳴らし始める（見た目は aruka_ui.css の .aruka_tap）
[iscript]
(function () {
  var kag = TYRANO.kag;
  if (kag.tmp.ready_audio || $(".aruka_tap").length) return;
  var $tap = $('<div class="aruka_tap" style="position:absolute;left:0;top:0;width:1280px;height:720px;z-index:999999999;background:#FFF6EA;cursor:pointer"><u style="position:absolute;left:0;right:0;top:340px;text-align:center;text-decoration:none;font-size:26px;color:#9A857D">読み込み中…</u><div style="visibility:hidden"><b>アルカちゃんのおつかい</b><span>タップしてはじめる</span><i>音が出ます</i></div></div>');
  $(".tyrano_base").append($tap);
  // 飾り（CSSとフォント）が読み込めてから文字を見せる
  var t0 = Date.now(), wait = setInterval(function () {
    if ($tap.css("text-align") != "center") return;
    if (document.fonts && document.fonts.check && !document.fonts.check("52px ArukaMaru", "アルカ") && Date.now() - t0 < 6000) return;
    if (!window.aruka_first_ready && Date.now() - t0 < 9000) return;   // 最初の場面の絵も先に読み込んでおく
    clearInterval(wait); $tap.children("u").remove(); $tap.children().css("visibility", "visible");
  }, 50);
  $tap.on("touchend", function (e) { e.preventDefault(); this.click(); });   // iPhone でも1回のタップで始まるように
  document.getElementById("tyrano_base").addEventListener("click", function () {
    clearInterval(wait); $tap.addClass("out"); setTimeout(function () { $tap.remove(); }, 500);
    if (kag.tmp.ready_audio) return;
    kag.readyAudio();
    kag.ftag.startTag("playbgm", { storage: "aruka_title.ogg", fadein: "true", time: "800", stop: "true" });
  }, { capture: true, once: true });
})();
[endscript]
[eval exp="f.aruka_hud = false"]
[cm]
; ---- 見た目の準備（本編と同じCSS・フォント・システム画面）----
[loadcss file="./data/others/aruka_ui.css"]
[loadjs storage="aruka_smooth.js"]
[loadjs storage="aruka_endings.js"][loadjs storage="aruka_sound.js"][loadjs storage="aruka_code.js"][loadjs storage="aruka_fly.js"][loadjs storage="aruka_face.js"][loadjs storage="aruka_config.js"]
[sysview type="menu" storage="./data/others/aruka_menu.html"]
[sysview type="save" storage="./data/others/aruka_save.html"]
[sysview type="load" storage="./data/others/aruka_load.html"]
[sysview type="backlog" storage="./data/others/aruka_backlog.html"]
[deffont face="ArukaMaru"]
[resetfont]
; タイトルではメッセージウィンドウとメニューボタンを出さない
[hidemenubutton]
[clearfix name="aruka_sysbtn"]
[layopt layer="message0" visible="false"]

; ---- セーブ枠を Config.tjs の configSaveSlotNum まで広げる（既存データが少ない枠数のときの対策）----
[iscript]
(function () {
  var kag = TYRANO.kag, n = parseInt(kag.config.configSaveSlotNum) || 10, d = kag.menu.getSaveData();
  if (d.data.length < n) {
    for (var i = d.data.length; i < n; i++) d.data.push({ title: $.lang("not_saved"), current_order_index: 0, save_date: "", img_data: "", stat: {} });
    $.setStorage(kag.config.projectID + "_tyrano_data", d, kag.config.configSave);
  }
})();
[endscript]

; ---- 背景・ロゴ・BGM ----
[bg storage="title_bg.jpg" time="600"]
[layopt layer="1" visible="true"]
; ロゴは aruka_ui.css の .title_logo でふわふわ浮く
[image layer="1" name="title_logo" folder="image" storage="ui/title_logo.png" left="230" top="70" time="800"]
[if exp="TYRANO.kag.tmp.ready_audio && !/^aruka_title/.test(TYRANO.kag.stat.current_bgm || '')"]
[playbgm storage="aruka_title.ogg" fadein="true" time="800"]
[endif]

*refresh
; 一覧で記録をリセットしたあとも、ここから数え直してボタンを出し直す
[free layer="1" name="title_count"]
; ---- 見つけたエンドの数（01〜13がそろうと「後日談」が出る）----
[iscript]
tf.aruka_true = false;
var ends = sf.aruka_ends || {}, base = 0;
if (ends["15"] && !ends["14"]) ends["14"] = 1;   // エンド15は後日談（ただいま）を最後まで見た先にあるので、14も見つけたことにする
for (var i = 1; i <= 13; i++) if (ends[("0" + i).slice(-2)]) base++;
tf.aruka_count = Object.keys(ends).length;
tf.aruka_open = (base >= 13);
[endscript]
[ptext layer="1" name="title_count" x="0" y="678" width="1280" align="center" size="20" bold="bold" face="ArukaMaru" color="0xd9706a" text="&'見つけたエンド　' + tf.aruka_count + ' / 23' + (sf.aruka_gold ? '　　★金のダイス' : '')"]
; ---- 右下のバージョン表示。更新したら、下の text の数字を変える（小さな修正 1.1.1／機能の追加 1.2.0） ----
[ptext layer="1" name="title_count" x="1040" y="680" width="222" align="right" size="18" bold="bold" face="ArukaMaru" color="0xb0766c" text="Ver. 1.9.0"]

*buttons
[if exp="tf.aruka_open"]
[glink color="aruka_true" size="24" width="360" x="460" y="396" text="後日談" target="*true"]
[glink color="aruka_choice" size="24" width="360" x="460" y="466" text="はじめから" target="*start"]
[glink color="aruka_choice" size="24" width="360" x="460" y="536" text="つづきから" target="*load"]
[glink color="aruka_choice" size="24" width="360" x="460" y="606" text="エンディング一覧" target="*list"]
[else]
[glink color="aruka_choice" size="24" width="360" x="460" y="426" text="はじめから" target="*start"]
[glink color="aruka_choice" size="24" width="360" x="460" y="504" text="つづきから" target="*load"]
[glink color="aruka_choice" size="24" width="360" x="460" y="582" text="エンディング一覧" target="*list"]
[endif]
[s]

*true
[eval exp="tf.aruka_true = true"]

*start
[free layer="1" name="title_count"]
[free layer="1" name="title_logo"]
[jump storage="aruka.ks" target="*start"]

*list
; ---- エンディング一覧（中身は data/others/aruka_endings.js） ----
[iscript]
window.aruka_show_endings($(".tyrano_base"), function () {
  TYRANO.kag.ftag.startTag("jump", { storage: "aruka_title.ks", target: "*refresh" });
});
[endscript]
[s]

*load
[showload]
[jump target="*refresh"]
