-- In a diff, the panes to take a change from
local TARGET_PANE = 2
local MERGE_PANE = 3

local function set_status_keys(event)
  if vim.bo[event.buf].filetype ~= "fugitive" then return end

  local function map(lhs, action, desc)
    vim.keymap.set("n", lhs, action, { buffer = event.buf, desc = desc .. " (Fugitive)" })
  end
  map("<leader>p", function() vim.cmd.Git("push") end, "Git Push")
  map("<leader>P", function() vim.cmd.Git({ "pull", "--rebase" }) end, "Git Pull Rebase")
  map("<leader>t", ":Git push -u origin ", "Git Push Origin")
end

-- only take over gu/gh in diff mode, otherwise they keep their builtin meaning
local function map_diffget(lhs, pane, desc)
  vim.keymap.set("n", lhs, function()
    return vim.wo.diff and ("<cmd>diffget //" .. pane .. "<CR>") or lhs
  end, { expr = true, desc = desc })
end

return {
  "tpope/vim-fugitive",
  config = function()
    vim.keymap.set("n", "<leader>gs", vim.cmd.Git, { desc = "Git Status" })
    map_diffget("gu", TARGET_PANE, "Get diff from target (left)")
    map_diffget("gh", MERGE_PANE, "Get diff from merge (right)")

    vim.api.nvim_create_autocmd("BufWinEnter", {
      group = vim.api.nvim_create_augroup("callo_fugitive", { clear = true }),
      callback = set_status_keys,
    })
  end,
}
