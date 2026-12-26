-- BlueArchive: tokyonight を土台にした雰囲気検証用のカラースキーム
-- 方向性が固まったら tokyonight から独立させる前提の仮実装。

-- 透過の設定（変更後に :colorscheme bluearchive で反映）
-- sidebars / floats は "transparent" | "dark" | "normal"
-- ファイルツリー（snacks explorer）も内部はフローティングウィンドウなので floats で決まる
local transparency = {
  transparent = true, -- エディタ本体
  sidebars = "dark", -- trouble、which-key など
  floats = "normal", -- フローティングウィンドウ（ファイルツリー、ファイル検索、通知など）
}

-- :colorscheme bluearchive を再実行したとき、編集したパレットが反映されるよう読み直す
for _, mod in ipairs({ "bluearchive.palette", "bluearchive.highlights" }) do
  package.loaded[mod] = nil
end

-- 注意: tokyonight の非公開 API（tokyonight.colors.styles）に独自スタイルを登録している。
-- tokyonight の更新で動かなくなる可能性がある。
require("tokyonight.colors").styles.bluearchive = function()
  return vim.deepcopy(require("bluearchive.palette"))
end

require("tokyonight").load({
  style = "bluearchive",
  cache = false, -- 検証中は毎回パレットから生成する
  transparent = transparency.transparent,
  styles = {
    sidebars = transparency.sidebars,
    floats = transparency.floats,
  },
  on_highlights = require("bluearchive.highlights"),
})

vim.g.colors_name = "bluearchive"
