; アルカちゃんのおつかい v7.1（世界一周エンドの場面を追加）
; ティラノスクリプト V6想定 / UTF-8
; 既存プロジェクトのメッセージレイヤ初期設定後にジャンプする
; 本作品はフィクションです。実際の医療行為・薬の効果とは異なります。
;
; ■ 必要素材（ファイル名は仮。差し替える場合は下の定義とbgタグを変更）
; data/bgimage/
;   home.jpg        自宅
;   home_front.jpg  自宅前
;   conbini.jpg     コンビニ
;   road.jpg        道路
;   pharmacy.jpg    お薬屋さん
; data/fgimage/chara/
;   aruka/normal.png    アルカ
;   papa/normal.png     お父さん
;   papa/young.png      お父さん（若返り差分）
;   papa/longhair.png   お父さん（長髪差分）
;   obaasan/normal.png  おばあさん
;   couple/normal.png   通りすがりのカップル
;
; ■ リトライの仕組み
; 選択肢・ダイスの直前に「チェックポイント」ラベル（*dice01 など）を置く。
; 通過時に f.cp_label（戻り先）と f.cp_san（その時点のSAN値）を記録。
; エンディングの「直前の選択肢からやり直す」→ *retry でSAN値を戻してジャンプ。
; f.retrying が true のときだけ、チェックポイント側で背景・立ち絵を復元する。

*start
; ---- メッセージウィンドウ：画面下部、フレーム画像 data/image/ui/message_window.png（1280x720想定）----
[position layer="message0" page="fore" frame="ui/message_window.png" opacity="255" left="40" top="430" width="1200" height="275" marginl="48" margint="68" marginr="56" marginb="16"]
; ボタンのデザインとフォント（data/others/aruka_ui.css）
[loadcss file="./data/others/aruka_ui.css"]
; ---- 右上のメニューボタン：ピンクの三本線アイコン（標準の右下メニューボタンは隠す）----
; 押すとティラノ本体のメニューを開く（見た目は下の sysview で差し替え）
[hidemenubutton]
; ---- システム画面の見た目を差し替え（data/others/aruka_*.html）----
[sysview type="menu" storage="./data/others/aruka_menu.html"]
[sysview type="save" storage="./data/others/aruka_save.html"]
[sysview type="load" storage="./data/others/aruka_load.html"]
[sysview type="backlog" storage="./data/others/aruka_backlog.html"]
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
[clearfix name="aruka_sysbtn"]
[button fix="true" name="aruka_sysbtn" role="menu" graphic="ui/btn_menu.png" enterimg="ui/btn_menu_hover.png" x="1196" y="14"]
[layopt layer="message0" visible="true"]
; 名前欄（帯の左上）。リスタート時に重複しないよう一度消してから作る
[free name="chara_name_area" layer="message0"]
[ptext name="chara_name_area" layer="message0" color="0xffffff" size="26" bold="bold" face="ArukaMaru" x="64" y="436" width="320" align="center"]
[chara_config ptext="chara_name_area"]
; ---- マクロ定義は aruka_macro.ks（ロード時は make.ks からも読み込む）----
[call storage="aruka_macro.ks"]

[deffont size="28" color="0x4a3b36" face="ArukaMaru"]
[resetfont]
[end_clear]
[cm]
; 背景を最初に表示（この後で止まっても真っ暗にならないように）
[bg storage="home.jpg" time="0"]
[bgm_normal]
; 前回プレイの立ち絵・リトライ情報をリセット
[chara_hide_all time="0"]
; ---- キャラ定義（どこから飛んできても必ず通るよう*startの中に置く）----
[chara_new name="aruka"   storage="chara/aruka/normal.png"   jname="アルカ" height="680"]
[chara_new name="papa"    storage="chara/papa/normal.png"    jname="お父さん" height="680"]
[chara_face name="papa" face="young"    storage="chara/papa/young.png"]
[chara_face name="papa" face="longhair" storage="chara/papa/longhair.png"]
[chara_face name="papa" face="pome" storage="chara/papa/pome.png"]
[chara_new name="obaasan" storage="chara/obaasan/normal.png" jname="おばあさん" height="680"]
[chara_new name="couple"  storage="chara/couple/normal.png"  jname="通りすがりのカップル" height="680"]
[chara_new name="neko" storage="chara/neko/normal.png" jname="猫"]
[chara_new name="neko2" storage="chara/neko/second.png" jname="猫"]
[chara_new name="yakuzaishi" storage="chara/yakuzaishi/normal.png" jname="薬剤師" height="680"]
; タイトルで「後日談」を選んだときは、準備だけ済ませて後日談へ
[jump storage="&tf.aruka_go?'aruka_code.ks':'aruka_after.ks'" target="&tf.aruka_go?'*resume':'*true'" cond="tf.aruka_true == true || !!tf.aruka_go"]
[eval exp="f.retrying = false"]
[eval exp="f.cp_label = '*start'"]
[eval exp="f.cp_san = 60"]
; SCENE 01｜お父さんのために
[chara_show name="aruka"]
[chara_show name="papa" face="default"]
[eval exp="f.san = 60; f.aruka_angel0 = false; f.aruka_cost = 0"]
[eval exp="f.aruka_hud = true; f.aruka_bonus = 0; f.aruka_guard = false; f.aruka_pick = 0"]
[eval exp="f.aruka_dice = 0"]
#
学生のアルカちゃんは、元気でちょっぴりやる気のない女の子です。[p]
なんと今日、大好きなお父さんが流行病にかかってしまいました。[p]
#お父さん
「ゴホッ、ゴホッ……」[p]
#アルカ
「パパ、大丈夫！？」[p]
「私、パパのために頑張るよ！」[p]
#
こうしてアルカちゃんは、お父さんのためにお薬を買いに行くことにしました。[p]

*dice01
[cm]
[bgm_dice]
; ◆チェックポイント：DICE ROLL 01
[if exp="f.retrying"]
[eval exp="f.retrying = false"]
[chara_hide_all time="0"]
[bg storage="home.jpg" time="300"]
[chara_show name="aruka" time="300"]
[chara_show name="papa" face="default" time="300"]
[endif]
[eval exp="f.cp_label = '*dice01'; f.cp_san = f.san; f.cp_bonus = f.aruka_bonus; f.cp_guard = f.aruka_guard"]
[win_check]
#
DICE ROLL 01：やる気判定[r]
お父さんのために家を出ることができるか？[r]
現在のSAN値：[emb exp="f.san"] / 100[r]
1〜5：クリティカル　／　96〜100：ファンブル[r]
[glink color="aruka_choice" size="24" width="520" x="380" y="230" text="ダイスを振る（1D100）" target="*roll01"]
[if exp="sf.aruka_gold"]
[glink color="aruka_true" size="24" width="520" x="380" y="306" text="金のダイスを使う" target="*gold_pick" exp="f.aruka_gold_no='01'"]
[endif]
[s]

*roll01
[cm]
[win_system]
[dice_roll]
[dice_result ok="*outside" ng="*end01" fum="*end16" perk="fire" crit="やる気が燃え上がった！　次の判定が目標+20に！" fumble="アルカちゃんと布団が、ひとつになった……"]
[jump target="&f.aruka_next"]

*end01
[cm]
[win_talk]
[bgm_normal]
; BAD END 01｜やっぱりやーめた
[chara_hide name="papa"]
#アルカ
「……今日は寒いし、いっか」[p]
#
アルカちゃんは布団に戻ってしまいました。[p]
[cm]
[end_screen type="BAD END 01" title="やっぱりやーめた" color="0xd9706a"]
[glink color="aruka_choice" size="24" width="360" x="260" y="430" text="やり直す" target="*retry_now"]
[glink color="aruka_choice" size="24" width="360" x="660" y="430" text="最初からプレイ" target="*start"]
[glink color="aruka_choice" size="24" width="360" x="460" y="508" text="タイトルへ" target="*to_title"]
[s]

*outside
[cm]
[win_talk]
[bgm_normal]
; SCENE 02｜目的地はどこ？
[chara_hide name="papa" time="300"]
[bg storage="home_front.jpg" time="500"]
#アルカ
「よし、まずは外に出よう！」[p]
「えーっと……どこに行くんだっけ？」[p]
#
アルカちゃんはお父さんのことが心配で、近所にお薬屋さんがあることをすっかり忘れてしまいました！[p]
さて、どこに向かいましょうか？[p]

*select01
[cm]
[bgm_select]
; ◆チェックポイント：SELECT 01
[if exp="f.retrying"]
[eval exp="f.retrying = false"]
[chara_hide_all time="0"]
[bg storage="home_front.jpg" time="300"]
[chara_show name="aruka" time="300"]
[endif]
[eval exp="f.cp_label = '*select01'; f.cp_san = f.san; f.cp_bonus = f.aruka_bonus; f.cp_guard = f.aruka_guard"]
[win_check]
#
SELECT 01：どこに行く？[r]
[glink color="aruka_choice" size="24" width="520" x="380" y="192" text="隣町の大きなお薬屋さん" target="*road"]
[glink color="aruka_choice" size="24" width="520" x="380" y="268" text="コンビニ" target="*end02"]
[s]

*end02
[cm]
[win_talk]
[bgm_pharmacy]
; BAD END 02｜父より課金
[bg storage="conbini.jpg" time="500"]
#アルカ
「あっ、そういえばゲームに課金しないと！」[p]
#
アルカちゃんはお薬代をすべて課金に使ってしまいました。[p]
[cm]
[end_screen type="BAD END 02" title="父より課金" color="0xd9706a"]
[glink color="aruka_choice" size="24" width="360" x="260" y="430" text="やり直す（SAN値−10）" target="*retry_cost"]
[glink color="aruka_choice" size="24" width="360" x="660" y="430" text="最初からプレイ" target="*start"]
[glink color="aruka_choice" size="24" width="360" x="460" y="508" text="タイトルへ" target="*to_title"]
[s]

*road
[cm]
[win_talk]
[bgm_normal]
; SCENE 03｜10年振りの自転車
[bg storage="road.jpg" time="500"]
#アルカ
「せっかくだし、隣町まで行っちゃおーっと！」[p]
#
アルカちゃんは、なんと10年振りに自転車に乗って走り出しました。[p]
#アルカ
「意外と乗れるもんだなあ〜！」[p]
#
しかし、前方から歩行者が！[p]
[chara_ready name="obaasan"]
[zanzou name="obaasan" mode="in" dx="420"]
#通りすがりのおばあさん
「おや……」[p]
#アルカ
「どっひゃあああああ！！！！」[p]
#
アルカちゃんは慌ててハンドルを切りました。[p]

*dice02
[cm]
[bgm_dice]
; ◆チェックポイント：DICE ROLL 02
[if exp="f.retrying"]
[eval exp="f.retrying = false"]
[chara_hide_all time="0"]
[bg storage="road.jpg" time="300"]
[chara_show name="aruka" time="300"]
[chara_show name="obaasan" time="300"]
[endif]
[eval exp="f.cp_label = '*dice02'; f.cp_san = f.san; f.cp_bonus = f.aruka_bonus; f.cp_guard = f.aruka_guard"]
[win_check]
#
DICE ROLL 02：回避判定[r]
おばあさんを避けることができるか？[r]
現在のSAN値：[emb exp="f.san"] / 100[r]
1〜5：クリティカル　／　96〜100：ファンブル[r]
[glink color="aruka_choice" size="24" width="520" x="380" y="230" text="ダイスを振る（1D100）" target="*roll02"]
[if exp="sf.aruka_gold"]
[glink color="aruka_true" size="24" width="520" x="380" y="306" text="金のダイスを使う" target="*gold_pick" exp="f.aruka_gold_no='02'"]
[endif]
[s]

*roll02
[cm]
[win_system]
[dice_roll]
[dice_result ok="*fall" ng="*end03" cri="*drift" fum="*end17" crit="プロ顔負けのドリフトを決めた！" fumble="よけすぎて、自転車が止まらなくなった……"]
[jump target="&f.aruka_next"]

*end03
[cm]
[win_talk]
[bgm_normal]
; BAD END 03｜弟子入り
[zanzou name="obaasan" mode="dodge" dx="160"]
#おばあさん
「どこを見ているんだい？　それは残像だよ……」[p]
#アルカ
「お、おばあさん、すごい！　弟子にしてください！！」[p]
#
アルカちゃんはお薬を買いに行くことを忘れ、武術の修行に励むことにしました。[p]
[cm]
[end_screen type="BAD END 03" title="弟子入り" color="0xd9706a"]
[glink color="aruka_choice" size="24" width="360" x="260" y="430" text="やり直す" target="*retry_now"]
[glink color="aruka_choice" size="24" width="360" x="660" y="430" text="最初からプレイ" target="*start"]
[glink color="aruka_choice" size="24" width="360" x="460" y="508" text="タイトルへ" target="*to_title"]
[s]

*fall
[cm]
[win_talk]
[bgm_normal]
; SCENE 04｜救いの手
[chara_hide name="obaasan" time="300"]
#
アルカちゃんは無事におばあさんを避けることができました。[p]
……しかし、そのまま自転車ごと大横転してしまいました。[p]
#アルカ
「いったたぁ〜……＞＜」[p]
#
膝を擦りむいてしまったアルカちゃん。[p]
なんだか頭もクラクラしてきました。[p]
#アルカ
「うう……」[p]
#
そんなアルカちゃんを見かねて、通りすがりのカップルが声をかけてくれました。[p]
[chara_show name="couple"]
#通りすがりのカップル
「大丈夫ですか！？　救急車を呼びましょうか？」[p]

*select02
[cm]
[bgm_select]
; ◆チェックポイント：SELECT 02
[if exp="f.retrying"]
[eval exp="f.retrying = false"]
[chara_hide_all time="0"]
[bg storage="road.jpg" time="300"]
[chara_show name="aruka" time="300"]
[chara_show name="couple" time="300"]
[endif]
[eval exp="f.cp_label = '*select02'; f.cp_san = f.san; f.cp_bonus = f.aruka_bonus; f.cp_guard = f.aruka_guard"]
[win_check]
#
SELECT 02：救急車に乗る？[r]
[glink color="aruka_choice" size="24" width="520" x="380" y="192" text="YES" target="*end04"]
[glink color="aruka_choice" size="24" width="520" x="380" y="268" text="NO" target="*anger"]
[s]

*end04
[cm]
[win_talk]
[bgm_normal]
; BAD END 04｜病院行き
#アルカ
「お、お願いします……頭が……」[p]
#通りすがりのカップル
「わかりました！　すぐ呼びますね！」[p]
#
数分後――[p]
; 救急車の車内へ。サイレンの光（aruka_ui.css の .siren_light で点滅）
[chara_hide name="couple" time="300"]
[bg storage="ambulance.jpg" time="600"]
[layopt layer="1" visible="true"]
[image layer="1" name="siren_light" folder="image" storage="ui/siren_light.png" left="0" top="0" time="300"]
[quake time="300" count="3" hmax="0" vmax="3"]
ピーポー、ピーポー……[p]
#救急隊員
「大丈夫ですよー。すぐ病院に着きますからねー」[p]
#アルカ
「（あれ……？　私、何しに出かけたんだっけ……）」[p]
「あ、あの……パパのお薬を……」[p]
#救急隊員
「はいはい、まずはあなたの手当てが先ですよー」[p]
#
アルカちゃんはお父さんより先に病院へ運ばれてしまいました。[p]
[free layer="1" name="siren_light" time="300"]
[cm]
[end_screen type="BAD END 04" title="病院行き" color="0xd9706a"]
[glink color="aruka_choice" size="24" width="360" x="260" y="430" text="やり直す（SAN値−10）" target="*retry_cost"]
[glink color="aruka_choice" size="24" width="360" x="660" y="430" text="最初からプレイ" target="*start"]
[glink color="aruka_choice" size="24" width="360" x="460" y="508" text="タイトルへ" target="*to_title"]
[s]

*anger
[cm]
[win_talk]
[bgm_normal]
; SCENE 05｜折れかけた心
[chara_hide name="couple" time="300"]
#アルカ
「いや、大丈夫っす……」[p]
#
アルカちゃんはふらふらと立ち上がりました。[p]
#アルカ
「痛いし……寒いし……」[p]
「なんだか、ムカついてきたなあ……」[p]
#
お父さんのために家を出たはずなのに、アルカちゃんのやる気はすっかりなくなってしまいました。[p]
果たして、アルカちゃんはおつかいを続けることができるのでしょうか？[p]

*dice03
[cm]
[bgm_dice]
; ◆チェックポイント：DICE ROLL 03
[if exp="f.retrying"]
[eval exp="f.retrying = false"]
[chara_hide_all time="0"]
[bg storage="road.jpg" time="300"]
[chara_show name="aruka" time="300"]
[endif]
[eval exp="f.cp_label = '*dice03'; f.cp_san = f.san; f.cp_bonus = f.aruka_bonus; f.cp_guard = f.aruka_guard"]
[win_check]
#
DICE ROLL 03：精神力判定[r]
心が折れずにおつかいを続けられるか？[r]
現在のSAN値：[emb exp="f.san"] / 100[r]
1〜5：クリティカル　／　96〜100：ファンブル[r]
[glink color="aruka_choice" size="24" width="520" x="380" y="230" text="ダイスを振る（1D100）" target="*roll03"]
[if exp="sf.aruka_gold"]
[glink color="aruka_true" size="24" width="520" x="380" y="306" text="金のダイスを使う" target="*gold_pick" exp="f.aruka_gold_no='03'"]
[endif]
[s]

*roll03
[cm]
[win_system]
[dice_roll]
[dice_result ok="*cat" ng="*end05" fum="*end18" perk="steel" crit="鋼の意志が宿った！　次のSAN値減少を1回防ぐ！" fumble="砕けた心のすきまから、闇があふれ出した……"]
[jump target="&f.aruka_next"]

*end05
[cm]
[win_talk]
[bgm_normal]
; BAD END 05｜逆ギレ帰宅
#アルカ
「あーもう！　知らん！！」[p]
#
アルカちゃんは転んだことに腹を立て、そのまま家に帰ってしまいましたとさ。[p]
[cm]
[end_screen type="BAD END 05" title="逆ギレ帰宅" color="0xd9706a"]
[glink color="aruka_choice" size="24" width="360" x="260" y="430" text="やり直す" target="*retry_now"]
[glink color="aruka_choice" size="24" width="360" x="660" y="430" text="最初からプレイ" target="*start"]
[glink color="aruka_choice" size="24" width="360" x="460" y="508" text="タイトルへ" target="*to_title"]
[s]

*drift
[cm]
[win_talk]
[bgm_normal]
; クリティカル専用：転ばずに先へ進む（転倒・救急車・ダイス03をまるごと飛ばす）
[chara_fx name="aruka" fx="jump"]
[zanzou name="aruka" mode="dodge" dx="-160"]
#アルカ
「とりゃああああっ！！」[p]
#通りすがりのおばあさん
「ほう……。この私が、目で追えないとはね」[p]
[chara_hide name="obaasan" time="300"]
#
アルカちゃんは転ぶことなく、風のように走り抜けました。[p]
#アルカ
「私、もしかして天才！？」[p]
[jump target="*cat_meet"]

*cat
[cm]
[win_talk]
[bgm_normal]
; SCENE 06｜道の真ん中の猫
#アルカ
「こんなところで挫けるわけにはいかない！」[p]
#
アルカちゃんは再び自転車にまたがり、隣町を目指しました。[p]
[jump target="*cat_meet"]

*cat_meet
#
しかし、道の真ん中に何かがいます。[p]
[chara_show name="neko"]
#猫
「にゃーん」[p]
#アルカ
「ね、猫だ……！」[p]
#
猫は道の真ん中に座り込み、どく気配がまったくありません。[p]

*select04
[cm]
[bgm_select]
; ◆チェックポイント：SELECT 04（猫）
[if exp="f.retrying"]
[eval exp="f.retrying = false"]
[chara_hide_all time="0"]
[bg storage="road.jpg" time="300"]
[chara_show name="aruka" time="300"]
[chara_show name="neko" time="300"]
[endif]
[eval exp="f.cp_label = '*select04'; f.cp_san = f.san; f.cp_bonus = f.aruka_bonus; f.cp_guard = f.aruka_guard"]
[win_check]
#
SELECT 03：猫が道をふさいでいる！　どうする？[r]
; SAN値15以下（狂気）／90以上（覚醒）のときだけ、4つ目の選択肢が出る
[if exp="f.san <= 15"]
[glink color="aruka_choice" size="24" width="520" x="380" y="116" text="なでてみる" target="*catpet"]
[glink color="aruka_choice" size="24" width="520" x="380" y="192" text="どくまで待つ" target="*end11"]
[glink color="aruka_choice" size="24" width="520" x="380" y="268" text="じっと目を合わせる" target="*gaze"]
[glink color="aruka_mad" size="24" width="520" x="380" y="344" text="猫と入れ替わる" target="*end20"]
[elsif exp="f.san >= 90"]
[glink color="aruka_choice" size="24" width="520" x="380" y="116" text="なでてみる" target="*catpet"]
[glink color="aruka_choice" size="24" width="520" x="380" y="192" text="どくまで待つ" target="*end11"]
[glink color="aruka_choice" size="24" width="520" x="380" y="268" text="じっと目を合わせる" target="*gaze"]
[glink color="aruka_true" size="24" width="520" x="380" y="344" text="猫にまたがって空を飛ぶ" target="*end21"]
[else]
[glink color="aruka_choice" size="24" width="520" x="380" y="154" text="なでてみる" target="*catpet"]
[glink color="aruka_choice" size="24" width="520" x="380" y="230" text="どくまで待つ" target="*end11"]
[glink color="aruka_choice" size="24" width="520" x="380" y="306" text="じっと目を合わせる" target="*gaze"]
[endif]
[s]

*catpet
[cm]
[win_normal]
#アルカ
「よーしよしよし……」[p]
[chara_fx name="neko" fx="jump"]
[chara_fx name="neko" fx="sparkle" wait="900"]
#猫
「ゴロゴロゴロ……」[p]
[eval exp="f.san = Math.min(100, f.san + 10)"]
#
もふもふに癒やされて、SAN値が10回復しました！（現在のSAN値：[emb exp="f.san"]）[p]
猫は満足そうに、道をあけてくれました。[p]
[chara_hide name="neko" time="400"]
#アルカ
「ばいばーい！　よし、行くぞー！」[p]
[jump target="*shop"]

*gaze
[cm]
[win_normal]
#アルカ
「……じーっ」[p]
#
アルカちゃんは、猫の瞳をまっすぐ見つめました。[p]
その奥には、果てしない宇宙が広がっていました。[p]

*dice04
[cm]
[bgm_dice]
; ◆チェックポイント：SANチェック（失敗しても先へ進む）
[if exp="f.retrying"]
[eval exp="f.retrying = false"]
[chara_hide_all time="0"]
[bg storage="road.jpg" time="300"]
[chara_show name="aruka" time="300"]
[chara_show name="neko" time="300"]
[endif]
[eval exp="f.cp_label = '*dice04'; f.cp_san = f.san; f.cp_bonus = f.aruka_bonus; f.cp_guard = f.aruka_guard"]
[win_check]
#
DICE ROLL 04：SANチェック[r]
宇宙の真理に触れて、正気を保てるか？[r]
現在のSAN値：[emb exp="f.san"] / 100[r]
1〜5：クリティカル　／　96〜100：ファンブル[r]
[glink color="aruka_choice" size="24" width="520" x="380" y="230" text="ダイスを振る（1D100）" target="*roll04"]
[if exp="sf.aruka_gold"]
[glink color="aruka_true" size="24" width="520" x="380" y="306" text="金のダイスを使う" target="*gold_pick" exp="f.aruka_gold_no='04'"]
[endif]
[s]

*roll04
[cm]
[win_system]
[dice_roll]
[dice_result ok="*gaze_after" ng="*gaze_after" fum="*end19" perk="truth" crit="宇宙の真理を完全に理解した！　SAN値が最大に！" fumble="アルカちゃんの意識は、宇宙へ旅立った……"]
[jump target="&f.aruka_next"]

*gaze_after
[cm]
[win_talk]
[bgm_normal]
#猫
「にゃーん」[p]
[chara_hide name="neko" time="400"]
#
猫は意味ありげに鳴いて、道をあけてくれました。[p]
#アルカ
「……今の、なんだったんだろう」[p]
[jump target="*shop"]

*end11
[cm]
[win_neko]
; BAD END 11｜猫の集会
#アルカ
「かわいいし、どくまで待とーっと」[p]
#
10分後――[p]
[chara_show name="neko2"]
#猫たち
「にゃーん」「にゃーん」[p]
#アルカ
「なんか、増えてる！？」[p]
#
1時間後――[p]
[neko_party]
猫は、20匹に増えていました。[p]
#猫たち
「にゃーん」「にゃーん」「にゃーん」「にゃーん」「にゃーん」「にゃーん」[p]
#
アルカちゃんの姿は、もうどこにも見えません。[p]
アルカちゃんは、猫の集会の新しいメンバーとして迎えられたのです。[p]
[chara_fx name="aruka" fx="jump" wait="500"]
#アルカ
「にゃ、にゃーん……？」[p]
#
お薬のことを覚えている者は、もう誰もいませんでした。[p]
[cm]
[end_screen type="BAD END 11" title="猫の集会" color="0xd9706a"]
[glink color="aruka_choice" size="24" width="360" x="260" y="430" text="やり直す（SAN値−20）" target="*retry_cost" exp="f.aruka_cost = 20"]
[glink color="aruka_choice" size="24" width="360" x="660" y="430" text="最初からプレイ" target="*start"]
[glink color="aruka_choice" size="24" width="360" x="460" y="508" text="タイトルへ" target="*to_title"]
[s]

*shop
[cm]
[win_talk]
[bgm_pharmacy]
; SCENE 07｜お薬屋さんに到着
[bg storage="pharmacy.jpg" time="800"]
#
数々の困難を乗り越え、アルカちゃんは無事に隣町の大きなお薬屋さんに到着しました。[p]
#アルカ
「はぁ〜……やっと着いたぁ〜！」[p]
[chara_show name="yakuzaishi"]
#薬剤師
「いらっしゃいませ。今日はどうされました？」[p]
#アルカ
「パパが病気なんです！　お薬ください！」[p]
#薬剤師
「まあ、それは大変。どんな症状ですか？」[p]
#アルカ
「えーっと……ゴホゴホしてて……あと、すごくパパって感じです！」[p]
#薬剤師
「すごくパパって感じ……」[p]
「でしたら、咳のお薬がよろしいかと。右の棚の、上から二段目の――」[p]
#アルカ
「（わあ、ラムネ売ってる！）」[p]
#
アルカちゃんは、まったく話を聞いていませんでした。[p]
#薬剤師
「ところで、お客様はどちらから？　……あら、その町なら、おうちの近くにもお薬屋さんがありますよ」[p]
[chara_fx name="aruka" fx="jump" wait="600"]
#アルカ
「……えっ」[p]
#
アルカちゃんは、ようやく思い出しました。近所に、お薬屋さんがあったことを。[p]

*select05
[cm]
[bgm_select]
; ◆チェックポイント：SELECT 05（どこで買う？）
[if exp="f.retrying"]
[eval exp="f.retrying = false"]
[chara_hide_all time="0"]
[bg storage="pharmacy.jpg" time="300"]
[chara_show name="aruka" time="300"]
[chara_show name="yakuzaishi" time="300"]
[endif]
[eval exp="f.cp_label = '*select05'; f.cp_san = f.san; f.cp_bonus = f.aruka_bonus; f.cp_guard = f.aruka_guard"]
[win_check]
#
SELECT 04：どこでお薬を買う？[r]
[glink color="aruka_choice" size="24" width="520" x="380" y="192" text="せっかくだから、ここで買う" target="*choose"]
[glink color="aruka_choice" size="24" width="520" x="380" y="268" text="近所のお薬屋さんに戻る" target="*end10"]
[s]

*end10
[cm]
[win_pharmacy]
; NORMAL END 10｜灯台もと暗し
#アルカ
「も、戻りますっ！！」[p]
[chara_hide name="yakuzaishi" time="300"]
[road_in]
#
アルカちゃんは、来た道を猛スピードで引き返しました。[p]
[near_in]
そして、家のすぐ隣に建っているお薬屋さんを見つけたのです。[p]
[chara_fx name="aruka" fx="jump"]
[quake time="200" count="2" hmax="0" vmax="5"]
#アルカ
「近っっっ！！！！」[p]
「最初からここに来ればよかった……」[p]
#
近所の薬剤師さんは話をじっくり聞いて、お父さんにぴったりのお薬を選んでくれました。[p]
[sabaku_out]
[chara_show name="papa" face="default"]
#お父さん
「おお、効いてきたぞ……その、なんだ……ありがとな、アルカ」[p]
#
お父さんの病気は、ごく普通に治りました。[p]
#アルカ
「……なんか、普通だね」[p]
#お父さん
「まあ、なんだ……普通が、いちばんだ」[p]
[cm]
[end_screen type="NORMAL END 10" title="灯台もと暗し" color="0x4fae98"]
[glink color="aruka_choice" size="24" width="360" x="260" y="430" text="直前の選択肢からやり直す" target="*retry"]
[glink color="aruka_choice" size="24" width="360" x="660" y="430" text="最初からプレイ" target="*start"]
[glink color="aruka_choice" size="24" width="360" x="460" y="508" text="タイトルへ" target="*to_title"]
[s]

*choose
[cm]
[win_pharmacy]
#アルカ
「せっかくここまで来たんだもん！　ここで買う！」[p]
#薬剤師
「かしこまりました。では、ごゆっくりお選びくださいね」[p]
[chara_hide name="yakuzaishi" time="400"]
#
店内には、たくさんのお薬が並んでいます。[p]
#アルカ
「うーん……どれを買おう……」[p]
#
[if exp="f.san <= 30"]
……棚のいちばん奥から、何かがアルカちゃんを呼んでいます。[p]
[endif]
[if exp="f.san <= 15"]
棚に並ぶお薬たちが、楽しそうに手招きしています。[p]
[endif]
[if exp="f.san >= 90"]
アルカちゃんの頭は、かつてないほど冴えわたっています！[p]
[endif]
果たして、アルカちゃんは正しいお薬を選ぶことができるのでしょうか？[p]

*select03
[cm]
[bgm_select]
; ◆チェックポイント：SELECT 03
[if exp="f.retrying"]
[eval exp="f.retrying = false"]
[chara_hide_all time="0"]
[bg storage="pharmacy.jpg" time="300"]
[chara_show name="aruka" time="300"]
[endif]
[eval exp="f.cp_label = '*select03'; f.cp_san = f.san; f.cp_bonus = f.aruka_bonus; f.cp_guard = f.aruka_guard"]
[win_check]
#
SELECT 05：どのお薬を買う？[r]
; SAN値30以下で「？？？」、15以下（狂気）と90以上（覚醒）でさらに専用の選択肢が出る
[if exp="f.san <= 15"]
[glink color="aruka_choice" size="24" width="520" x="380" y="72" text="ラムネ" target="*end06"]
[glink color="aruka_choice" size="24" width="520" x="380" y="134" text="下剤" target="*end07"]
[glink color="aruka_choice" size="24" width="520" x="380" y="196" text="栄養ドリンク" target="*end08"]
[glink color="aruka_choice" size="24" width="520" x="380" y="258" text="育毛剤" target="*end09"]
[glink color="aruka_mad" size="24" width="520" x="380" y="320" text="？？？" target="*end13"]
[glink color="aruka_mad" size="24" width="520" x="380" y="382" text="わたしがお薬になる" target="*end22"]
[elsif exp="f.san <= 30"]
[glink color="aruka_choice" size="24" width="520" x="380" y="80" text="ラムネ" target="*end06"]
[glink color="aruka_choice" size="24" width="520" x="380" y="152" text="下剤" target="*end07"]
[glink color="aruka_choice" size="24" width="520" x="380" y="224" text="栄養ドリンク" target="*end08"]
[glink color="aruka_choice" size="24" width="520" x="380" y="296" text="育毛剤" target="*end09"]
[glink color="aruka_mad" size="24" width="520" x="380" y="368" text="？？？" target="*end13"]
[elsif exp="f.san >= 90"]
[glink color="aruka_choice" size="24" width="520" x="380" y="80" text="ラムネ" target="*end06"]
[glink color="aruka_choice" size="24" width="520" x="380" y="152" text="下剤" target="*end07"]
[glink color="aruka_choice" size="24" width="520" x="380" y="224" text="栄養ドリンク" target="*end08"]
[glink color="aruka_choice" size="24" width="520" x="380" y="296" text="育毛剤" target="*end09"]
[glink color="aruka_true" size="24" width="520" x="380" y="368" text="自分でお薬を作る" target="*end23"]
[else]
[glink color="aruka_choice" size="24" width="520" x="380" y="116" text="ラムネ" target="*end06"]
[glink color="aruka_choice" size="24" width="520" x="380" y="192" text="下剤" target="*end07"]
[glink color="aruka_choice" size="24" width="520" x="380" y="268" text="栄養ドリンク" target="*end08"]
[glink color="aruka_choice" size="24" width="520" x="380" y="344" text="育毛剤" target="*end09"]
[endif]
[s]

*end06
[cm]
[win_talk]
[go_home]
; GOOD END 06｜信じる者は救われる
[bg storage="home.jpg" time="500"]
[chara_show name="papa" face="default"]
#アルカ
「パパ〜！　お薬買ってきたよ！」[p]
#お父さん
「おお……その、なんだ……すまんな」[p]
#
ゴクッ、ゴクッ……[p]
[chara_fx name="papa" fx="sparkle"]
[chara_fx name="papa" fx="jump" wait="900"]
お父さんはラムネをお薬だと思い込み、飲んだ途端に元気になりました。[p]
[chara_fx name="papa" fx="glow"]
[chara_fx name="papa" fx="sparkle" wait="600"]
なんと、プラシーボ効果で病気が治ってしまったのです！[p]
[chara_fx name="aruka" fx="jump"]
[chara_fx name="aruka" fx="sparkle" wait="500"]
#アルカ
「私って天才かも！」[p]
[chara_fx name="papa" fx="clear"]
[cm]
[end_screen type="GOOD END 06" title="信じる者は救われる" color="0xe0a526"]
[glink color="aruka_choice" size="24" width="360" x="260" y="430" text="直前の選択肢からやり直す" target="*retry"]
[glink color="aruka_choice" size="24" width="360" x="660" y="430" text="最初からプレイ" target="*start"]
[glink color="aruka_choice" size="24" width="360" x="460" y="508" text="タイトルへ" target="*to_title"]
[s]

*end07
[cm]
[win_talk]
[go_home]
; BAD END 07｜トイレとお友達
[bg storage="home.jpg" time="500"]
[chara_show name="papa" face="default"]
#アルカ
「パパ！　これ飲んだら元気になるよ！」[p]
#お父さん
「その、なんだ……ありがとな、アルカ」[p]
#
しばらくすると、お父さんのお腹から不穏な音が聞こえてきました。[p]
#お父さん
「……ッ！！」[p]
「ア、アルカ……その、なんだ……父さん、ちょっと……失礼するぞ……！」[p]
; お父さんが画面の右へダッシュで退場
[chara_move name="papa" left="1500" time="250"]
[chara_hide name="papa" time="0"]
#
お父さんは目にもとまらぬ速さで、トイレへと駆け込んでいきました。[p]
[bg storage="toilet.jpg" time="400"]
[quake time="200" count="2" hmax="0" vmax="5"]
バタンッ！！[p]
#アルカ
「パパー？　大丈夫ー？」[p]
#お父さん（トイレの中）
「……その、なんだ……大丈夫、では……ない……」[p]
#
こうして、お父さんはトイレと大の仲良しになりました。[p]
[cm]
[end_screen type="BAD END 07" title="トイレとお友達" color="0xd9706a"]
[glink color="aruka_choice" size="24" width="360" x="260" y="430" text="やり直す（SAN値−10）" target="*retry_cost"]
[glink color="aruka_choice" size="24" width="360" x="660" y="430" text="最初からプレイ" target="*start"]
[glink color="aruka_choice" size="24" width="360" x="460" y="508" text="タイトルへ" target="*to_title"]
[s]

*end08
[cm]
[win_talk]
[go_home]
; HAPPY END？ 08｜パパ、若返る
[bg storage="home.jpg" time="500"]
[chara_show name="papa" face="default"]
#アルカ
「これ飲んで元気出してね！」[p]
#
ゴクゴクゴクッ！[p]
[chara_fx name="papa" fx="shake"]
[chara_fx name="papa" fx="glow" wait="400"]
#お父さん
「おお……なんだか力がみなぎってきたぞ！」[p]
#
なんということでしょう。[p]
; 画面が白く光っている間に若返りの立ち絵へ差し替え
[chara_fx name="papa" fx="flash" wait="300"]
[chara_fx name="papa" fx="clear"]
[chara_mod name="papa" face="young" time="0"]
; 白い光が引くと煙がモクモク。晴れると若返ったお父さんが見える
[chara_fx name="papa" fx="smoke" wait="2400"]
お父さんは元気になるどころか、若返ってしまいました！[p]
#アルカ
「……どちら様？」[p]
[cm]
[end_screen type="HAPPY END？ 08" title="パパ、若返る" color="0xf07fb0"]
[glink color="aruka_choice" size="24" width="360" x="260" y="430" text="直前の選択肢からやり直す" target="*retry"]
[glink color="aruka_choice" size="24" width="360" x="660" y="430" text="最初からプレイ" target="*start"]
[glink color="aruka_choice" size="24" width="360" x="460" y="508" text="タイトルへ" target="*to_title"]
[s]

*end09
[cm]
[win_talk]
[go_home]
; BAD END 09｜髪は長い友達
[bg storage="home.jpg" time="500"]
[chara_show name="papa" face="default"]
#アルカ
「なんか効きそうなの買ってきた！」[p]
#
アルカちゃんはお父さんの頭に育毛剤を塗ってあげました。[p]
[chara_mod name="papa" face="longhair" time="800"]
すると、お父さんの髪の毛がものすごい勢いで伸び始めました！[p]
#お父さん
「アルカ！！　前が見えないぞ！！」[p]
#アルカ
「わあ、サラサラ〜！」[p]
#
なお、病気は治っていません。[p]
[cm]
[end_screen type="BAD END 09" title="髪は長い友達" color="0xd9706a"]
[glink color="aruka_choice" size="24" width="360" x="260" y="430" text="やり直す（SAN値−10）" target="*retry_cost"]
[glink color="aruka_choice" size="24" width="360" x="660" y="430" text="最初からプレイ" target="*start"]
[glink color="aruka_choice" size="24" width="360" x="460" y="508" text="タイトルへ" target="*to_title"]
[s]

*end12
; BAD END 12｜正気喪失（SAN値0。やり直しはできない）
[end_clear]
[cm]
[win_talk]
[bgm_mad]
[eval exp="f.san = 0"]
[chara_hide_all time="0"]
[bg storage="road.jpg" time="800"]
[chara_show name="aruka"]
#
ぷつん。[p]
アルカちゃんの頭の中で、何かが切れる音がしました。[p]
[chara_fx name="aruka" fx="shake"]
#アルカ
「おつかい……おつかい……」[p]
「おつかいって、なぁに……？」[p]
#
アルカちゃんは、どこにもないお薬屋さんを探して、いつまでも町をさまよい続けました。[p]
#アルカ
「いあ！　いあ！　おくすり！」[p]
[chara_fx name="aruka" fx="clear"]
[cm]
[end_screen type="BAD END 12" title="正気喪失" color="0x7b5ea7"]
[glink color="aruka_choice" size="24" width="360" x="260" y="455" text="最初からプレイ" target="*start"]
[glink color="aruka_choice" size="24" width="360" x="660" y="455" text="タイトルへ" target="*to_title"]
[s]

*end13
[cm]
[win_talk]
[bgm_mad]
; ？？？ END 13｜もふもふのパパ（SAN値30以下のときだけ）
#アルカ
「これ……。この瓶が、私を呼んでる……」[p]
#
ラベルには、読めないはずなのに読める文字で「おとうさん用」と書かれていました。[p]
[go_home_bg]
[chara_show name="papa" face="default"]
#お父さん
「その、なんだ……ありがとな……これ、動いてないか？」[p]
#
ゴク……ゴク……ゴポポポ……[p]
[chara_fx name="papa" fx="shake" wait="700"]
[chara_fx name="papa" fx="flash" wait="300"]
[chara_fx name="papa" fx="clear"]
[chara_mod name="papa" face="pome" time="0"]
[chara_fx name="papa" fx="smoke" wait="2400"]
[chara_fx name="papa" fx="jump" wait="700"]
#お父さん？
「ワン！」[p]
[chara_fx name="aruka" fx="jump" wait="500"]
#アルカ
「わあ、パパ！　でっっっかいポメラニアン！」[p]
#お父さん？
「ワフッ、ワフッ！」[p]
#アルカ
「もふもふだぁ〜……」[p]
#
なお、病気は治りました。[p]
[cm]
[end_screen type="？？？ END 13" title="もふもふのパパ" color="0xd98a3d"]
[glink color="aruka_choice" size="24" width="360" x="260" y="430" text="直前の選択肢からやり直す" target="*retry"]
[glink color="aruka_choice" size="24" width="360" x="660" y="430" text="最初からプレイ" target="*start"]
[glink color="aruka_choice" size="24" width="360" x="460" y="508" text="タイトルへ" target="*to_title"]
[s]

*end16
[cm]
[win_talk]
[bgm_normal]
; BAD END 16｜布団と一体化（ダイス01ファンブル）
[chara_hide_all time="300"]
[layopt layer="1" visible="true"]
[image layer="1" name="aruka_prop" folder="image" storage="ui/futon.png" left="330" top="150" time="500"]
#
アルカちゃんは布団に戻ったまま、二度と出てきませんでした。[p]
#布団
「すやぁ……」[p]
[chara_show name="papa" face="default" left="850" top="40"]
#お父さん
「アルカ……？　その、なんだ……どこからが、布団なんだ……？」[p]
#布団
「ぜんぶ、わたしだよ……」[p]
#
その布団は、世界でいちばんあったかいと評判になりました。[p]
[cm]
[end_screen type="BAD END 16" title="布団と一体化" color="0xd9706a"]
[glink color="aruka_choice" size="24" width="360" x="260" y="430" text="やり直す" target="*retry_now"]
[glink color="aruka_choice" size="24" width="360" x="660" y="430" text="最初からプレイ" target="*start"]
[glink color="aruka_choice" size="24" width="360" x="460" y="508" text="タイトルへ" target="*to_title"]
[s]

*end17
[cm]
[win_talk]
[bgm_normal]
; BAD END 17｜○ルカ共和国（ダイス02ファンブル）
[chara_hide name="obaasan" time="200"]
#アルカ
「と、止まらなーーーい！！」[p]
#
アルカちゃんの自転車は坂を越え、県境を越え、国境を越えました。[p]
[sabaku_in]
そして、3か月後――[p]
#アルカ
「……ここ、どこ？」[p]
[chara_fx name="aruka" fx="jump" wait="500"]
「お薬屋さんまで、いちまんにせんキロ！？」[p]
#
途方に暮れていると、ラクダに乗った大きなおじさんが通りかかりました。[p]
[chara_hide name="aruka" time="200"]
[layopt layer="1" visible="true"]
[image layer="1" name="aruka_prop" folder="image" storage="ui/rakuda.png" left="360" top="62" time="400"]
#大きなおじさん
「…………」[p]
「（スマホの音声）『ノッテ。オクルヨ』」[p]
#アルカ
「しゃべらないけど、いい人だ！」[p]
#
アルカちゃんはラクダに乗せてもらい、砂漠を越えて、なんとか家に帰り着きました。[p]
[free layer="1" name="aruka_prop"]
[sabaku_out]
[chara_show name="aruka"]
[chara_show name="papa" face="default"]
#お父さん
「おかえり……その、なんだ……病気なら、もうとっくに治ったぞ」[p]
[image layer="1" name="aruka_prop" folder="image" storage="ui/manju.png" left="530" top="230" time="400"]
#アルカ
「よかったぁ……。あっ、赤いおまんじゅうだ！　食べていい？」[p]
#お父さん
「……それは、だめ」[p]
[cm]
[end_screen type="BAD END 17" title="○ルカ共和国" color="0xd9706a"]
[glink color="aruka_choice" size="24" width="360" x="260" y="430" text="やり直す" target="*retry_now"]
[glink color="aruka_choice" size="24" width="360" x="660" y="430" text="最初からプレイ" target="*start"]
[glink color="aruka_choice" size="24" width="360" x="460" y="508" text="タイトルへ" target="*to_title"]
[s]

*end18
[cm]
[win_talk]
[bgm_mad]
; BAD END 18｜闇落ちアルカ（ダイス03ファンブル）
[chara_fx name="aruka" fx="shake"]
#アルカ
「ククク……。痛みも、寒さも、もう感じぬ……」[p]
[chara_fx name="aruka" fx="flash" wait="300"]
[bg storage="maou.jpg" time="0"]
[chara_fx name="aruka" fx="clear"]
[wait time="600"]
#魔王アルカ
「われは魔王アルカ！　この町のおつかいは、すべてわれが支配する！」[p]
#
こうして魔王となったアルカちゃんは、世界征服に乗り出しました。[p]
#魔王アルカ
「まずは手始めに……パパのお薬を買いに行くぞ！」[p]
#
なお、魔王なのでお店に入れてもらえませんでした。[p]
#魔王アルカ
「……ぐすん」[p]
[cm]
[end_screen type="BAD END 18" title="闇落ちアルカ" color="0x7b5ea7"]
[glink color="aruka_choice" size="24" width="360" x="260" y="430" text="やり直す" target="*retry_now"]
[glink color="aruka_choice" size="24" width="360" x="660" y="430" text="最初からプレイ" target="*start"]
[glink color="aruka_choice" size="24" width="360" x="460" y="508" text="タイトルへ" target="*to_title"]
[s]

*end19
[cm]
[win_talk]
[bgm_mad]
; BAD END 19｜宇宙猫（ダイス04ファンブル）
[chara_fx name="aruka" fx="flash" wait="300"]
[bg storage="space.jpg" time="0"]
[wait time="600"]
#アルカ
「…………」[p]
#
アルカちゃんは宇宙を漂いながら、考えました。[p]
お薬とはなにか。おつかいとはなにか。パパとはなにか。[p]
[chara_fx name="neko" fx="jump" wait="500"]
#猫
「にゃーん」[p]
#アルカ
「……にゃるほど」[p]
#
なにもわかりませんでしたが、なにかがわかった気がしました。[p]
[cm]
[end_screen type="BAD END 19" title="宇宙アルカ" color="0x7b5ea7"]
[glink color="aruka_choice" size="24" width="360" x="260" y="430" text="やり直す" target="*retry_now"]
[glink color="aruka_choice" size="24" width="360" x="660" y="430" text="最初からプレイ" target="*start"]
[glink color="aruka_choice" size="24" width="360" x="460" y="508" text="タイトルへ" target="*to_title"]
[s]

*end20
[cm]
[win_talk]
[bgm_mad]
; 狂気 END 20｜吾輩はアルカである（猫・SAN値15以下）
#アルカ
「ねえ、猫ちゃん。わたしたち、入れ替わってみない？」[p]
[chara_fx name="aruka" fx="shake"]
[chara_fx name="neko" fx="shake" wait="600"]
[chara_fx name="aruka" fx="flash" wait="700"]
[chara_fx name="aruka" fx="clear"]
[chara_fx name="neko" fx="clear"]
#猫（アルカ）
「わあ！　手がぷにぷにだ！」[p]
#アルカ（猫）
「にゃーん」[p]
[chara_hide name="neko" time="300"]
[bg storage="home.jpg" time="600"]
[chara_show name="papa" face="default"]
#お父さん
「おかえり、アルカ……その、なんだ……これ、煮干しじゃないか？」[p]
#アルカ（猫）
「にゃーん」[p]
#お父さん
「まあ、なんだ……最近、素直になったな」[p]
[cm]
[end_screen type="狂気 END 20" title="吾輩はアルカである" color="0x7b5ea7"]
[glink color="aruka_choice" size="24" width="360" x="260" y="430" text="直前の選択肢からやり直す" target="*retry"]
[glink color="aruka_choice" size="24" width="360" x="660" y="430" text="最初からプレイ" target="*start"]
[glink color="aruka_choice" size="24" width="360" x="460" y="508" text="タイトルへ" target="*to_title"]
[s]

*end21
[cm]
[win_talk]
[bgm_sky]
; 覚醒 END 21｜空飛ぶ猫のおつかい便（猫・SAN値90以上）
#アルカ
「わかる……。この猫、飛べる！」[p]
#猫
「にゃ！？」[p]
[chara_fx name="neko" fx="glow"]
[chara_fx name="neko" fx="ride" wait="900"]
[chara_fx name="neko" fx="takeoff" wait="950"]
[bg storage="sky.jpg" time="700"]
#
覚醒したアルカちゃんを乗せて、猫は大空へ舞い上がりました！[p]
#アルカ
「見て見て！　町があんなに小さい！」[p]
[chara_fx name="neko" fx="loop" wait="1300"]
#猫
「にゃーーん！」[p]
#
ひとっ飛びでお薬を買って帰り、お父さんはその日のうちに治りました。[p]
のちにこの町では、猫がなんでも届けてくれるようになったそうです。[p]
[chara_fx name="neko" fx="clear"]
[cm]
[end_screen type="覚醒 END 21" title="空飛ぶ猫のおつかい便" color="0xc98a12"]
[glink color="aruka_choice" size="24" width="360" x="260" y="430" text="直前の選択肢からやり直す" target="*retry"]
[glink color="aruka_choice" size="24" width="360" x="660" y="430" text="最初からプレイ" target="*start"]
[glink color="aruka_choice" size="24" width="360" x="460" y="508" text="タイトルへ" target="*to_title"]
[s]

*end22
[cm]
[win_talk]
[bgm_mad]
; 狂気 END 22｜お薬コーナーのアルカちゃん（薬局・SAN値15以下）
#アルカ
「お薬を買うんじゃない……。わたしが、お薬になればいいんだ！」[p]
[chara_fx name="aruka" fx="jump" wait="700"]
#
アルカちゃんは棚のすきまに、すぽっと収まりました。[p]
[chara_show name="yakuzaishi"]
#薬剤師
「あら、新商品かしら。……『元気が出るアルカちゃん』？」[p]
[chara_hide name="yakuzaishi" time="300"]
#
数日後――[p]
[chara_show name="papa" face="default"]
#お父さん
「その、なんだ……あの棚の、いちばん元気そうなのを、ひとつ」[p]
#アルカ
「パパ！　お買い上げ、ありがとうございます！」[p]
#
お父さんは、娘の顔を見ただけで元気になりました。[p]
[cm]
[end_screen type="狂気 END 22" title="新商品アルカちゃん" color="0x7b5ea7"]
[glink color="aruka_choice" size="24" width="360" x="260" y="430" text="直前の選択肢からやり直す" target="*retry"]
[glink color="aruka_choice" size="24" width="360" x="660" y="430" text="最初からプレイ" target="*start"]
[glink color="aruka_choice" size="24" width="360" x="460" y="508" text="タイトルへ" target="*to_title"]
[s]

*end23
[cm]
[win_talk]
[bgm_sky]
; 覚醒 END 23｜天才薬剤師アルカ（薬局・SAN値90以上）
[chara_fx name="aruka" fx="glow"]
#アルカ
「見える……。お薬のことが、ぜんぶ見える！」[p]
[chara_show name="yakuzaishi"]
#薬剤師
「そ、その手さばきは……まさか、伝説の調合師！？」[p]
[chara_fx name="aruka" fx="sparkle"]
[chara_fx name="aruka" fx="jump" wait="800"]
#アルカ
「できたーっ！　特製・アルカスペシャル！」[p]
[chara_hide name="yakuzaishi" time="300"]
[go_home_bg]
[chara_show name="papa" face="default"]
#
お父さんは、ひとくちで元気になりました。[p]
[chara_fx name="papa" fx="jump" wait="700"]
#お父さん
「その、なんだ……世紀の大発明じゃないか、アルカ！」[p]
#アルカ
「えへへ。作り方？　……もう忘れちゃった！」[p]
[chara_fx name="aruka" fx="clear"]
[cm]
[end_screen type="覚醒 END 23" title="天才薬剤師アルカ" color="0xc98a12"]
[glink color="aruka_choice" size="24" width="360" x="260" y="430" text="直前の選択肢からやり直す" target="*retry"]
[glink color="aruka_choice" size="24" width="360" x="660" y="430" text="最初からプレイ" target="*start"]
[glink color="aruka_choice" size="24" width="360" x="460" y="508" text="タイトルへ" target="*to_title"]
[s]

*gold_pick
; ---- 金のダイス：出目を選んでから、いつもの判定へ ----
[cm]
[win_system]
#
金のダイス：好きな出目を選ぼう！[r]
[gold_picker ok="&'*roll' + f.aruka_gold_no" cancel="&'*dice' + f.aruka_gold_no"]
[s]

*to_title
[end_clear]
[cm]
[chara_hide_all time="0"]
[jump storage="aruka_title.ks" target="*title"]

*retry_cost
; ---- 悪いエンドからのやり直し：時間を巻き戻す代償にSAN値−10。0になったら正気喪失 ----
[eval exp="f.cp_san = Math.max(0, f.cp_san - (f.aruka_cost || 10)); f.aruka_cost = 0"]
[jump target="&f.aruka_angel0===true?'*end12':'*retry'" cond="f.cp_san <= 0"]
[jump target="*retry"]

*retry
; ---- リトライ処理：SAN値を選択肢直前の値に戻し、チェックポイントへ ----
[end_clear]
[cm]
[eval exp="f.san = f.cp_san; f.aruka_bonus = f.cp_bonus; f.aruka_guard = f.cp_guard"]
[eval exp="f.retrying = true"]
[jump target="&f.cp_label"]

*angel_zero
; ---- ダイスの失敗でSAN値が0になった（はじめての1回だけ）：直前の場面に戻ると、天使が助けに来る（aruka_macro.ks の [win_check]） ----
[eval exp="f.cp_san = 0"]
[jump target="*retry"]

*retry_now
; ---- ダイスの失敗からのやり直し：SAN値はダイスのときにもう減っているので、いまの値のまま戻る ----
[eval exp="f.cp_san = f.san; f.cp_guard = f.aruka_guard"]
[jump target="&f.aruka_angel0===true?'*end12':'*retry'" cond="f.cp_san <= 0"]
[jump target="*retry"]
