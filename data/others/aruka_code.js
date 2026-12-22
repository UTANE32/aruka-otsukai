/* アルカちゃんのおつかい セーブコード v1.0
   ほかのブラウザやスマホに、記録とセーブを引きつぐための短いコード。
   入っているもの：見つけたエンド・金のサイコロ・各セーブの「直前の選択肢かダイスの場所」とSAN値など・日時
   数字だけを詰めているので、他人からもらったコードを入れても、プログラムが動く心配はない
   POINTS の順番は変えないこと（前に作ったコードが読めなくなる）。場所を増やすときは最後に足す */
(function () {
  if (window.aruka_code) return;
  var ABC = "0123456789ABCDEFGHJKMNPQRSTVWXYZ", BASE = Date.UTC(2026, 0, 1), ENDS = 23;
  var POINTS = [
    ["*start", "はじまり", "home"], ["*dice01", "ダイス1：やる気判定", "home"], ["*select01", "選択：どこに行く？", "home_front"],
    ["*dice02", "ダイス2：回避判定", "road"], ["*select02", "選択：救急車に乗る？", "road"], ["*dice03", "ダイス3：精神力判定", "road"],
    ["*select04", "選択：猫が道をふさいでいる！", "road"], ["*dice04", "ダイス4：SANチェック", "road"], ["*select05", "選択：どこでお薬を買う？", "pharmacy"],
    ["*select03", "選択：どのお薬を買う？", "pharmacy"], ["*after", "後日談", "home"]];
  var kag = function () { return TYRANO.kag; }, sf = function () { return TYRANO.kag.variable.sf; };
  function find(l) { for (var i = 0; i < POINTS.length; i++) if (POINTS[i][0] == l) return i; return 0; }

  // ---- 数字をビットに詰める ----
  function Out() { this.b = ""; }
  Out.prototype.put = function (v, n) { v = Math.max(0, Math.min(Math.pow(2, n) - 1, Math.floor(v) || 0)); this.b += ("0".repeat(n) + v.toString(2)).slice(-n); return this; };
  function In(b) { this.b = b; this.i = 0; }
  In.prototype.get = function (n) { if (this.i + n > this.b.length) throw 1; var v = parseInt(this.b.substr(this.i, n), 2); this.i += n; return v; };
  function sum(b) { var h = 7; for (var i = 0; i < b.length; i++) h = (h * 33 + (b[i] == "1" ? 2 : 1)) % 1021; return h; }

  // セーブ1つから、引きつぐ内容だけを取り出す
  function pick(d) {
    if (!d || !d.save_date) return null;
    if (d.aruka) return d.aruka;
    var st = d.stat || {}, f = st.f || {}, after = st.current_scenario == "aruka_after.ks", p = after ? find("*after") : find(f.cp_label);
    var m = /(\d+)\/(\d+)\/(\d+)\D+(\d+)\D+(\d+)/.exec(d.save_date) || [0, 2026, 1, 1, 0, 0];
    return { p: p, san: p && !after ? Math.min(100, f.cp_san || 0) : 60, b: !!f.cp_bonus, g: f.cp_guard === true, t: Math.max(0, Math.floor((Date.UTC(m[1], m[2] - 1, m[3], m[4], m[5]) - BASE) / 60000)) };
  }
  function entry(a) {
    var t = new Date(BASE + a.t * 60000), z = function (n) { return ("0" + n).slice(-2); }, q = POINTS[a.p];
    return { title: q[1] + (a.p && q[0] != "*after" ? "（SAN値 " + a.san + "）" : ""), current_order_index: 0, stat: {}, aruka: a, img_data: "./data/bgimage/" + q[2] + ".jpg",
      save_date: t.getUTCFullYear() + "/" + (t.getUTCMonth() + 1) + "/" + t.getUTCDate() + "　" + z(t.getUTCHours()) + "：" + z(t.getUTCMinutes()) + "：00" };
  }
  function make() {
    var o = new Out(), ends = sf().aruka_ends || {}, list = [], d = kag().menu.getSaveData().data;
    for (var i = 0; i < d.length && i < 32; i++) { var a = pick(d[i]); if (a) list.push([i, a]); }
    o.put(1, 4).put(sf().aruka_gold ? 1 : 0, 1);
    for (i = 1; i <= ENDS; i++) o.put(ends[("0" + i).slice(-2)] ? 1 : 0, 1);
    o.put(list.length, 5);
    list.forEach(function (x) { var a = x[1]; o.put(x[0], 5).put(a.p, 4).put(a.san, 7).put(a.b ? 1 : 0, 1).put(a.g ? 1 : 0, 1).put(a.t, 23); });
    while ((o.b.length + 10) % 5) o.b += "0";
    var b = o.b + new Out().put(sum(o.b), 10).b, s = "";
    for (i = 0; i < b.length; i += 5) s += ABC[parseInt(b.substr(i, 5), 2)];
    return { code: s.match(/.{1,4}/g).join("-"), saves: list.length, ends: Object.keys(ends).length };
  }
  function read(text) {
    var s = String(text).normalize("NFKC").toUpperCase().replace(/O/g, "0").replace(/[IL]/g, "1").replace(/[^0-9A-Z]/g, ""), b = "";
    if (s.length < 9 || s.length > 400) throw 1;
    for (var i = 0; i < s.length; i++) { var k = ABC.indexOf(s[i]); if (k < 0) throw 1; b += ("0000" + k.toString(2)).slice(-5); }
    var body = b.slice(0, -10); if (sum(body) != parseInt(b.slice(-10), 2)) throw 1;
    var r = new In(body), out = { ends: [], saves: [] }; if (r.get(4) != 1) throw 2;
    out.gold = r.get(1) == 1;
    for (i = 1; i <= ENDS; i++) if (r.get(1)) out.ends.push(("0" + i).slice(-2));
    for (var n = r.get(5); n > 0; n--) {
      var no = r.get(5), a = { p: r.get(4), san: r.get(7), b: r.get(1) == 1, g: r.get(1) == 1, t: r.get(23) };
      if (!POINTS[a.p] || a.san > 100) throw 1;
      if (a.p && a.san < 1) a.san = 1;
      out.saves.push([no, a]);
    }
    return out;
  }
  // 読み込む：今ある記録は消さずに足す。同じ番号が使われていたら、空いているところに入れる
  function apply(c) {
    var k = kag(), v = sf(), d = k.menu.getSaveData(), res = { ends: 0, saves: 0, full: 0 };
    if (!v.aruka_ends) v.aruka_ends = {};
    c.ends.forEach(function (e) { if (!v.aruka_ends[e]) { v.aruka_ends[e] = 1; res.ends++; } });
    if (c.gold) v.aruka_gold = true;
    var key = function (a) { return a ? [a.p, a.san, a.t].join() : ""; }, have = d.data.map(function (x) { return key(pick(x)); });
    c.saves.forEach(function (x) {
      if (have.indexOf(key(x[1])) >= 0) return;                               // 同じセーブがもうある
      var n = d.data[x[0]] && !d.data[x[0]].save_date ? x[0] : -1;
      for (var i = 0; n < 0 && i < d.data.length; i++) if (!d.data[i].save_date) n = i;
      if (n < 0) { res.full++; return; }
      d.data[n] = entry(x[1]); have[n] = key(x[1]); res.saves++;
    });
    $.setStorage(k.config.projectID + "_tyrano_data", d, k.config.configSave); k.saveSystemVariable();
    return res;
  }

  // ---- コードから作ったセーブをロードしたとき：その選択肢の場面を組み立て直す（data/scenario/aruka_code.ks） ----
  var menu = kag().menu, load0 = menu.loadGame;
  menu.loadGame = function (num) {
    var d = this.getSaveData().data[num];
    if (!d || !d.aruka) return load0.apply(this, arguments);
    var k = kag(), q = POINTS[d.aruka.p];
    k.variable.tf.aruka_go = { label: q[0], san: d.aruka.san, bonus: d.aruka.b ? 20 : 0, guard: d.aruka.g };
    k.variable.tf.aruka_true = q[0] == "*after";
    k.stat.f.aruka_rolling = false; k.stat.is_skip = false; k.stat.is_nowait = false;
    $(".title_logo, .title_count").remove();
    setTimeout(function () { k.ftag.startTag("jump", { storage: "aruka.ks", target: "*start" }); }, 30);
  };
  // 読み込んだあとに一覧を作り直すため、閉じたときの動作を覚えておく
  var last = {};
  ["displaySave", "displayLoad"].forEach(function (n) { var f0 = menu[n]; menu[n] = function (cb) { last[n] = cb; return f0.apply(this, arguments); }; });

  // ---- 画面 ----
  function open($parent, from) {
    $(".aruka_sys_code").remove();
    var c = make(), $w = $('<div class="aruka_sys aruka_sys_list aruka_sys_code"><img class="aruka_sys_bg" src="./data/image/ui/system_bg.png">'
      + '<div class="aruka_sys_title">CODE</div><div class="aruka_sys_sub">ほかのブラウザやスマホに、記録とセーブを引きつげるよ</div><div class="aruka_sys_close">×</div>'
      + '<div class="aruka_code_box a"><h4>1. いまのデータのコード</h4><p></p><div class="aruka_code_text"></div><span class="aruka_code_go copy">コピーする</span></div>'
      + '<div class="aruka_code_box b"><h4>2. コードを入れる</h4><p>前のブラウザで作ったコードを貼り付けてね。いまのデータは消えません</p><textarea rows="3" spellcheck="false" autocomplete="off" autocapitalize="characters" placeholder="ここにコードを貼り付け"></textarea><span class="aruka_code_go paste">貼り付け</span><span class="aruka_code_go read">引きつぐ</span></div>'
      + '<div class="aruka_code_msg"></div></div>');
    function show() { c = make(); $w.find(".a p").text("見つけたエンド " + c.ends + " / 23　　セーブ " + c.saves + "個"); $w.find(".aruka_code_text").text(c.code).toggleClass("long", c.code.length > 110); }
    show();
    var $t = $w.find("textarea"), done = false;
    function say(s, ng) { $w.find(".aruka_code_msg").text(s).toggleClass("ng", !!ng); }
    // 文字の入力が、ゲームのキー操作やタップに取られないようにする
    $w.on("touchstart touchend touchmove mousedown mouseup click keydown keyup keypress wheel contextmenu", function (e) { e.stopPropagation(); });
    aruka_press($w.find(".aruka_sys_close"), function () { $w.remove(); if (done) { kag().layer.getMenuLayer().empty(); menu[from](last[from]); } });
    aruka_press($w.find(".copy"), function () {
      var ok = function () { say("コピーしました！　メモや自分あてのメッセージに貼り付けて、引きつぎ先に送ってね"); };
      var old = function () {
        var ta = document.createElement("textarea"); ta.value = c.code; ta.style.cssText = "position:fixed;left:0;top:0;opacity:0;font-size:16px"; document.body.appendChild(ta); ta.focus(); ta.setSelectionRange(0, 9999);
        var r = false; try { r = document.execCommand("copy"); } catch (e) {} ta.remove(); if (r) ok(); else say("コピーできませんでした。コードを長押しして選んでね", true);
      };
      if (navigator.clipboard && navigator.clipboard.writeText) navigator.clipboard.writeText(c.code).then(ok, old); else old();
    });
    if (!(navigator.clipboard && navigator.clipboard.readText)) $w.find(".paste").remove();
    aruka_press($w.find(".paste"), function () { navigator.clipboard.readText().then(function (s) { $t.val(s); say(s ? "貼り付けました。「引きつぐ」を押してね" : "コピーされているものがありません", !s); }, function () { $t.focus(); say("入力らんを長押しして、貼り付けてね", true); }); });
    aruka_press($w.find(".read"), function () {
      $t.blur(); var r;
      if (!$.trim($t.val())) return say("コードを入れてね", true);
      try { r = apply(read($t.val())); } catch (e) { return say("コードが正しくないみたい。文字がぬけていないか、確かめてね", true); }
      done = true; $t.val(""); show();
      say(r.ends || r.saves ? "引きつぎました！　エンド " + r.ends + "個、セーブ " + r.saves + "個を追加" + (r.full ? "（空きがなく、" + r.full + "個は入りませんでした）" : "") : r.full ? "セーブの空きがありません。いらないものを消してから、もう一度入れてね" : "このコードの内容は、もう全部入っています", !(r.ends || r.saves));
    });
    $parent.append($w);
  }
  window.aruka_code = { make: make, read: read, apply: apply, open: open };
})();
