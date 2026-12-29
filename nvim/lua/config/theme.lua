-- E-ink gruvbox: warm paper, faded ink. Same palette as kitty's
-- light-theme.auto.conf / dark-theme.auto.conf.
--
-- nvim asks kitty for its background color on startup, and again whenever
-- kitty reports a light/dark switch. It then sets 'background' and reloads
-- the colorscheme. The ColorSchemePre hook below swaps in the matching
-- palette right before each reload.
--
-- gruvbox.nvim reuses palette keys across modes (light1 is the dark-mode
-- text and a light-mode background), so each mode gets a full table with
-- the same keys.

-- Syntax colors: the same as kitty's color1-6 (plus orange) in each mode.
-- Muted, but each hue also differs in lightness so neighbours stay easy to
-- tell apart in thin text.
-- red, green, yellow, blue, purple, aqua, orange
local ink = {
  dark = { "#d87972", "#a5b86a", "#e0b85c", "#73abbf", "#d08dac", "#82c1a6", "#e29668" },
  light = { "#a03f3c", "#677329", "#967318", "#316c81", "#8e4d73", "#3b7d64", "#a85721" },
}

local function hues(prefix, c)
  local names = { "red", "green", "yellow", "blue", "purple", "aqua", "orange" }
  local t = {}
  for i, name in ipairs(names) do
    t[prefix .. "_" .. name] = c[i]
  end
  return t
end

-- Backgrounds for diff lines, with the _hard/_soft contrast variants.
local function diff(prefix, red, green, aqua)
  local t = {}
  for name, hex in pairs({ red = red, green = green, aqua = aqua }) do
    for _, suffix in ipairs({ "", "_hard", "_soft" }) do
      t[prefix .. "_" .. name .. suffix] = hex
    end
  end
  return t
end

local dark_diff = diff("dark", "#473d3c", "#404038", "#3b413b")
local light_diff = diff("light", "#e2d8ca", "#dddac6", "#d8dbc9")

local palettes = {
  dark = vim.tbl_extend(
    "force",
    {
      dark0_hard = "#222222",
      dark0 = "#282828",
      dark0_soft = "#313030",
      dark1 = "#3a3837",
      dark2 = "#4d4a48",
      dark3 = "#625d59",
      dark4 = "#77706b",
      light0_hard = "#e3dcca",
      light0 = "#e3dcca",
      light0_soft = "#e3dcca",
      light1 = "#cdc5b6",
      light2 = "#bab2a5",
      light3 = "#a29a90",
      light4 = "#8c847d",
      gray = "#8c847d",
    },
    -- dark mode draws syntax with bright_*, :terminal with neutral_*
    hues("bright", ink.dark),
    hues("neutral", ink.dark),
    hues("faded", ink.light),
    dark_diff,
    light_diff
  ),
  light = vim.tbl_extend(
    "force",
    {
      dark0_hard = "#282828",
      dark0 = "#282828",
      dark0_soft = "#282828",
      dark1 = "#3b3837",
      dark2 = "#4d4a48",
      dark3 = "#625d59",
      dark4 = "#787069",
      light0_hard = "#f7f5ec",
      light0 = "#f2efe0",
      light0_soft = "#eae5d7",
      light1 = "#eae5d7",
      light2 = "#e1dcce",
      light3 = "#cbc5b9",
      light4 = "#a29a90",
      gray = "#77706b",
    },
    -- light mode draws syntax with faded_*, :terminal with neutral_*
    hues("bright", ink.dark),
    hues("neutral", ink.light),
    hues("faded", ink.light),
    dark_diff,
    light_diff
  ),
}

vim.api.nvim_create_autocmd("ColorSchemePre", {
  pattern = "gruvbox",
  callback = function()
    require("gruvbox").setup({
      contrast = "",
      palette_overrides = palettes[vim.o.background] or palettes.dark,
    })
  end,
})

vim.cmd.colorscheme("gruvbox")

-- The one loud color: kitty's active tab and the Search poster use it too.
local signal = { bg = "#d4f03c", fg = "#222222" }

-- lualine's "auto" theme picks its own stock gruvbox theme by name, so build
-- one from the e-ink palette and rebuild it whenever the colorscheme reloads.
local statusline = {
  dark = { paper = "#282828", bar = "#3a3837", block = "#4d4a48", ink = "#cdc5b6", dim = "#8c847d", accents = ink.dark },
  light = { paper = "#f2efe0", bar = "#eae5d7", block = "#e1dcce", ink = "#3b3837", dim = "#787069", accents = ink.light },
}

local function lualine_theme()
  local s = statusline[vim.o.background] or statusline.dark
  local function mode(bg, fg)
    return {
      a = { bg = bg, fg = fg or s.paper, gui = "bold" },
      b = { bg = s.block, fg = s.ink },
      c = { bg = s.bar, fg = s.dim },
    }
  end
  return {
    normal = mode(signal.bg, signal.fg),
    insert = mode(s.accents[4]),
    visual = mode(s.accents[3]),
    replace = mode(s.accents[1]),
    command = mode(s.accents[2]),
    inactive = {
      a = { bg = s.bar, fg = s.dim },
      b = { bg = s.bar, fg = s.dim },
      c = { bg = s.bar, fg = s.dim },
    },
  }
end

-- Short uppercase labels: "N", "THEME.LUA", "L:042". Branch keeps its case.
local function initial(mode)
  return mode:sub(1, 1)
end

local function line_label()
  return ("L:%03d"):format(vim.fn.line("."))
end

local function setup_lualine()
  require("lualine").setup({
    options = {
      component_separators = "",
      section_separators = "",
      theme = lualine_theme(),
    },
    sections = {
      lualine_a = { { "mode", fmt = initial } },
      lualine_b = { "branch", "diff", "diagnostics" },
      lualine_c = { { "filename", fmt = string.upper } },
      lualine_x = { { "encoding", fmt = string.upper }, "fileformat", { "filetype", fmt = string.upper } },
      lualine_y = { "progress" },
      lualine_z = { line_label },
    },
    inactive_sections = {
      lualine_c = { { "filename", fmt = string.upper } },
      lualine_x = { line_label },
    },
  })
end

setup_lualine()
vim.api.nvim_create_autocmd("ColorScheme", { pattern = "gruvbox", callback = setup_lualine })
