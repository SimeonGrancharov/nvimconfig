return {
  "folke/which-key.nvim",
  event = "VeryLazy",
  opts = {
    spec = {
      { "<leader>a", group = "AI / Claude" },
      { "<leader>h", group = "Git hunks" },
      { "<leader>s", group = "Splits / context" },
      { "<leader>t", group = "Toggles" },
      { "<leader>v", group = "LSP" },
      { "<leader>x", group = "Trouble" },
    },
  },
  keys = {
    {
      "<leader>?",
      function()
        require("which-key").show({ global = false })
      end,
      desc = "Buffer local keymaps (which-key)",
    },
  },
}
