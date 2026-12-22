local utils = require("callo.utils")

vim.keymap.set("n", "<leader>pv", "<cmd>Oil<CR>", { desc = "Dired" })

vim.keymap.set("v", "J", ":m '>+1<CR>gv=gv")
vim.keymap.set("v", "K", ":m '<-2<CR>gv=gv")

vim.keymap.set("n", "J", "mzJ`z")

vim.keymap.set("n", "<C-d>", "<C-d>zz")
vim.keymap.set("n", "<C-u>", "<C-u>zz")
vim.keymap.set("n", "n",     "nzzzv")
vim.keymap.set("n", "N",     "Nzzzv")

vim.keymap.set("x", "<leader>p",           [["_dP]])
vim.keymap.set({ "n", "v" }, "<leader>y",  [["+y]])
vim.keymap.set("n", "<leader>Y",           [["+Y]])
vim.keymap.set({ "n", "v" }, "<leader>d",  [["_d]])

vim.keymap.set("i", "<C-c>", "<Esc>")
vim.keymap.set("n", "Q",     "<nop>")
vim.keymap.set("n", "U",     "<C-r>", { desc = "Redo" })
vim.keymap.set("n", "<leader>s",  [[:%s/\<<C-r><C-w>\>/<C-r><C-w>/gI<Left><Left><Left>]])
vim.keymap.set("n", "<leader>x",  "<cmd>!chmod +x %<CR>", { silent = true })
vim.keymap.set("n", "<leader>nh", ":nohl<CR>",             { desc = "Clear search highlights" })
vim.keymap.set("n", "<leader>+",  "<C-a>",                 { desc = "Increment number" })
vim.keymap.set("n", "<leader>-",  "<C-x>",                 { desc = "Decrement number" })

vim.keymap.set("n", "<C-k>",      "<cmd>cnext<CR>zz")
vim.keymap.set("n", "<C-j>",      "<cmd>cprev<CR>zz")
vim.keymap.set("n", "<leader>k",  "<cmd>lnext<CR>zz")
vim.keymap.set("n", "<leader>j",  "<cmd>lprev<CR>zz")

vim.keymap.set("n", "<leader>ee", "oif err != nil {<CR>}<Esc>Oreturn err<Esc>")

vim.keymap.set("n", "<leader>u", function()
  vim.cmd.packadd("nvim.undotree")
  vim.cmd.Undotree()
end, { desc = "Toggle Undotree" })

vim.keymap.set("n", "<leader><leader>", function() vim.cmd("so") end)

vim.keymap.set("n", "<leader>pr", function()
  require("oil").open(vim.fn.getcwd())
end, { desc = "Project root explorer" })
vim.keymap.set("n", "<leader>nf", utils.new_relative_file, { desc = "New file in current dir" })
vim.keymap.set("n", "<leader>nF", utils.new_root_file,     { desc = "New file from project root" })

for key, task in pairs({ r = "run", b = "build", t = "test" }) do
  vim.keymap.set("n", "<leader>g" .. key, function()
    utils.gradle_cmd(task)
  end, { desc = "Gradle " .. task })
end

vim.keymap.set("n", "<leader>tt", "<cmd>below terminal<CR>i", { desc = "Terminal at project root" })
