return {
  "stevearc/conform.nvim",
  config = function()
    require("conform").setup({
      formatters_by_ft = {
        lua = { "stylua" },
        python = { "isort", "black" },
        rust = { "rustfmt", lsp_format = "fallback" },
        css = { "oxfmt", "prettier", stop_after_first = true },
        scss = { "oxfmt", "prettier", stop_after_first = true },
        sass = { "oxfmt", "prettier", stop_after_first = true },
        javascript = { "oxfmt", "prettier", stop_after_first = true },
        typescript = { "oxfmt", "prettier", stop_after_first = true },
        javascriptreact = { "oxfmt", "prettier", stop_after_first = true },
        typescriptreact = { "oxfmt", "prettier", stop_after_first = true },
        json = { "oxfmt", "prettier", stop_after_first = true },
        jsonc = { "oxfmt", "prettier", stop_after_first = true },
        astro = { "oxfmt", "prettier", stop_after_first = true },
        markdown = { "oxfmt", "prettier", stop_after_first = true },
      },
      -- prettier on a cold daemon / big file can exceed conform's 1s default
      default_format_opts = {
        timeout_ms = 3000,
      },
    })

    vim.api.nvim_create_autocmd("BufWritePre", {
      group = vim.api.nvim_create_augroup("conform_format_on_save", { clear = true }),
      callback = function(args)
        require("conform").format({ bufnr = args.buf })
      end,
    })
  end,
}
