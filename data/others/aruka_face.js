/* アルカちゃんのおつかい 表情の切り替え v1.0
   台本に命令を書き足さずに、出ているセリフを見て顔の絵を変える。だから前のセーブデータもそのまま使える。
   ・絵を描きかえる：data/fgimage/chara/aruka/ と papa/ の、同じ名前の .png を上書きする
   ・表情を付ける場面を足す：下の FACES の同じ顔の行に「|セリフの一部」を書き足す（日本語で書けば、英語版でも同じ顔になる）
   ・そのキャラのセリフが下の表にないときは「ふつう」の顔。地の文や、ほかの人のセリフでは変えない */
(function () {
  if (window.aruka_face_on) return; window.aruka_face_on = true;
  var FACES = {
    aruka: {
      name: /^(アルカ|魔王アルカ|Aruka|Dark Lord Aruka)$/,
      list: [
        ["dizzy", /おつかい……おつかい|おつかいって、なぁに|いあ！　いあ！|この瓶が、私を呼んでる|お薬になればいいんだ|^ぷつん/],
        ["dark", /ククク|われは魔王アルカ|まずは手始めに/],
        ["surprise", /パパ、大丈夫！？|どっひゃあ|弟子にしてください|ね、猫だ|増えてる！？|なにこれ、止まってる|「……えっ」|も、戻りますっ|近っっっ|どちら様|でっっっかい|止まらなーーー|ここ、どこ|いちまんにせんキロ|この猫、飛べる|「……あれ？」|なにこれ！|ほんとに|なっっっ/],
        ["grumpy", /今日は寒いし|ムカついてきた|知らん！！|なんか、普通だね|遠いし、転ぶし|今日は課金しない|ズルじゃん/],
        ["sad", /大横転|膝を擦りむいて|いったたぁ|「うう……」|お願いします……頭が|何しに出かけた|あ、あの……パパのお薬|大丈夫っす|痛いし……寒いし|にゃ、にゃーん|最初からここに来れば|ぐすん|いっぱい失敗した|つらそうなんです|いっぱい迷ったよ/],
        ["smile", /「すごい……！　なんだか|頑張るよ！|まずは外に出よう|課金しないと|隣町まで行っちゃおー|意外と乗れるもんだ|もしかして天才|よーしよしよし|ばいばーい|どくまで待とー|やっと着いたぁ|ラムネ売ってる|ここで買う！|お薬買ってきた|私って天才かも|飲んだら元気になるよ|元気出してね|効きそうなの買って|サラサラ|もふもふだぁ|いい人だ|よかったぁ|入れ替わってみない|あんなに小さい|お買い上げ|できたーっ|えへへ|ちゃんと知ってる|すぐ帰ってくる|うちの、すぐ隣|それは残像です|ラムネもひとつ|すっごく長かった|まっすぐ帰って|プラシーボ効果だよ|ただいま|これで十分|一回だけ|仕様だよ|なんの目にしよ/]
      ]
    },
    papa: {
      name: /^(お父さん|Dad)$/,
      list: [
        ["sick", /流行病にかかってしまいました|ゴホッ、ゴホッ|不穏な音|「……ッ！！」|ちょっと……失礼するぞ/],
        ["happy", /効いてきたぞ|ごく普通に治りました|普通が、いちばん|飲んだ途端に元気に|病気が治ってしまった|力がみなぎって|ひとくちで元気に|世紀の大発明|見ただけで元気に|すっかり元気に|えらかったな|元気が出る味|「おかえり、アルカ」/]
      ]
    }
  };
  var keep = [], last = "", DIR = "./data/fgimage/chara/";
  $.each(FACES, function (who, f) { $.each(f.list, function (i, r) { var im = new Image(); im.src = DIR + who + "/" + r[0] + ".png"; keep.push(im); }); });   // 切り替えでちらつかないように、先に読み込む
  function set(who, face) {
    $(".layer_fore ." + who + " .chara_img").each(function () {
      var s = this.getAttribute("src") || "", m = /^(.*\/chara\/(\w+)\/)(\w+)\.png$/.exec(s);
      if (!m || m[2] != who || m[3] == face) return;
      if (m[3] != "normal" && !FACES[who].list.some(function (r) { return r[0] == m[3]; })) return;   // 若返り・長髪・ポメラニアンのお父さんは、そのまま
      this.setAttribute("src", m[1] + face + ".png");
    });
  }
  setInterval(function () {
    if (!window.TYRANO || !TYRANO.kag || !TYRANO.kag.stat) return;
    var t = $(".message0_fore .message_inner").text(); if (window.aruka_src) t = aruka_src(t);
    t = t.replace(/^\s+/, ""); if (!t) { last = ""; return; }
    var name = $(".chara_name_area").first().text(), id = name + "\n" + t + "\n" + $(".layer_fore .chara_img").length;
    if (id === last) return; last = id;
    $.each(FACES, function (who, f) {
      for (var i = 0; i < f.list.length; i++) if (f.list[i][1].test(t)) return set(who, f.list[i][0]), undefined;
      if (f.name.test(name)) set(who, "normal");
    });
  }, 40);
})();
