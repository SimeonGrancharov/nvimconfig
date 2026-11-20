return {
  "stevearc/conform.nvim",
  config = function()
    local util = require("conform.util")

    require("conform").setup({
      formatters = {
        -- Vite+ projects keep the oxfmt config in vite.config.ts `fmt`, which bare oxfmt can't read
        vp_fmt = {
          command = util.from_node_modules("vp"),
          args = { "fmt", "--stdin-filepath", "$FILENAME" },
          cwd = util.root_file({ "vite.config.ts", "vite.config.mts", "vite.config.js" }),
          require_cwd = true,
          condition = function(_, ctx)
            return #vim.fs.find("node_modules/.bin/vp", { upward = true, path = ctx.dirname }) > 0
          end,
        },
      },
      formatters_by_ft = {
        lua = { "stylua" },
        python = { "isort", "black" },
        rust = { "rustfmt", lsp_format = "fallback" },
        -- kotlin-lsp formats with IntelliJ's code style
        kotlin = { lsp_format = "prefer" },
        css = { "vp_fmt", "oxfmt", "prettier", stop_after_first = true },
        scss = { "vp_fmt", "oxfmt", "prettier", stop_after_first = true },
        sass = { "vp_fmt", "oxfmt", "prettier", stop_after_first = true },
        javascript = { "vp_fmt", "oxfmt", "prettier", stop_after_first = true },
        typescript = { "vp_fmt", "oxfmt", "prettier", stop_after_first = true },
        javascriptreact = { "vp_fmt", "oxfmt", "prettier", stop_after_first = true },
        typescriptreact = { "vp_fmt", "oxfmt", "prettier", stop_after_first = true },
        json = { "vp_fmt", "oxfmt", "prettier", stop_after_first = true },
        jsonc = { "vp_fmt", "oxfmt", "prettier", stop_after_first = true },
        astro = { "vp_fmt", "oxfmt", "prettier", stop_after_first = true },
        markdown = { "vp_fmt", "oxfmt", "prettier", stop_after_first = true },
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
