local M = {}

-- Find project root (where .git lives)
local function find_project_root(start)
  start = vim.fn.fnamemodify(start, ":p")
  while start ~= "/" do
    if vim.loop.fs_stat(start .. "/.git") then
      return start
    end
    start = vim.fn.fnamemodify(start .. "/..", ":p")
  end
  return vim.fn.getcwd()
end

-- Find the "web" root (apps/ + packages/)
local function find_web_root(start)
  start = vim.fn.fnamemodify(start, ":p")
  while start ~= "/" do
    if vim.loop.fs_stat(start .. "/apps") or vim.loop.fs_stat(start .. "/packages") then
      return start
    end
    start = vim.fn.fnamemodify(start .. "/..", ":p")
  end
  return nil
end

local function exists(path)
  return vim.loop.fs_stat(path) ~= nil
end

-- Backend workspaces, relative to the git root, in picker order. Auto-cwd
-- picks the deepest one containing the opened file, so files in api/services
-- land in api/services and everything else under api/ (lib, server...) in api.
local BACKEND_WORKSPACES = {
  { label = "api", path = "api" },
  { label = "services", path = "api/services" },
  { label = "websocket", path = "websocket" },
}

local function is_gradle_module(dir)
  return exists(dir .. "/build.gradle") or exists(dir .. "/build.gradle.kts")
end

-- Sorted subdirectory names of `dir` (optionally filtered)
local function list_subdirs(dir, filter)
  local names = {}
  local handle = vim.loop.fs_scandir(dir)
  if not handle then return names end
  while true do
    local name, entry_type = vim.loop.fs_scandir_next(handle)
    if not name then break end
    if entry_type == "directory" and name:sub(1, 1) ~= "." and (not filter or filter(dir .. "/" .. name)) then
      table.insert(names, name)
    end
  end
  table.sort(names)
  return names
end

-- Build list: root + apps/* + packages/* + gradle builds and their modules
local function collect_workspaces()
  local cwd = vim.fn.getcwd()
  local project_root = find_project_root(cwd):gsub("/$", "")
  local web_root = (find_web_root(cwd) or (project_root .. "/web")):gsub("/$", "")

  local entries = {
    { label = "🏠 root", path = project_root },
  }

  local function add(label, path)
    table.insert(entries, { label = label, path = path })
  end

  for _, name in ipairs(list_subdirs(web_root .. "/apps")) do
    add("🚀 " .. name, web_root .. "/apps/" .. name)
  end
  for _, name in ipairs(list_subdirs(web_root .. "/packages")) do
    add("📦 " .. name, web_root .. "/packages/" .. name)
  end

  -- Backend: curated Gradle workspaces (see BACKEND_WORKSPACES)
  for _, workspace in ipairs(BACKEND_WORKSPACES) do
    local path = project_root .. "/" .. workspace.path
    if is_gradle_module(path) then
      add("☕ " .. workspace.label, path)
    end
  end

  return entries
end

-- ---------------------------------------------------------------------------
-- FZF PICKER
-- ---------------------------------------------------------------------------

function M.pick()
  local fzf = require("fzf-lua")

  local entries = collect_workspaces()
  if #entries == 0 then
    vim.notify("No workspaces found", vim.log.levels.WARN)
    return
  end

  -- Convert to fzf rows
  local fzf_list = {}
  for _, e in ipairs(entries) do
    table.insert(fzf_list, e.label)
  end

  fzf.fzf_exec(fzf_list, {
    prompt = "Workspaces❯ ",
    winopts = { height = 0.4, width = 0.45, row = 0.3 },
    actions = {
      ["default"] = function(selected)
        local label = selected[1]
        for _, e in ipairs(entries) do
          if e.label == label then
            vim.cmd("cd " .. vim.fn.fnameescape(e.path))
            vim.notify("CWD → " .. e.path)

            -- Auto-open the workspace manifest
            for _, manifest in ipairs({ "package.json", "build.gradle.kts", "build.gradle" }) do
              local manifest_path = e.path .. "/" .. manifest
              if exists(manifest_path) then
                vim.cmd("edit " .. vim.fn.fnameescape(manifest_path))
                break
              end
            end

            return
          end
        end
      end,
    },
  })
end

-- Auto-change cwd when switching to a file in a different workspace
local function find_web_workspace_root(filepath)
  local monorepo_root = find_web_root(vim.fn.fnamemodify(filepath, ":p:h"))
  if not monorepo_root then return nil end

  local path = vim.fn.fnamemodify(filepath, ":p:h")

  while path and path ~= "/" and path:find(monorepo_root, 1, true) == 1 do
    local parent = vim.fn.fnamemodify(path, ":h")
    local parent_name = vim.fn.fnamemodify(parent, ":t")

    if parent_name == "apps" or parent_name == "packages" then
      return path
    end

    if parent == path then break end
    path = parent
  end

  return nil
end

local function find_backend_workspace_root(filepath)
  local file_dir = vim.fn.fnamemodify(filepath, ":p:h")
  local project_root = find_project_root(file_dir):gsub("/$", "")

  local best_match = nil
  for _, workspace in ipairs(BACKEND_WORKSPACES) do
    local path = project_root .. "/" .. workspace.path
    local contains_file = file_dir == path or file_dir:find(path .. "/", 1, true) == 1
    if contains_file and (not best_match or #path > #best_match) and is_gradle_module(path) then
      best_match = path
    end
  end

  return best_match
end

local function find_workspace_root(filepath)
  if not filepath or filepath == "" then return nil end
  return find_web_workspace_root(filepath) or find_backend_workspace_root(filepath)
end

-- find_workspace_root walks the filesystem upward; cache the result per
-- directory so switching between buffers doesn't re-stat the tree every time
-- (false = "resolved, no workspace" so misses are cached too)
local workspace_root_cache = {}

vim.api.nvim_create_autocmd("BufEnter", {
  group = vim.api.nvim_create_augroup("auto_workspace_cwd", { clear = true }),
  callback = function()
    local bufpath = vim.api.nvim_buf_get_name(0)
    if bufpath == "" or vim.bo.buftype ~= "" then return end

    local dir = vim.fn.fnamemodify(bufpath, ":p:h")
    local workspace_root = workspace_root_cache[dir]
    if workspace_root == nil then
      workspace_root = find_workspace_root(bufpath) or false
      workspace_root_cache[dir] = workspace_root
    end

    if workspace_root and workspace_root ~= vim.fn.getcwd() then
      vim.cmd("cd " .. vim.fn.fnameescape(workspace_root))
    end
  end,
})

return M
