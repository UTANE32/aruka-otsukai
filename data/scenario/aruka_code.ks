; アルカちゃんのおつかい セーブコードの続きから
; コードから作ったセーブをロードすると、aruka.ks の *start で準備を済ませたあとにここへ来る。
; tf.aruka_go（aruka_code.js が入れる）の場所へ、「やり直す」と同じしくみで場面を組み立て直してジャンプする

*resume
[iscript]
var go = tf.aruka_go; tf.aruka_go = null;
f.cp_label = go.label; f.cp_san = go.san; f.cp_bonus = go.bonus; f.cp_guard = go.guard;
f.san = go.san; f.aruka_hud = true; f.aruka_pick = 0; f.aruka_dice = 0; f.aruka_bonus = 0; f.aruka_guard = false; f.aruka_angel0 = false; f.aruka_cost = 0;
[endscript]
[jump storage="aruka_after.ks" target="*true" cond="f.cp_label == '*after'"]
[jump storage="aruka.ks" target="*start" cond="f.cp_label == '*start'"]
[jump storage="aruka.ks" target="*retry"]
