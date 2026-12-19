local M = {}
local surface = "#E1D6BF"
local foreground = "#42575D"

local function blend(accent, amount, background)
  local channels = {}
  for index = 1, 3 do
    local offset = index * 2
    local fg = tonumber(accent:sub(offset, offset + 1), 16)
    local bg = tonumber(background:sub(offset, offset + 1), 16)
    channels[index] = math.floor(fg * amount + bg * (1 - amount) + 0.5)
  end
  return string.format("#%02x%02x%02x", unpack(channels))
end

function M.options()
  return {
    style = "",
    light_style = "light",
    use_background = true,
    transparent = true,
    on_colors = function(colors)
      if vim.o.background ~= "light" then
        return
      end
      for _, key in ipairs({ "fg", "fg_float", "base0", "base01" }) do
        colors[key] = foreground
      end
      colors.base00 = "#485B60"
      colors.base1 = "#485B60"
      colors.base03 = "#E8DFC9"
      colors.base02 = "#D7CBB0"
      colors.base04 = surface
      colors.bg_highlight = colors.base03
      colors.bg_float = surface
      colors.bg_popup = surface
      colors.bg_sidebar = colors.base03
      colors.bg_statusline = colors.base03
      colors.border = "#8B7B59"
      -- Keep Osaka's semantic roles, with deeper versions of its accent hues.
      local accents = {
        blue = "#17658C", cyan = "#006B65", green = "#526600", yellow = "#795C00",
        orange = "#A13C13", red = "#AD2725", magenta = "#A32663", violet = "#57539C",
      }
      for name, value in pairs(accents) do
        colors[name] = value
        -- Foregrounds need contrast; reference/hint backgrounds need pale tints.
        for _, shade in ipairs({ "300", "500" }) do
          colors[name .. shade] = value
        end
        colors[name .. "700"] = blend(value, 0.14, colors.bg)
        colors[name .. "900"] = blend(value, 0.08, colors.bg)
      end
      colors.error, colors.warning, colors.info, colors.hint, colors.todo =
        colors.red500, colors.yellow500, colors.blue500, colors.cyan500, colors.violet500
    end,
    on_highlights = function(highlights)
      if vim.o.background == "light" then
        local function set(name, value)
          highlights[name] = value
        end
        for _, name in ipairs({ "NormalFloat", "NormalSB", "WhichKeyNormal", "SnacksNormal", "SnacksNormalNC", "SnacksPickerNormal", "SnacksPickerInput", "SnacksPickerList", "SnacksPickerPreview", "SnacksTerminal", "Pmenu", "OsakaTerminal" }) do
          set(name, { fg = foreground, bg = surface })
        end
        set("Comment", { fg = "#485B60", italic = true })
        set("LineNr", { fg = "#795C00" })
        set("CursorLineNr", { fg = "#A13C13", bold = true })
        set("CursorLine", { bg = "#EEE5D1" })
        set("MatchParen", { fg = "#42575D", bg = "#D7CBB0", bold = true })
        set("Visual", { bg = "#CDC0A1" })
        set("VisualNOS", { bg = "#CDC0A1" })
        set("PmenuSel", { fg = "#2E4248", bg = "#CDC0A1", bold = true })
        set("FloatTitle", { fg = foreground, bg = surface, bold = true })
        set("FloatBorder", { fg = "#8B7B59", bg = surface })
        set("WhichKeyBorder", { link = "FloatBorder" })
        set("SnacksPickerBorder", { link = "FloatBorder" })
        for _, name in ipairs({ "TabLine", "TabLineFill", "TabLineSel" }) do
          highlights[name] = vim.tbl_extend("force", highlights[name] or {}, { bg = "NONE" })
        end
      end
      for _, name in ipairs({ "LineNr", "CursorLineNr", "SignColumn", "FoldColumn", "CursorLineSign", "CursorLineFold" }) do
        highlights[name] = vim.tbl_extend("force", highlights[name] or {}, { bg = "NONE" })
      end
    end,
  }
end

function M.sync_terminal_windows()
  local light = vim.g.colors_name == "solarized-osaka" and vim.o.background == "light"
  for _, win in ipairs(vim.api.nvim_list_wins()) do
    local saved = vim.w[win].osaka_terminal_winhighlight
    local terminal = vim.bo[vim.api.nvim_win_get_buf(win)].buftype == "terminal"
    if light and terminal then
      if saved == nil then
        saved = vim.wo[win].winhighlight
        vim.w[win].osaka_terminal_winhighlight = saved
      end
      local mappings = {}
      for mapping in saved:gmatch("[^,]+") do
        if not mapping:match("^Normal:") and not mapping:match("^NormalNC:") then
          table.insert(mappings, mapping)
        end
      end
      vim.list_extend(mappings, { "Normal:OsakaTerminal", "NormalNC:OsakaTerminal" })
      vim.wo[win].winhighlight = table.concat(mappings, ",")
    elseif saved ~= nil then
      vim.wo[win].winhighlight = saved
      vim.w[win].osaka_terminal_winhighlight = nil
    end
  end
end

function M.setup()
  vim.api.nvim_create_autocmd({ "ColorScheme", "TermOpen", "WinEnter", "BufWinEnter" }, {
    group = vim.api.nvim_create_augroup("osaka_terminal_surfaces", { clear = true }),
    callback = function()
      vim.schedule(M.sync_terminal_windows)
    end,
  })
end

return M
