return {
  "antosha417/nvim-lsp-file-operations",
  -- nvim-tree already depends on this plugin; listing it here too made the
  -- dependency circular
  dependencies = {
    "nvim-lua/plenary.nvim",
  },
  config = function()
    require("lsp-file-operations").setup()
  end,
}
