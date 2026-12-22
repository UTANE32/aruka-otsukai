; アルカちゃんのおつかい タイトル画面 v5.2
; ティラノスクリプト V6想定 / UTF-8
; first.ks からジャンプしてくる。「はじめから」で aruka.ks の *start へ。

*title
[eval exp="f.aruka_hud = false"]
[cm]
; ---- 見た目の準備（本編と同じCSS・フォント・システム画面）----
[loadcss file="./data/others/aruka_ui.css"]
[loadjs storage="aruka_endings.js"][loadjs storage="aruka_sound.js"]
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
; ブラウザはクリックされるまで音を鳴らせず、[playbgm] がそこで止まる。
; まだ鳴らせないときは止まらずに先へ進み、最初のクリックで曲を鳴らし始める
[iscript]
(function () {
  var kag = TYRANO.kag;
  if (kag.tmp.ready_audio) return;
  // タイトルが出た瞬間から曲を流すため、最初に1回だけタップしてもらう（見た目は aruka_ui.css の .aruka_tap）
  var $tap = $('<div class="aruka_tap"><b>アルカちゃんのおつかい</b><span>タップしてはじめる</span><i>音が出ます</i></div>');
  $(".tyrano_base").append($tap);
  $tap.on("click", function () { $tap.addClass("out"); setTimeout(function () { $tap.remove(); }, 500); });
  document.getElementById("tyrano_base").addEventListener("click", function () {
    if (kag.tmp.ready_audio) return;
    kag.readyAudio();
    kag.ftag.startTag("playbgm", { storage: "aruka_title.ogg", fadein: "true", time: "800", stop: "true" });
  }, { capture: true, once: true });
})();
[endscript]
[if exp="TYRANO.kag.tmp.ready_audio && TYRANO.kag.stat.current_bgm != 'aruka_title.ogg'"]
[playbgm storage="aruka_title.ogg" fadein="true" time="800"]
[endif]

*refresh
; 一覧で記録をリセットしたあとも、ここから数え直してボタンを出し直す
[free layer="1" name="title_count"]
; ---- 見つけたエンドの数（01〜13がそろうと「後日談」が出る）----
[iscript]
tf.aruka_true = false;
var ends = sf.aruka_ends || {}, base = 0;
for (var i = 1; i <= 13; i++) if (ends[("0" + i).slice(-2)]) base++;
tf.aruka_count = Object.keys(ends).length;
tf.aruka_open = (base >= 13);
[endscript]
[ptext layer="1" name="title_count" x="0" y="678" width="1280" align="center" size="20" bold="bold" face="ArukaMaru" color="0xd9706a" text="&'見つけたエンド　' + tf.aruka_count + ' / 23' + (sf.aruka_gold ? '　　★金のサイコロ' : '')"]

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
[free layer="1" name="title_logo" time="300"]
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
[jump target="*buttons"]
