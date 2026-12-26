-- 構文の色を BlueArchive の割り当てに寄せる（tokyonight の on_highlights）
-- パレットだけでは tokyonight の役割（blue = 関数 かつ UI アクセント 等）と衝突する箇所を個別に上書きする。

---@param hl tokyonight.Highlights
---@param c ColorScheme
return function(hl, c)
  local ba = {
    func = "#eadb64", -- entity.name.function
    builtin = "#4ccdff", -- support.function
    string = "#ffa759", -- string
    type = "#74d374", -- entity.name.type / class
    primitive = "#aa80f7", -- storage.type.primitive
    number = "#a1ffce", -- constant.numeric
    variable = "#90eeff", -- variable
    self = "#48b2ff", -- variable.language.self / defaultLibrary
  }

  -- 行番号
  hl.LineNr = { fg = c.blue } -- editorLineNumber.foreground
  hl.CursorLineNr = { fg = c.fg, bold = true } -- editorLineNumber.activeForeground

  -- 関数
  hl.Function = { fg = ba.func }
  hl["@function.builtin"] = { fg = ba.builtin }

  -- 文字列
  hl.String = { fg = ba.string }
  hl.Character = { fg = ba.string }
  hl["@string.escape"] = { fg = ba.builtin }

  -- 型
  hl.Type = { fg = ba.type }
  hl["@type.builtin"] = { fg = ba.primitive }

  -- 定数・数値
  hl.Constant = { fg = ba.number }
  hl.Number = { fg = ba.number }
  hl.Boolean = { fg = ba.number }

  -- 変数・プロパティ
  hl["@variable"] = { fg = ba.variable }
  hl["@variable.member"] = { fg = ba.variable }
  hl["@property"] = { fg = ba.variable }
  hl["@variable.parameter"] = { fg = ba.variable, italic = true }
  hl["@variable.builtin"] = { fg = ba.self }

  -- HTML/JSX のタグ
  hl["@tag"] = { fg = ba.variable }
  hl["@tag.attribute"] = { fg = ba.number }
  -- JSX のコンポーネント（大文字始まりのタグ）。tokyonight は言語別のグループで赤にしているので、型と同じ緑にする
  hl["@tag.tsx"] = { fg = ba.type }
  hl["@tag.javascript"] = { fg = ba.type }

  -- ファイルツリー（snacks explorer）のディレクトリ名
  -- 既定の青は git の差分表示と見分けにくいため、ファイル名と同じ前景色にする
  hl.SnacksPickerDirectory = { fg = c.fg }
end
