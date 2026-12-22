; アルカちゃんのおつかい 後日談 v2.0
; ティラノスクリプト V6想定 / UTF-8
; 01〜13のエンドを全部見ると、タイトルの「後日談」から始められる。aruka.ks の *start（準備）を通ってここに来る。

*true
[eval exp="tf.aruka_true = false"]
[eval exp="f.san = 60"]
[eval exp="f.aruka_hud = true; f.aruka_bonus = 0; f.aruka_guard = false; f.aruka_pick = 0"]
[cm]
[win_talk]
[bgm_after]
[bg storage="home.jpg" time="0"]
[chara_show name="aruka"]
[chara_show name="papa" face="default"]
#
あれから、しばらくたったある日のこと――[p]
なんとお父さんが、また流行病にかかってしまいました。[p]
#お父さん
「ゴホッ、ゴホッ……」[p]
#アルカ
「パパ、大丈夫……」[p]
「……あれ？」[p]
「この朝、前にもあった気がする」[p]
[chara_fx name="aruka" fx="flash" wait="800"]
#
アルカちゃんの頭の中に、たくさんの「おつかい」の記憶がよみがえりました。[p]
布団に戻ったこと。お薬代でガチャを回したこと。救急車に乗ったこと。[p]
残像に弟子入りしたこと。猫になりかけたこと。パパがポメラニアンになったこと。[p]
#アルカ
「……そっか。私、いっぱい失敗したんだ」[p]
「でも、もう大丈夫。どうすればいいか、ちゃんと知ってる！」[p]
[eval exp="f.san = 100"]
[chara_fx name="aruka" fx="jump"]
[chara_fx name="aruka" fx="sparkle" wait="900"]
#
アルカちゃんの心に、迷いはもうありません。SAN値が100になりました！[p]
#アルカ
「パパ、待ってて。すぐ帰ってくるからね！」[p]
[chara_hide name="papa" time="300"]
[bg storage="home_front.jpg" time="600"]

*where
[cm]
[win_system]
#
どこに行く？[r]
[glink color="aruka_choice" size="24" width="520" x="380" y="154" text="隣町の大きなお薬屋さん" target="*far"]
[glink color="aruka_choice" size="24" width="520" x="380" y="230" text="コンビニ" target="*conbini"]
[glink color="aruka_choice" size="24" width="520" x="380" y="306" text="近所のお薬屋さん" target="*near"]
[s]

*far
[cm]
[win_talk]
#アルカ
「ううん。遠いし、転ぶし、宇宙も見ちゃう」[p]
[jump target="*where"]

*conbini
[cm]
[win_talk]
#アルカ
「ううん。今日は課金しない！　……今日は」[p]
[jump target="*where"]

*near
[cm]
[win_talk]
#アルカ
「うちの、すぐ隣！」[p]
[bg storage="pharmacy_near.jpg" time="600"]
[chara_ready name="obaasan"]
[zanzou name="obaasan" mode="in" dx="420"]
#おばあさん
「おや、危ないよ」[p]
[zanzou name="aruka" mode="dodge" dx="-140"]
#アルカ
「おばあさん、それは残像です！」[p]
#おばあさん
「……ふっ。免許皆伝だよ」[p]
[chara_hide name="obaasan" time="300"]
[chara_show name="neko"]
#猫
「にゃーん」[p]
#アルカ
「えへへ。いっしょに行く？」[p]
[chara_fx name="neko" fx="jump" wait="700"]
[chara_hide name="neko" time="300"]
[bg storage="pharmacy.jpg" time="600"]
[chara_show name="yakuzaishi"]
#薬剤師
「いらっしゃいませ。どんな症状ですか？」[p]

*symptom
[cm]
[win_system]
#
なんて答える？[r]
[glink color="aruka_choice" size="24" width="520" x="380" y="192" text="すごくパパって感じです" target="*papakan"]
[glink color="aruka_choice" size="24" width="520" x="380" y="268" text="せきが出て、お熱もあります" target="*answer"]
[s]

*papakan
[cm]
[win_talk]
#薬剤師
「……すごくパパって感じ、ですか」[p]
#アルカ
「じゃなくて！　ちゃんと言います！」[p]
[jump target="*symptom"]

*answer
[cm]
[win_talk]
#アルカ
「せきが出て、お熱もあって……つらそうなんです」[p]
#薬剤師
「よくわかりました。お父さんに合うお薬をご用意しますね」[p]
#
アルカちゃんは今度こそ、薬剤師さんの説明を最後までしっかり聞きました。[p]
#アルカ
「あと……ラムネもひとつください！」[p]
[chara_hide name="yakuzaishi" time="300"]
[bg storage="home.jpg" time="600"]
[chara_show name="papa" face="default"]
#
あとは、このお薬をお父さんに届けるだけです。[p]

*dice
[cm]
[bgm_dice]
[win_system]
#
LAST DICE：おつかい判定[r]
お薬を、お父さんに届けられるか？[r]
現在のSAN値：[emb exp="f.san"] / 100[r]
[glink color="aruka_choice" size="24" width="520" x="380" y="230" text="ダイスを振る（1D100）" target="*roll"]
[s]

*roll
[cm]
[win_system]
[dice_roll]
; どの出目でも先へ進む（ファンブルしても猫が助けてくれる）
[dice_result ok="*tadaima" ng="*tadaima" crit="アルカちゃん、完璧な着地！" fumble="つまずいた！　……けど、猫が支えてくれた！"]
[jump target="*tadaima"]

*tadaima
[cm]
[win_talk]
[bgm_after]
[eval exp="f.san = 100"]
#アルカ
「パパ、お薬買ってきたよ！」[p]
#お父さん
「おお、アルカ……その、なんだ……早かったな」[p]
#アルカ
「ううん。すっごく、すっごく長かったよ」[p]
#
お父さんはお薬を飲んで、ぐっすり眠りました。[p]
そして次の朝――[p]
[chara_fx name="papa" fx="sparkle"]
[chara_fx name="papa" fx="jump" wait="900"]
#お父さん
「その、なんだ……すっかり元気になったぞ……アルカのおかげだ」[p]
「迷わずに行けて……まあ、えらかったな」[p]
#アルカ
「……いっぱい迷ったよ」[p]
「いっぱい迷ったから、まっすぐ帰ってこられたんだ」[p]
#
ふたりは、ラムネを半分こして食べました。[p]
#お父さん
「まあ、なんだ……元気が出る味だな」[p]
[chara_fx name="aruka" fx="jump"]
#アルカ
「でしょ？　プラシーボ効果だよ！」[p]
#
こうして、アルカちゃんの長い長いおつかいは、ようやく終わったのでした。[p]
[chara_fx name="aruka" fx="sparkle"]
[chara_fx name="papa" fx="sparkle" wait="900"]
#アルカ
「パパ、ただいま！」[p]
#お父さん
「おかえり、アルカ」[p]
#
……と、そのときです。[p]
[layopt layer="1" visible="true"]
[image layer="1" name="gold_die" folder="image" storage="ui/gold_die.png" left="555" top="133"]
[playse storage="se_gold.ogg"]
[wait time="1300"]
[eval exp="sf.aruka_gold = true"]
空から、金色に輝くダイスが降ってきました！[p]
#アルカ
「わっ、なにこれ！　きれい……！」[p]
#
ダイスには、小さな文字でこう書かれています。[p]
『好きな目が出せます』[p]
#アルカ
「……えっ、ズルじゃん」[p]

*gold
[cm]
[win_system]
; カード（340,78 / 600x352）の中に 見出し・ダイス・ボタン2つ を並べる
[image layer="1" name="gold_card" folder="image" storage="ui/gold_card.png" left="330" top="68" zindex="0" time="250"]
[ptext face="ArukaMaru" layer="1" name="gold_card" x="340" y="98" width="600" align="center" size="26" bold="bold" color="0xc98a12" text="金のダイスを手に入れた！"]
#
どうする？[r]
[glink color="aruka_true" size="24" width="260" x="368" y="338" text="振ってみる" target="*cheat"]
[glink color="aruka_choice" size="24" width="260" x="652" y="338" text="しまっておく" target="*end14"]
[s]

*end14
[cm]
[win_talk]
[free layer="1" name="gold_card"]
[free layer="1" name="gold_die" time="300"]
#アルカ
「……今日はもう、これで十分！」[p]
#
アルカちゃんは金のダイスを、引き出しの奥にそっとしまいました。[p]
[cm]
[end_screen type="後日談 14" title="ただいま" color="0xe0a526"]
[glink color="aruka_choice" size="24" width="360" x="260" y="455" text="ダイスを拾うところへ" target="*back_gold"]
[glink color="aruka_choice" size="24" width="360" x="660" y="455" text="タイトルへ" target="*to_title"]
[s]

*back_gold
[end_clear]
[cm]
[chara_hide_all time="0"]
[eval exp="f.san = 100"]
[bgm_after]
[bg storage="home.jpg" time="0"]
[chara_show name="aruka" time="300"]
[chara_show name="papa" face="default" time="300"]
[layopt layer="1" visible="true"]
[image layer="1" name="gold_die" folder="image" storage="ui/gold_die.png" left="555" top="133"]
[wait time="1000"]
[jump target="*gold"]

*cheat
; ---- CHEAT END 15｜ぜんぶ思いのまま ----
[cm]
[win_talk]
#アルカ
「一回だけ！　一回だけだから！」[p]
[free layer="1" name="gold_card"]
[free layer="1" name="gold_die" time="300"]
[cm]
[bgm_dice]
[win_system]
#
CHEAT DICE：なんでも判定[r]
どんな目でも、アルカちゃんの思いのまま！[r]
[gold_picker ok="*cheat_roll"]
[s]

*cheat_roll
[cm]
[win_system]
[eval exp="f.aruka_cheat = true; if (!sf.aruka_ends) sf.aruka_ends = {}; f.aruka_got14 = !sf.aruka_ends['14']; sf.aruka_ends['14'] = 1"]
[dice_roll]
#
出目：[emb exp="f.aruka_dice"][r]
チート成功！　世界が、アルカちゃんの言いなりになった！[p]
[dice_clear]
[cm]
[win_talk]
[ramune_rain]
#
空から、ラムネが[emb exp="f.aruka_dice"]個降ってきました！[p]
[chara_fx name="aruka" fx="jump"]
#アルカ
「ほんとに[emb exp="f.aruka_dice"]個！　すごい！　プラシーボ祭りだー！」[p]
[eval exp="f.san = 999"]
[chara_fx name="aruka" fx="glow"]
[chara_fx name="aruka" fx="sparkle" wait="3300"]
#
ついでに、SAN値も999になりました。[p]
#アルカ
「なっっっっっっっが！！！！」[p]
#お父さん
「アルカ……その、なんだ……ズルは、よくないんじゃないか」[p]
#アルカ
「ズルじゃないよ、パパ。仕様だよ！」[p]
#お父さん
「仕様ならしようがないな……」[p]
#
こうしてアルカちゃんは、もう二度とダイスに泣かされることはありませんでした。[p]
#アルカ
「次は、なんの目にしよっかなー！」[p]
[chara_fx name="aruka" fx="clear"]
[cm]
[bgm_sky]
[end_screen type="CHEAT END 15" title="ぜんぶ思いのまま" color="0xe0a526"]
[ptext face="ArukaMaru" layer="2" name="end_ui" x="0" y="420" width="1280" align="center" size="20" bold="bold" color="0xc98a12" text="&f.aruka_got14?'エンド14「ただいま」も回収しました！　本編で「金のダイス」が使えます':'本編のダイスで「金のダイス」が使えます。1や100を出すと……？'"]
[glink color="aruka_choice" size="24" width="360" x="260" y="475" text="ダイスを拾うところへ" target="*back_gold"]
[glink color="aruka_choice" size="24" width="360" x="660" y="475" text="タイトルへ" target="*to_title"]
[s]

*to_title
[end_clear]
[cm]
[chara_hide_all time="0"]
[jump storage="aruka_title.ks" target="*title"]
