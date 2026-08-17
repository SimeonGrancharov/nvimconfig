return {
  -- maintained fork of norcalli/nvim-colorizer.lua (the original is
  -- unmaintained and uses vim.tbl_flatten, removed in nvim 0.13)
  "catgoose/nvim-colorizer.lua",
  event = { "BufReadPre", "BufNewFile" },
  opts = {
    filetypes = { "*" },
  },
}
