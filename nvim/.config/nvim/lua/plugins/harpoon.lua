local function harpoon()
  return require("harpoon")
end

local mark_keys = { "<C-h>", "<C-n>", "<C-s>", "<C-t>" }

local function toggle_menu()
  harpoon().ui:toggle_quick_menu(harpoon():list())
end

local keys = {
  { "<leader>a", function() harpoon():list():add() end, desc = "Harpoon Add" },
  { "<C-e>", toggle_menu, desc = "Harpoon Menu" },
}

for index, key in ipairs(mark_keys) do
  local function select_mark() harpoon():list():select(index) end
  table.insert(keys, { key, select_mark, desc = "Harpoon " .. index })
end

return {
  "ThePrimeagen/harpoon",
  branch = "harpoon2",
  dependencies = { "nvim-lua/plenary.nvim" },
  keys = keys,
  config = function()
    harpoon():setup()
  end,
}
