return {
  "SimeonGrancharov/react-compiler-marker",
  branch = "feat/implement-diagnostics-in-lsp",

  -- Load only when one of its commands is run (e.g. :RCMStart)
  cmd = { "RCMStart", "RCMActivate", "RCMToggle", "RCMCheck", "RCMPreview", "RCMStatus" },
  keys = {
    { "<leader>rc", "<cmd>RCMStart<cr>", desc = "React Compiler Marker: Start" },
  },

  build = "npm install && BUILD_TARGET=nvim node esbuild.js --production && cp -r packages/nvim-client/lua packages/nvim-client/plugin packages/nvim-client/server .",

  opts = {},
}
