-- ltex_plus (LSP) does the checking; built-in spell stays off to avoid double underlines
local PROSE_FILETYPES = { "typst", "markdown", "text", "tex" }

local function toggle_check()
  local enable = not vim.diagnostic.is_enabled({ bufnr = 0 })
  vim.diagnostic.enable(enable, { bufnr = 0 })
  print("Grammar/spell check: " .. (enable and "ON" or "OFF"))
end

local function jump_by(count)
  return function() vim.diagnostic.jump({ count = count, float = true }) end
end

local function set_up_prose(event)
  vim.wo.spell = false

  local function map(lhs, action, desc)
    vim.keymap.set("n", lhs, action, { buffer = event.buf, desc = desc })
  end
  map("<leader>ss", toggle_check,            "Toggle grammar/spell check")
  map("<leader>sc", vim.lsp.buf.code_action, "Fix suggestion")
  map("]s",         jump_by(1),              "Next issue")
  map("[s",         jump_by(-1),             "Previous issue")
end

return {
  {
    "spell-config",
    dir = vim.fn.stdpath("config"),
    config = function()
      vim.api.nvim_create_autocmd("FileType", {
        group = vim.api.nvim_create_augroup("CalloProse", { clear = true }),
        pattern = PROSE_FILETYPES,
        callback = set_up_prose,
      })

      vim.api.nvim_set_hl(0, "SpellBad", { undercurl = true, sp = "#f38ba8" })
      vim.api.nvim_set_hl(0, "SpellCap", { undercurl = true, sp = "#fab387" })
    end,
  },
}
