local INDENT_WIDTH = 2
local YANK_HIGHLIGHT_MS = 100

local TWO_SPACE_FILETYPES = {
  "javascript", "typescript", "javascriptreact", "typescriptreact",
  "html", "css", "scss", "json", "jsonc", "svelte", "vue",
  "cpp",
}

vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("TwoSpaceIndent", { clear = true }),
  pattern = TWO_SPACE_FILETYPES,
  callback = function()
    vim.opt_local.tabstop = INDENT_WIDTH
    vim.opt_local.softtabstop = INDENT_WIDTH
    vim.opt_local.shiftwidth = INDENT_WIDTH
    vim.opt_local.expandtab = true
  end,
})

vim.api.nvim_create_autocmd("TextYankPost", {
  group = vim.api.nvim_create_augroup("HighlightYank", { clear = true }),
  callback = function() (vim.hl.hl_op or vim.hl.on_yank)({ timeout = YANK_HIGHLIGHT_MS }) end,
})

local function restore_cursor(event)
  if vim.bo[event.buf].buftype ~= "" then return end
  if vim.tbl_contains({ "gitcommit", "gitrebase" }, vim.bo[event.buf].filetype) then return end

  local mark = vim.api.nvim_buf_get_mark(event.buf, '"')
  local row = mark[1]
  if row < 1 or row > vim.api.nvim_buf_line_count(event.buf) then return end
  if not pcall(vim.api.nvim_win_set_cursor, 0, mark) then return end

  vim.schedule(function() vim.cmd("normal! zz") end)
end

-- BufWinEnter rather than BufReadPost: by then the filetype is known
vim.api.nvim_create_autocmd("BufReadPost", {
  group = vim.api.nvim_create_augroup("RestoreCursor", { clear = true }),
  callback = function(event)
    vim.api.nvim_create_autocmd("BufWinEnter", {
      buffer = event.buf,
      once = true,
      callback = restore_cursor,
    })
  end,
})
