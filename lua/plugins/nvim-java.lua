return {
  'nvim-java/nvim-java',
  -- heavy plugin (pulls in nvim-dap + spring-boot); only load for java buffers
  ft = 'java',
  config = function()
    require('java').setup()
    vim.lsp.enable('jdtls')
  end,
}
