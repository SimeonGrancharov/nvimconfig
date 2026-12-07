return {
  "j-hui/fidget.nvim",
  opts = {
    progress = {
      display = {
        progress_ttl = 30, -- drop tasks that never send "end" (tsgo sometimes leaves them dangling)
        progress_icon = { pattern = "dots", period = 1 },
      },
    },
  },
}
