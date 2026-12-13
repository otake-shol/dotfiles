-- Rex の設定（https://www.superlogical.com/rex/docs/customize/config.md）
-- 反映: rex config check で確認してから rex config reload（Rex はファイルの変更を監視しない）
-- 既定のショートカットとぶつかるキーは使わない（cmd+k=セッション切替, cmd+r=セッション更新,
-- shift+cmd+enter=ペイン最大化, cmd+up/down=プロンプト移動 は既定のまま使う）

-- リサイズモード: shift+cmd+r で入り、矢印で5%、shift+矢印で15%動かす。= で均等化、Enter/Esc で抜ける
rex.mode("resize", { exclusive = true })
rex.bind("shift+cmd+r", "client.mode.enter", { name = "resize" })
for _, direction in ipairs({ "left", "right", "up", "down" }) do
  rex.bind("resize/" .. direction, "pane.resize", { direction = direction })
  rex.bind("resize/shift+" .. direction, "pane.resize", { direction = direction, amount = 15 })
end
rex.bind("resize/=", "pane.balance")
rex.bind("resize/enter", "client.mode.exit")

-- セッション復元: 権限確認を外して起動した Claude Code は、権限確認を戻して復元する
rex.set("resume.trust.claude.flags.--dangerously-skip-permissions", "drop")
