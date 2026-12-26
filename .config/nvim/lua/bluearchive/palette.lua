-- BlueArchive パレット（tokyonight の Palette 形式）
-- 色の出典は VS Code の BlueArchive テーマ（hide2211.bluearchivetheme）。
-- tokyonight が要求するキーを漏らさないよう、storm のパレットを土台に上書きする。
-- ここの色は UI と構文の両方に効く。構文だけの調整は highlights.lua で行う。

local base = vim.deepcopy(require("tokyonight.colors.storm"))

---@type Palette
return vim.tbl_deep_extend("force", base, {
  -- 背景
  bg = "#092838", -- editor.background
  bg_dark = "#001f2e", -- panel.background（サイドバー・ポップアップ・ステータスライン）
  bg_dark1 = "#00161f",
  bg_highlight = "#133240", -- editor.lineHighlightBackground (#ffffff0A) を bg に合成した色

  -- 前景
  fg = "#ffffff", -- editor.foreground
  fg_dark = "#81dcff", -- sideBar.foreground
  fg_gutter = "#1f5a78", -- 控えめな UI 要素（行番号は highlights.lua で別途指定）
  comment = "#c1eaff", -- comment
  dark3 = "#4f7f99",
  dark5 = "#6fa3bf",
  terminal_black = "#2a4a5c",

  -- 青系（UI のアクセントに多用される）
  blue = "#29b8ff", -- editorCursor / editorInfo
  blue0 = "#0083c4", -- editor.selectionBackground（選択・検索の背景の元）
  blue1 = "#4ccdff", -- support.function
  blue2 = "#29b8ff",
  blue5 = "#ffffff", -- keyword.operator
  blue6 = "#4ccdff", -- string.regexp
  blue7 = "#005077", -- tab.activeBackground
  cyan = "#90eeff", -- variable

  -- その他
  green = "#74d374", -- entity.name.type
  green1 = "#90eeff",
  green2 = "#0dbc79", -- terminal.ansiGreen
  magenta = "#ff82fd", -- keyword
  magenta2 = "#bd2dff", -- editor.findMatchBackground
  purple = "#ff82fd", -- keyword（tokyonight の @keyword は purple を使う）
  orange = "#ffa759", -- string
  red = "#f75e3f", -- editorError
  red1 = "#f75e3f",
  teal = "#a1ffce", -- constant.numeric
  yellow = "#ffd100", -- editorWarning

  git = {
    add = "#81b88b", -- gitDecoration.addedResourceForeground
    change = "#e2c08d", -- gitDecoration.modifiedResourceForeground
    delete = "#c74e39", -- gitDecoration.deletedResourceForeground
  },
})
