local keymap = vim.keymap
local float_term = require("utils.float-term")

-- don't copy to buffer when char is deleted
keymap.set("n", "x", '"_x')

-- split windows
keymap.set("n", "<leader>sh", "<C-w>s")     -- split horizontally
keymap.set("n", "<leader>sv", "<C-w>v")     -- split vertically
keymap.set("n", "<leader>sw", "<C-w>=")     -- make split windows equal width
keymap.set("n", "<leader>sx", ":close<CR>") -- close current window

-- disable arrow keys to force hjkl usage
keymap.set("n", "<Up>", "<Nop>")
keymap.set("n", "<Down>", "<Nop>")
keymap.set("n", "<Left>", "<Nop>")
keymap.set("n", "<Right>", "<Nop>")

keymap.set("i", "<Up>", "<Nop>")
keymap.set("i", "<Down>", "<Nop>")
keymap.set("i", "<Left>", "<Nop>")
keymap.set("i", "<Right>", "<Nop>")

keymap.set("v", "<Up>", "<Nop>")
keymap.set("v", "<Down>", "<Nop>")
keymap.set("v", "<Left>", "<Nop>")
keymap.set("v", "<Right>", "<Nop>")

-- terminal insert mode navigation (exclude fzf buffers)
local function term_nav(dir)
	return function()
		local ft = vim.bo.filetype
		if ft == "fzf" or ft == "FzfLua" then
			local key = "<C-" .. dir .. ">"
			return vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes(key, true, true, true), "n", false)
		end
		vim.cmd("wincmd " .. dir)
	end
end

keymap.set("t", "<C-h>", term_nav("h"))
keymap.set("t", "<C-j>", term_nav("j"))
keymap.set("t", "<C-k>", term_nav("k"))
keymap.set("t", "<C-l>", term_nav("l"))
keymap.set("t", "<Tab><Tab>", "<C-\\><C-n>")

-- disable mouse scrolling
vim.opt.mouse = ""

-- floating terminals
keymap.set("n", "<leader>bt", function() float_term.open("btop") end, { desc = "Open btop" })
keymap.set({"n", "t"}, "<leader>gh", function() float_term.toggle("gh dash") end, { desc = "Toggle gh dash" })

-- focus floating window
keymap.set({"n", "t"}, "<C-f>", function()
  for _, win in ipairs(vim.api.nvim_list_wins()) do
    local config = vim.api.nvim_win_get_config(win)
    if config.relative ~= "" then
      vim.api.nvim_set_current_win(win)
      vim.cmd("startinsert")
      return
    end
  end
end, { desc = "Focus floating window" })

-- comment toggling via neovim's builtin gc operator
-- (replaces the archived nvim-comment plugin; remap=true so gcc/gc resolve)
keymap.set("n", "<leader>c ", "gcc", { remap = true, desc = "Toggle comment" })
keymap.set("v", "<leader>c ", "gc", { remap = true, desc = "Toggle comment" })

-- console.log snippet
keymap.set("n", "<leader>cl", function()
    vim.api.nvim_put({ "console.log('[MONKA]', )" }, "l", true, false)
    vim.cmd("normal! f)i")
end, { desc = "Insert console.log" })
