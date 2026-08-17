
-- 🎭 Startup joke popup with noice
local shown_startup_joke = false

local function display_joke(result)
  -- Parse JSON manually (simple approach)
  local joke = result:match('"joke"%s*:%s*"([^"]+)"')

  if not joke then
    vim.notify("No joke today... you ARE the joke! 😂", vim.log.levels.INFO)
    return
  end

  -- Unescape JSON strings
  joke = joke:gsub("\\n", " "):gsub('\\"', '"'):gsub("\\/", "/")

  -- Check if noice is loaded
  local noice_ok, noice = pcall(require, "noice")
  if noice_ok and noice.notify then
    noice.notify("🎭 " .. joke, "info", {
      title = "Dad Joke of the Day",
      timeout = 8000,
    })
  else
    -- Fallback to regular notify
    vim.notify("🎭 Dad Joke: " .. joke, vim.log.levels.INFO)
  end
end

local function show_startup_joke()
  if shown_startup_joke then
    return
  end
  shown_startup_joke = true

  -- Fetch async so a slow/absent network can never block startup
  vim.system(
    { "curl", "-s", "--max-time", "3", "-H", "Accept: application/json", "https://icanhazdadjoke.com/" },
    { text = true },
    function(out)
      if out.code ~= 0 or not out.stdout or out.stdout == "" then
        return
      end
      vim.schedule(function()
        display_joke(out.stdout)
      end)
    end
  )
end

-- Show joke on VimEnter
vim.api.nvim_create_autocmd("VimEnter", {
  once = true,
  callback = show_startup_joke,
})
