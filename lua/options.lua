-- Set leader key BEFORE loading plugins
vim.g.mapleader = ","

-- macOS caps Unix socket paths at 104 bytes; the default $TMPDIR-based run dir
-- plus a long username pushes plugin RPC sockets (fzf-lua) over it and
-- serverstart() fails with "invalid argument". Use a short run dir instead.
if not vim.env.XDG_RUNTIME_DIR and vim.fn.has("mac") == 1 then
  local run_dir = "/tmp/nvim-" .. (vim.env.USER or "run")
  vim.fn.mkdir(run_dir, "p", tonumber("700", 8))
  vim.env.XDG_RUNTIME_DIR = run_dir
end

-- Enable true color support
vim.opt.termguicolors = true

-- mode is shown in our statusline
vim.o.showmode = false
-- ruler is integrated in our statusline
vim.opt.ruler = false
-- global statusline (one statusline for all windows)
vim.o.laststatus = 3
-- fast update times - what's not to like
vim.opt.updatetime = 50

-- Tab set to two spaces

vim.opt.shiftwidth = 2
vim.opt.softtabstop = 2
vim.opt.expandtab = true
vim.opt.smartindent = true
vim.opt.smartcase = true
vim.opt.ignorecase = true

-- display line numbers
vim.opt.number = true

-- sane undo config
vim.opt.swapfile = false
vim.opt.backup = false
vim.opt.undodir = os.getenv('HOME') .. '/.vim/undodir'
vim.opt.undofile = true

-- search
vim.opt.incsearch = true
vim.opt.hlsearch = true

-- disable line wrapping
vim.opt.wrap = false

-- keep 20 rows always visible when scrolling
vim.opt.scrolloff = 20

-- always display sign column
vim.opt.signcolumn = 'yes'

-- login shell
vim.opt.shell = 'zsh --login'

-- Float/panel transparency lives in one place: plugins/colorscheme.lua
-- (rose-pine highlight_groups + its ColorScheme autocmd)

