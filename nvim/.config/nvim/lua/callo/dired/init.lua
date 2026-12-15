-- Emacs dired on top of oil.nvim: single-key commands by default, wdired for editing
local ops = require("callo.dired.ops")

local M = {}

local DETAILS = {
  { "permissions", highlight = "Comment" },
  { "size", highlight = "Number" },
  { "mtime", highlight = "DiagnosticInfo", format = "%b %d %H:%M" },
}
local BYTES_PER_UNIT = 1024
local UNITS = { "B", "KiB", "MiB", "GiB", "TiB" }

local details_shown = true

local function free_space(dir)
  local stat = vim.uv.fs_statfs(dir)
  if not stat then return "" end
  local amount, unit = stat.bavail * stat.bsize, 1
  while amount >= BYTES_PER_UNIT and unit < #UNITS do
    amount, unit = amount / BYTES_PER_UNIT, unit + 1
  end
  return ("  (%d %s available)"):format(amount, UNITS[unit])
end

function M.winbar()
  local buf = vim.api.nvim_win_get_buf(vim.g.statusline_winid)
  local dir = require("oil").get_current_dir(buf)
  if not dir then return "" end
  local mode = vim.b[buf].wdired and "  [wdired: C-c C-c save, C-c C-k abort]" or ""
  local text = " " .. vim.fn.fnamemodify(dir, ":~") .. ":" .. free_space(dir) .. mode
  return (text:gsub("%%", "%%%%"))
end

local function toggle_details()
  details_shown = not details_shown
  require("oil").set_columns(details_shown and DETAILS or {})
end

local enter_dired

local function dired_keys()
  local actions = require("oil.actions")
  return {
    ["^"] = actions.parent.callback,
    ["q"] = actions.close.callback,
    ["o"] = function() require("oil").select({ vertical = true }) end,
    ["gr"] = actions.refresh.callback,
    ["("] = toggle_details,
    ["."] = actions.toggle_hidden.callback,
    ["s"] = actions.change_sort.callback,
    ["!"] = actions.open_cmdline.callback,
    ["W"] = actions.open_external.callback,
    ["m"] = ops.mark,
    ["d"] = ops.flag,
    ["u"] = ops.unmark,
    ["U"] = ops.unmark_all,
    ["x"] = ops.execute_flags,
    ["D"] = ops.delete,
    ["R"] = ops.rename,
    ["C"] = ops.copy,
    ["+"] = ops.make_directory,
    ["%"] = ops.find_file,
  }
end

local function enter_wdired(buf)
  for lhs in pairs(dired_keys()) do
    pcall(vim.keymap.del, "n", lhs, { buffer = buf })
  end
  ops.forget(buf)
  ops.render(buf)
  vim.b[buf].wdired = true
  vim.cmd.redrawstatus()
end

local function finish_wdired()
  local buf = vim.api.nvim_get_current_buf()
  require("oil").save({}, function(err)
    if err or not vim.api.nvim_buf_is_valid(buf) then return end
    enter_dired(buf)
  end)
end

local function abort_wdired()
  local buf = vim.api.nvim_get_current_buf()
  require("oil").discard_all_changes()
  enter_dired(buf)
end

enter_dired = function(buf)
  local function map(lhs, rhs)
    vim.keymap.set("n", lhs, rhs, { buffer = buf, nowait = true, desc = "Dired " .. lhs })
  end
  for lhs, rhs in pairs(dired_keys()) do
    map(lhs, rhs)
  end
  local function edit() enter_wdired(buf) end
  vim.keymap.set("n", "i", function()
    if vim.b[buf].wdired then return "i" end
    vim.schedule(edit)
    return ""
  end, { buffer = buf, expr = true, desc = "Dired: edit (wdired)" })
  vim.keymap.set("n", "<C-x><C-q>", edit, { buffer = buf, desc = "Dired: edit (wdired)" })
  vim.keymap.set("n", "<C-c><C-c>", finish_wdired, { buffer = buf, desc = "Wdired: save" })
  vim.keymap.set("n", "<C-c><C-k>", abort_wdired, { buffer = buf, desc = "Wdired: abort" })
  vim.b[buf].wdired = false
  vim.cmd.redrawstatus()
end

local function on_oil_enter(event)
  local buf = event.data.buf
  if not vim.api.nvim_buf_is_valid(buf) then return end
  if vim.b[buf].wdired == nil then enter_dired(buf) end
  ops.render(buf)
end

local function on_actions_done(event)
  if event.data.err then return end
  for _, buf in ipairs(vim.api.nvim_list_bufs()) do
    if vim.b[buf].wdired then enter_dired(buf) end
  end
end

function M.setup()
  require("oil").setup({
    default_file_explorer = true,
    delete_to_trash = true,
    constrain_cursor = "name",
    columns = DETAILS,
    win_options = {
      signcolumn = "yes",
      winbar = "%!v:lua.require'callo.dired'.winbar()",
    },
    view_options = {
      show_hidden = true,
      is_always_hidden = function(name) return name == ".DS_Store" end,
    },
    -- these belong to harpoon and telescope, or to the wdired chords
    keymaps = {
      ["<C-h>"] = false,
      ["<C-s>"] = false,
      ["<C-t>"] = false,
      ["<C-p>"] = false,
      ["<C-c>"] = false,
    },
  })

  local group = vim.api.nvim_create_augroup("CalloDired", { clear = true })
  vim.api.nvim_create_autocmd("User", {
    group = group, pattern = "OilEnter", callback = on_oil_enter,
  })
  vim.api.nvim_create_autocmd("User", {
    group = group, pattern = "OilActionsPost", callback = on_actions_done,
  })
  vim.api.nvim_create_autocmd("BufWipeout", {
    group = group, callback = function(event) ops.forget(event.buf) end,
  })
end

return M
