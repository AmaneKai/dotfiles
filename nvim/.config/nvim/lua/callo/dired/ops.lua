-- File operations for dired mode, plus the mark (*) and delete-flag (D) state
local M = {}

M.MARK = "*"
M.FLAG = "D"

local ns = vim.api.nvim_create_namespace("callo_dired_marks")
local marks = {}

local function notify_error(message)
  vim.notify("dired: " .. message, vim.log.levels.ERROR)
end

local function buffer_marks(buf)
  marks[buf] = marks[buf] or {}
  return marks[buf]
end

function M.render(buf)
  if not vim.api.nvim_buf_is_valid(buf) then return end
  vim.api.nvim_buf_clear_namespace(buf, ns, 0, -1)
  local oil = require("oil")
  local current = buffer_marks(buf)
  for row = 1, vim.api.nvim_buf_line_count(buf) do
    local entry = oil.get_entry_on_line(buf, row)
    local mark = entry and current[entry.name]
    if mark then
      vim.api.nvim_buf_set_extmark(buf, ns, row - 1, 0, {
        sign_text = mark,
        sign_hl_group = mark == M.FLAG and "DiagnosticError" or "DiagnosticWarn",
        line_hl_group = "Visual",
      })
    end
  end
end

function M.forget(buf)
  marks[buf] = nil
end

local function refresh()
  local buf = vim.api.nvim_get_current_buf()
  M.forget(buf)
  require("oil.actions").refresh.callback()
  M.render(buf)
end

local function entry_under_cursor()
  local entry = require("oil").get_cursor_entry()
  if not entry or entry.name == ".." then return nil end
  return entry
end

local function set_mark(mark)
  return function()
    local entry = entry_under_cursor()
    if not entry then return end
    local buf = vim.api.nvim_get_current_buf()
    buffer_marks(buf)[entry.name] = mark or nil
    M.render(buf)
    vim.cmd("normal! j")
  end
end

M.mark = set_mark(M.MARK)
M.flag = set_mark(M.FLAG)
M.unmark = set_mark(false)

function M.unmark_all()
  local buf = vim.api.nvim_get_current_buf()
  M.forget(buf)
  M.render(buf)
end

local function names_with(mark)
  local names = {}
  for name, value in pairs(buffer_marks(vim.api.nvim_get_current_buf())) do
    if value == mark then table.insert(names, name) end
  end
  table.sort(names)
  return names
end

local function trash(names)
  local dir = require("oil").get_current_dir()
  if not dir or #names == 0 then return end

  local question = ("Move to trash?\n  %s"):format(table.concat(names, "\n  "))
  if vim.fn.confirm(question, "&Yes\n&No", 2) ~= 1 then return end

  local command = { "/usr/bin/trash" }
  for _, name in ipairs(names) do
    table.insert(command, dir .. name)
  end
  local result = vim.system(command, { text = true }):wait()
  if result.code ~= 0 then notify_error(result.stderr) end
  refresh()
end

function M.execute_flags()
  local names = names_with(M.FLAG)
  if #names == 0 then return vim.notify("dired: no files flagged, flag with d") end
  trash(names)
end

function M.delete()
  local names = names_with(M.MARK)
  if #names > 0 then return trash(names) end
  local entry = entry_under_cursor()
  if entry then trash({ entry.name }) end
end

local function resolve(dir, input)
  local path = vim.fn.expand(input)
  if not vim.startswith(path, "/") then path = dir .. path end
  if vim.fn.isdirectory(path) == 0 then return path end
  return path:gsub("/$", "") .. "/"
end

local function transfer(verb, run)
  return function()
    local dir = require("oil").get_current_dir()
    local entry = entry_under_cursor()
    if not dir or not entry then return end

    local prompt = ("%s %s to: "):format(verb, entry.name)
    local input = vim.fn.input(prompt, dir, "file")
    if input == "" then return end

    local target = resolve(dir, input)
    if vim.endswith(target, "/") then target = target .. entry.name end
    if vim.uv.fs_lstat(target) then return notify_error(target .. " already exists") end

    vim.fn.mkdir(vim.fs.dirname(target), "p")
    local ok, err = run(dir .. entry.name, target)
    if not ok then return notify_error(err) end
    refresh()
  end
end

M.rename = transfer("Rename", function(source, target)
  return vim.uv.fs_rename(source, target)
end)

M.copy = transfer("Copy", function(source, target)
  local result = vim.system({ "/bin/cp", "-Rn", source, target }, { text = true }):wait()
  return result.code == 0, result.stderr
end)

function M.make_directory()
  local dir = require("oil").get_current_dir()
  if not dir then return end
  local input = vim.fn.input("Create directory: ", dir, "file")
  if input == "" or input == dir then return end
  vim.fn.mkdir(resolve(dir, input), "p")
  refresh()
end

function M.find_file()
  local dir = require("oil").get_current_dir()
  if not dir then return end
  local input = vim.fn.input("Find file: ", dir, "file")
  if input == "" or input == dir then return end
  local path = resolve(dir, input)
  vim.fn.mkdir(vim.fs.dirname(path), "p")
  vim.cmd.edit(vim.fn.fnameescape(path))
end

return M
