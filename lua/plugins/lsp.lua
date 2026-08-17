return {
  {
    "williamboman/mason.nvim",
    config = function()
      require('mason').setup({
        ensure_installed = {
          'prettier',
          'prettierd'
        }
      })
    end,
  },
  {
    "williamboman/mason-lspconfig.nvim",
    dependencies = { "williamboman/mason.nvim" },
    config = function()
      require('mason-lspconfig').setup({
        -- ts_ls stays installed but must not auto-start: typescript is served
        -- by the repo's native TS 7 LSP (tsc --lsp), see the 'tsc' config below
        automatic_enable = {
          exclude = { 'ts_ls' },
        },
        ensure_installed = {
          'eslint',
          'html',
          'lua_ls',
          'cssls',
          'yamlls',
        },
      })
    end,
  },
  {
    "neovim/nvim-lspconfig",
    dependencies = {
      "williamboman/mason-lspconfig.nvim",
      "hrsh7th/cmp-nvim-lsp",
    },
    config = function()
      -- Setup custom UI overrides
      require('utils.ui').setup()

      -- LSP keymaps
      local on_attach = function(client, bufnr)
        local opts = { buffer = bufnr, remap = false }

        vim.keymap.set("n", "gd", function() vim.lsp.buf.definition() end, opts)
        vim.keymap.set("n", "K", function() vim.lsp.buf.hover() end, opts)
        vim.keymap.set("n", "<leader>vws", function() vim.lsp.buf.workspace_symbol() end, opts)
        vim.keymap.set("n", "<leader>vd", function() vim.diagnostic.open_float() end, opts)
        vim.keymap.set("n", "[d", function() vim.diagnostic.jump({ count = 1 }) end, opts)
        vim.keymap.set("n", "]d", function() vim.diagnostic.jump({ count = -1 }) end, opts)
        vim.keymap.set("n", "<leader>gr", function() vim.lsp.buf.references() end, opts)
        vim.keymap.set("i", "<C-h>", function() vim.lsp.buf.signature_help() end, opts)
        vim.keymap.set('n', '<leader>rn', function() vim.lsp.buf.rename() end, opts)
        vim.keymap.set('n', '<leader>ca', function() vim.lsp.buf.code_action() end, opts)

      end

      -- Configure completion capabilities
      local cmp_capabilities = require('cmp_nvim_lsp').default_capabilities()

      -- Setup LspAttach autocmd for keymaps
      vim.api.nvim_create_autocmd('LspAttach', {
        callback = function(args)
          local client = vim.lsp.get_client_by_id(args.data.client_id)
          if client then
            on_attach(client, args.buf)
          end
        end,
      })

      -- Set default capabilities for all servers
      vim.lsp.config['*'] = {
        capabilities = cmp_capabilities,
      }

      -- Custom configs for specific servers
      vim.lsp.config.lua_ls = vim.tbl_deep_extend('force', vim.lsp.config.lua_ls or {}, {
        settings = {
          Lua = {
            diagnostics = {
              globals = { 'vim' },
            },
          },
        },
      })

      -- Native TypeScript 7 LSP (tsc --lsp). The stock lspconfig cmd resolves
      -- <root_dir>/node_modules/.bin/tsc, so the repo's own TS version is used.
      -- The stock lspconfig tsc config enables inlay hints; keep them off so
      -- inlay hints (enabled per-buffer by react-compiler-marker) only show
      -- the react-compiler markers, not type annotations. lspconfig moved the
      -- settings namespace from `typescript` to `js/ts` (commit fbaef615), so
      -- set the disables under both keys to survive plugin updates either way.
      local tsc_disabled_inlay_hints = {
        parameterNames = { enabled = 'none' },
        parameterTypes = { enabled = false },
        variableTypes = { enabled = false },
        propertyDeclarationTypes = { enabled = false },
        functionLikeReturnTypes = { enabled = false },
        enumMemberValues = { enabled = false },
      }

      vim.lsp.config.tsc = vim.tbl_deep_extend('force', vim.lsp.config.tsc or {}, {
        settings = {
          typescript = {
            preferences = {
              importModuleSpecifier = 'non-relative',
            },
            inlayHints = tsc_disabled_inlay_hints,
          },
          ['js/ts'] = {
            inlayHints = tsc_disabled_inlay_hints,
            -- newer lspconfig also enables these by default; keep them off
            referencesCodeLens = { enabled = false },
            implementationsCodeLens = { enabled = false },
          },
        },
      })

      -- Configure pylsp (Python LSP Server with Jedi)
      vim.lsp.config.pylsp = vim.tbl_deep_extend('force', vim.lsp.config.pylsp or {}, {
        settings = {
          pylsp = {
            plugins = {
              jedi = {
                extra_paths = { '.' },
                environment = vim.fn.getcwd() .. '/.venv/bin/python',
              },
              pylint = { enabled = false },
              pyflakes = { enabled = false },
              pycodestyle = { enabled = false },
              mccabe = { enabled = false },
            },
          },
        },
      })

      vim.lsp.config.yamlls = vim.tbl_deep_extend('force', vim.lsp.config.yamlls or {}, {
        settings = {
          yaml = {
            schemaStore = {
              enable = true,
              url = 'https://www.schemastore.org/api/json/catalog.json',
            },
            schemas = {
              ['https://json.schemastore.org/github-workflow.json'] = '/.github/workflows/*',
              ['https://json.schemastore.org/github-action.json'] = '/.github/actions/*/action.yml',
            },
            validate = true,
            hover = true,
            completion = true,
          },
        },
      })

      -- Prefer the repo's own oxlint over Mason's copy. The stock lspconfig cmd
      -- only checks <root_dir>/node_modules/.bin, which misses hoisted binaries
      -- in pnpm monorepos (root_dir resolves to the app, oxlint lives at the
      -- workspace root), so walk upward through every ancestor before falling
      -- back to PATH (Mason).
      vim.lsp.config.oxlint = vim.tbl_deep_extend('force', vim.lsp.config.oxlint or {}, {
        cmd = function(dispatchers, config)
          local cmd = 'oxlint'
          if (config or {}).root_dir then
            for dir in vim.fs.parents(vim.fs.joinpath(config.root_dir, '_')) do
              local local_cmd = vim.fs.joinpath(dir, 'node_modules', '.bin', 'oxlint')
              if vim.fn.executable(local_cmd) == 1 then
                cmd = local_cmd
                break
              end
            end
          end
          return vim.lsp.rpc.start({ cmd, '--lsp' }, dispatchers)
        end,
      })

      -- Enable all servers
      for _, server in ipairs({ 'lua_ls', 'tsc', 'pylsp', 'cssls', 'html', 'eslint', 'css_variables', 'cssmodules_ls', 'somesass_ls', 'oxlint', 'yamlls' }) do
        vim.lsp.enable(server)
      end

      -- Floating window styling
      vim.api.nvim_set_hl(0, "NormalFloat", {
        bg = "#32302f",
        fg = "#d5c4a1"
      })

      vim.api.nvim_set_hl(0, "FloatBorder", {
        bg = "#32302f",
        fg = "#bdae93"
      })

      vim.api.nvim_set_hl(0, "FloatTitle", {
        bg = "#32302f",
        fg = "#fb4934",
        bold = true
      })

      -- Override vim's default floating window creation
      local orig_util_open_floating_preview = vim.lsp.util.open_floating_preview

      function vim.lsp.util.open_floating_preview(contents, syntax, opts, ...)
        opts = opts or {}
        opts.border = opts.border or "rounded"
        opts.max_width = opts.max_width or 80
        opts.max_height = opts.max_height or 20
        return orig_util_open_floating_preview(contents, syntax, opts, ...)
      end
    end,
  },
  {
    "hrsh7th/nvim-cmp",
    dependencies = {
      "hrsh7th/cmp-nvim-lsp",
      "L3MON4D3/LuaSnip",
      "onsails/lspkind.nvim",
    },
    config = function()
      local cmp = require('cmp')
      local cmp_select = { behavior = cmp.SelectBehavior.Select }

      cmp.setup({
        -- Without an expander, snippet-bearing LSP completions insert raw
        -- $1 placeholders into the buffer
        snippet = {
          expand = function(args)
            require('luasnip').lsp_expand(args.body)
          end,
        },
        formatting = {
          format = function(entry, vim_item)
            vim_item = require('lspkind').cmp_format({ mode = 'symbol_text', maxwidth = 50 })(entry, vim_item)
            return require('tailwindcss-colorizer-cmp').formatter(entry, vim_item)
          end,
        },
        window = {
          completion = cmp.config.window.bordered({
            border = 'rounded',
            winhighlight = 'Normal:Normal,FloatBorder:FloatBorder,CursorLine:Visual,Search:None',
          }),
          documentation = cmp.config.window.bordered({
            border = 'rounded',
            winhighlight = 'Normal:Normal,FloatBorder:FloatBorder,CursorLine:Visual,Search:None',
          }),
        },
        mapping = {
          ['<C-k>'] = cmp.mapping.select_prev_item(cmp_select),
          ['<C-j>'] = cmp.mapping.select_next_item(cmp_select),
          ['<Tab>'] = cmp.mapping.confirm({ select = true }),
          ["<C-c>"] = cmp.mapping.complete(),
        },
        sources = {
          { name = 'nvim_lsp' },
        },
      })
    end,
  },
  {
    "roobert/tailwindcss-colorizer-cmp.nvim",
    config = function()
      require("tailwindcss-colorizer-cmp").setup({
        color_square_width = 2,
      })
    end,
  },
}
