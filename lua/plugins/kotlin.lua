return {
  "AlexandrosAlexiou/kotlin.nvim",
  ft = { "kotlin" },
  dependencies = { "mason.nvim", "mason-lspconfig.nvim", "trouble.nvim" },
  init = function()
    -- kotlin-lsp is installed outside Mason (its JetBrains download URL 404s),
    -- so point the plugin at the manual install
    vim.env.KOTLIN_LSP_DIR = vim.env.KOTLIN_LSP_DIR or vim.fn.expand("~/.local/share/kotlin-lsp")
  end,
  opts = {},
}
