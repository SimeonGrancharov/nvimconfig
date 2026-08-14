-- Same grid-ratio orientation detection as claudecode.lua: character cells are
-- ~2:1 (tall:wide), so columns/lines is ~4 on a landscape laptop and ~1 on a
-- portrait monitor, independent of font size.
local function is_portrait_screen()
  return vim.o.columns < vim.o.lines * 2.2
end

-- codex.nvim only supports a right-hand vsplit panel, so on portrait screens
-- move the window to the bottom after it opens.
local function apply_panel_orientation()
  local state = require("codex.state")
  if not (state.win and vim.api.nvim_win_is_valid(state.win)) then
    return
  end
  if is_portrait_screen() then
    vim.api.nvim_set_current_win(state.win)
    vim.cmd("wincmd J")
    vim.api.nvim_win_set_height(state.win, math.floor(vim.o.lines * 0.4))
  end
end

local function toggle_codex()
  require("codex").toggle()
  apply_panel_orientation()
end

local function send_selection_to_codex()
  -- Capture the selection before leaving visual mode / moving focus
  local selection = vim.fn.getregion(vim.fn.getpos("v"), vim.fn.getpos("."), { type = vim.fn.mode() })
  vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes("<Esc>", true, false, true), "n", false)

  local codex = require("codex")
  local state = require("codex.state")
  if not (state.win and vim.api.nvim_win_is_valid(state.win)) or not state.job then
    codex.open()
    apply_panel_orientation()
  end
  if not state.job then
    vim.notify("Codex job is not running", vim.log.levels.WARN)
    return
  end

  -- state.job is the terminal channel from termopen(); codex.nvim has no
  -- public send API, so write to the channel directly
  vim.fn.chansend(state.job, table.concat(selection, "\n"))
  vim.api.nvim_set_current_win(state.win)
end

return {
  "johnseth97/codex.nvim",
  lazy = true,
  cmd = { "Codex", "CodexToggle" },
  keys = {
    { "<leader>ax", toggle_codex, desc = "Toggle Codex" },
    { "<leader>ao", send_selection_to_codex, mode = "v", desc = "Send selection to Codex" },
  },
  opts = {
    panel = true, -- right-hand vsplit instead of the floating window
    width = 0.4,
    autoinstall = false, -- codex CLI is already installed via npm
  },
}