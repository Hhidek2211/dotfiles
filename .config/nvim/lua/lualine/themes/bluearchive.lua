-- lualine の theme = "auto" は colors_name と同名のテーマを探すため、
-- tokyonight の lualine テーマ生成に BlueArchive のスタイルを渡す
return require("lualine.themes._tokyonight").get("bluearchive")
