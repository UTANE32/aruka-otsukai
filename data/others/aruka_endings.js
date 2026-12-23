/* ボタンは必ず aruka_press($(要素), 動作) で作る。
   ・スマホでは、指を離した瞬間に自分で動かす。iPhone は「触れた瞬間に画面が変わると、1回目のタップをクリックにしない」ため、クリックを待つと2回押すことになる
   ・本体の .click() は、スマホだと「グループ全部を押した」ことになるので使わない */
(function () {
var last = { t: 0, x: 0, y: 0 };
/* 連打よけ：すぐ前と同じ場所を続けて叩いたときは押したことにしない（＋−のボタンだけは連打できる） */
function again(e, el) {
  var o = e.originalEvent || e, p = (o.changedTouches && o.changedTouches[0]) || o, now = Date.now(), x = p.clientX || 0, y = p.clientY || 0;
  var near = Math.abs(x - last.x) + Math.abs(y - last.y) < 40, wait = $(el).is(".aruka_reset") ? 600 : $(el).is(".aruka_del") ? 350 : 280;
  if ($(el).is(".aruka_gold_row span")) wait = 0;
  if ($(el).is(".aruka_play span")) wait = 120;
  // 「消す」は、別の枠ならすぐ続けて押せる。同じ枠の「本当に？」だけは、勢いで押さないよう少し間をあける
  if ($(el).is(".aruka_del") && last.el !== el) near = false;
  if (near && now - last.t < wait) return true;
  last = { t: now, x: x, y: y, el: el }; return false;
}
window.aruka_press = function ($b, fn) {
  return $b.on("touchstart", function (e) {
    e.stopPropagation(); var t = e.originalEvent && e.originalEvent.changedTouches && e.originalEvent.changedTouches[0];
    this.aruka_from = t ? [t.clientX, t.clientY] : null;
  }).on("touchend", function (e) {
    e.stopPropagation(); var t = e.originalEvent && e.originalEvent.changedTouches && e.originalEvent.changedTouches[0], a = this.aruka_from;
    if (!t || !a || Math.abs(t.clientX - a[0]) + Math.abs(t.clientY - a[1]) > ($(this).is(".aruka_gold_row em") ? 60 : 24)) return;   // 指がすべったときは押したことにしない
    this.aruka_from = null; if (e.cancelable !== false) e.preventDefault();                  // このあとの（二重の）クリックを止める
    if (again(e, this)) return;
    if (window.aruka_sound_click) window.aruka_sound_click({ target: e.target });
    fn.call(this, e);
  }).on("click", function (e) { e.stopPropagation(); if (!again(e, this)) fn.call(this, e); });
};
})();
// アルカちゃんのおつかい：エンディング一覧と解説
// タイトル（aruka_title.ks）とメニュー（aruka_menu.html）の両方から使う。
// 並び順・タイトル・ヒント・解説・ひとことは、このファイルを書き換える。
// 番号は end_screen の type の末尾2文字と合わせること。
window.aruka_show_endings = function ($parent, onclose) {
$(".aruka_sys_list").remove();
var list = [
  ["01","BAD END 01","やっぱりやーめた","最初のダイスに失敗すると……？"],
  ["02","BAD END 02","父より課金","隣町じゃないほうに行くと……？"],
  ["03","BAD END 03","弟子入り","自転車のダイスに失敗すると……？"],
  ["04","BAD END 04","病院行き","転んだあと、親切に甘えると……？"],
  ["05","BAD END 05","逆ギレ帰宅","3回目のダイスに失敗すると……？"],
  ["06","GOOD END 06","信じる者は救われる","薬局で、甘くてシュワッとするものを買うと……？"],
  ["07","BAD END 07","トイレとお友達","薬局で、お腹によく効くものを買うと……？"],
  ["08","HAPPY END？ 08","パパ、若返る","薬局で、元気がみなぎるものを買うと……？"],
  ["09","BAD END 09","髪は長い友達","薬局で、頭にぬるものを買うと……？"],
  ["10","NORMAL END 10","灯台もと暗し","薬剤師さんの話で、大事なことを思い出すと……？"],
  ["11","BAD END 11","猫の集会","猫の気がすむまで、待ってあげると……？"],
  ["12","BAD END 12","こころ、からっぽ","やり直すたびに、こころ値は減っていく。0になると……？"],
  ["13","？？？ END 13","もふもふのパパ","こころ値30以下で、薬局のお薬を選ぶと……？"],
  ["14","後日談 14","ただいま","01〜13を全部見つけると、タイトルに……？"],
  ["15","CHEAT END 15","ぜんぶ思いのまま","後日談で、降ってきたものを振ると……？"],
  ["16","BAD END 16","布団と一体化","最初のダイスで、大失敗を出すと……？"],
  ["17","BAD END 17","○ルカ共和国","自転車のダイスで、大失敗を出すと……？"],
  ["18","BAD END 18","闇落ちアルカ","3回目のダイスで、大失敗を出すと……？"],
  ["19","BAD END 19","宇宙アルカ","猫と見つめ合って、大失敗を出すと……？"],
  ["20","狂気 END 20","吾輩はアルカである","猫の場面で何度もやり直して、こころ値を15以下にすると……？"],
  ["21","覚醒 END 21","空飛ぶ猫のおつかい便","覚醒（こころ値90以上）で、猫に会うと……？"],
  ["22","狂気 END 22","新商品アルカちゃん","お薬選びで何度もやり直して、こころ値を15以下にすると……？"],
  ["23","覚醒 END 23","天才薬剤師アルカ","覚醒（こころ値90以上）で、お薬を選ぶと……？"]
];
// 解説：番号: [背景画像, 解説, [話す人, ひとこと], ...]
var info = {
  "01": ["home", "最初のやる気判定で力尽きた結末。玄関までの距離は、体感で100kmあったという。", ["アルカ", "だって寒かったんだもん"], ["お父さん", "その、なんだ……最近、朝は冷えるからな"]],
  "02": ["conbini", "お薬代は、一瞬でガチャに消えた。結果は爆死だったらしい。", ["アルカ", "あと1回で出る気がしたの！"], ["お父さん", "その、なんだ……お小遣いは、足りてるのか"]],
  "03": ["road", "よけたつもりが、残像だった。おばあさんの正体は、いまだ謎に包まれている。", ["アルカ", "師匠！　今日の修行はなんですか！"], ["お父さん", "まあ、あれだ……打ち込めるものがあるのは、いいことだ"]],
  "04": ["ambulance", "親切なカップルのおかげで、お父さんより先に病院へ。たんこぶひとつで済んだ。", ["アルカ", "病院のプリン、おいしかった！"], ["お父さん", "その……頭は、もう痛くないのか……そうか"]],
  "05": ["road", "痛みと寒さが、やる気を上回った瞬間。自転車は悪くない。", ["アルカ", "道が！　道が悪いの！"], ["お父さん", "ひざ、見せてみろ……絆創膏、ここに置いとくぞ"]],
  "06": ["home", "信じる力が病に勝った奇跡。よい子はまねせず、ちゃんとお薬を飲もう。", ["アルカ", "私って天才かも！"], ["お父さん", "まあ、なんだ……うまかったぞ、あのラムネ"]],
  "07": ["toilet", "たしかに、とてもよく効いた。効く場所が違っただけである。", ["アルカ", "元気になるって書いてあったのに"], ["お父さん", "その、なんだ……紙は……紙は、あるか"]],
  "08": ["home", "栄養が行き渡りすぎて、時間まで巻き戻った。会社の人には、まだ気づかれていない。", ["アルカ", "だから、どちら様？"], ["お父さん", "最近、その……若い子には、何が流行ってるんだ"]],
  "09": ["home", "伸びた髪は、最終的に3メートルに達した。病気は治っていない。", ["アルカ", "三つ編みにしていい？"], ["お父さん", "なんだ、その……父さんの髪、変じゃないか"]],
  "10": ["pharmacy_near", "お薬屋さんは、ずっと隣にあった。大切なものは、案外すぐ近くにある。", ["アルカ", "最初に言ってよー！"], ["お父さん", "まあ……近くにいると、言いそびれることもあるよな"]],
  "11": ["road", "集会は朝まで続いた。議題は「きょうの寝る場所」だったという。", ["アルカ", "にゃーん！（たのしかった！）"], ["お父さん", "その、なんだ……最近、猫、好きなのか"]],
  "12": ["road", "何度も時間を巻き戻した代償。おつかいとは、かくも深いものなのか。", ["アルカ", "おつかい……いあ……おつかい……"], ["お父さん", "なにかあったなら、その……父さんに言いなさい"]],
  "13": ["home", "見えてはいけない瓶の中身は、もふもふだった。病気は治っている。", ["アルカ", "もう、このままでよくない？"], ["お父さん", "その、なんだ…………ワン"]],
  "14": ["home", "たくさん迷った子だけがたどり着ける、いちばん近くて、いちばん遠いおつかい。", ["アルカ", "ただいま、パパ！"], ["お父さん", "……おかえり　その、なんだ……飯、できてるぞ"]],
  "15": ["home", "出目も、ラムネも、こころ値も思いのまま。ゲージは画面に入りきらなかった。", ["アルカ", "仕様だよ！"], ["お父さん", "その、なんだ……ほどほどにな"]],
  "16": ["home", "大失敗の果てに、布団と融合。専門家は「冬にはよくあること」と語る。", ["アルカ", "すやぁ……"], ["お父さん", "最近、その……よく眠れてるのか……そうか、布団か"]],
  "17": ["world", "よけることを極めた者だけが、たどり着く国。おみやげは、砂。", ["アルカ", "ラクダって、まつ毛長いんだよ！"], ["お父さん", "その、なんだ……向こうの水は、合ったか"]],
  "18": ["maou", "砕けた心から生まれた魔王。弱点は、パパに名前を呼ばれること。", ["アルカ", "ククク……晩ごはんはハンバーグがよいぞ"], ["お父さん", "最近、その……学校で、なにかあったのか"]],
  "19": ["space", "真理に近づきすぎた者の末路。得られた答えは「にゃるほど」だった。", ["アルカ", "パパって、宇宙なんだよ"], ["お父さん", "宇宙か……父さんも若いころは、よく星を見たもんだ"]],
  "20": ["home", "体は猫、心はアルカ。そして体はアルカ、心は猫。だれも困っていない。", ["アルカ", "にゃーん"], ["お父さん", "なんだ、その……最近、魚、よく食べるな"]],
  "21": ["sky", "覚醒したアルカの才能と、猫のがんばりが生んだ空の便。配達料は煮干し3本。", ["アルカ", "次は、お月さままで！"], ["お父さん", "その……空は、寒くなかったか　上着、持っていけよ"]],
  "22": ["pharmacy", "用法は、一日三回だっこ。副作用は、笑顔になること。", ["アルカ", "本日のおすすめでーす！"], ["お父さん", "その、なんだ……父さんは、値段なんか見てないからな"]],
  "23": ["pharmacy", "覚醒した頭脳が生んだ奇跡の薬。レシピは、本人が忘れたため失われた。", ["アルカ", "なんかこう、シャッてやってギュッてしたの"], ["お父さん", "おまえが、その……元気なら、父さんはそれでいいんだ"]]
};
function detail(e) {
  var x = info[e[0]];
  var $d = $('<div class="aruka_detail"><div class="aruka_detail_card"><div class="aruka_sys_close">×</div><div class="pic"></div><div class="body"><small></small><h3></h3><p></p></div><div class="talk"></div></div></div>');
  $d.find(".pic").css("background-image", "url(./data/bgimage/" + x[0] + ".jpg)");
  $d.find("small").text(e[1]); $d.find("h3").text(e[2]); $d.find("p").text(x[1]);
  for (var k = 2; k < x.length; k++) $d.find(".talk").append($('<div class="line"></div>').toggleClass("papa", x[k][0] == "お父さん").append($("<em></em>").text(x[k][0]), $("<span></span>").text("「" + x[k][1] + "」")));
  aruka_press($d, function (ev) { ev.stopPropagation(); if ($(ev.target).is(".aruka_detail, .aruka_sys_close")) $d.remove(); });
  $w.append($d);
}
var ends = TYRANO.kag.variable.sf.aruka_ends || {};
var $w = $('<div class="aruka_sys aruka_sys_list"><img class="aruka_sys_bg" src="./data/image/ui/system_bg.png">'
  + '<div class="aruka_sys_title">ENDING</div><div class="aruka_sys_sub">見つけたエンドを押すと、解説が読めるよ</div>'
  + '<div class="aruka_sys_close">×</div><div class="aruka_ends"></div></div>');
$.each(list, function (i, e) {
  var got = !!ends[e[0]], $c = $('<div class="aruka_end"></div>').toggleClass("got", got);
  $c.append($('<span class="aruka_slot_no"></span>').text(e[0]));
  var $t = $('<span class="aruka_end_text"></span>').appendTo($c);
  if (got) { $t.append($("<small></small>").text(e[1]), $("<b></b>").text(e[2])); aruka_press($c, function (ev) { detail(e); }); }
  else {
    $t.append($("<b></b>").text("？？？"));
    aruka_press($('<span class="aruka_hint">ヒント</span>').appendTo($c), function (ev) {
      ev.stopPropagation(); $c.addClass("hinted"); // 改行は「、」の後だけで起きるように、区切りごとに分けて入れる
      var $i = $("<i></i>"); $.each((window.aruka_lang ? aruka_lang.tr(e[3]) : e[3]).match(/[^、。]+[、。]?/g), function (k, w) { $i.append($('<span style="display:inline-block"></span>').text(w)); });
      $t.empty().append($i); $(this).remove();
    });
  }
  $w.find(".aruka_ends").append($c);
});
aruka_press($w.children(".aruka_sys_close"), function (ev) { ev.stopPropagation(); $w.remove(); if (onclose) onclose(); });
// 記録のリセット：見つけたエンドと金のダイスを消す（＝タイトルの「後日談」も消える）。セーブデータは消さない
aruka_press($('<div class="aruka_reset">記録をリセット</div>').appendTo($w), function (ev) {
  ev.stopPropagation();
  var $b = $(this);
  if (!$b.hasClass("sure")) {
    $b.addClass("sure").text("本当に消す？ 元に戻せません");
    setTimeout(function () { $b.removeClass("sure").text("記録をリセット"); }, 5000);
    return;
  }
  var kag = TYRANO.kag;
  kag.variable.sf.aruka_ends = {}; kag.variable.sf.aruka_gold = false; kag.saveSystemVariable();
  window.aruka_show_endings($parent, onclose);
});
// 一覧の外側や余白のクリックが、後ろの画面に届かないようにする
aruka_press($w, function () {});
$parent.append($w);
};

/* 投げ銭のお願い：itch.io版だけ（ZIPの index.html にある window.aruka_itch が目印）。エンド14の画面の下に、小さく出す */
if (window.aruka_itch && !window.aruka_tip) window.aruka_tip = setInterval(function () {
  var $t = $("p.end_ui").filter(function () { return /^(後日談|EPILOGUE) 14$/.test($(this).text().replace(/\u00a0/g, " ")); });
  if (!$t.length || $(".aruka_tip").length) return;
  $('<div class="end_ui aruka_tip"></div>').text("遊んでくれてありがとう！　気に入ったら、アルカちゃんのラムネ代をどうぞ").appendTo($t.first().parent());
}, 150);
