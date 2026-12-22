local SERVERS = {
  "clangd",
  "gopls",
  "pyright",
  "lua_ls",
  "ts_ls",
  "tinymist",
  "ltex_plus",
}

local DIAGNOSTIC_METHODS = {
  "textDocument/publishDiagnostics",
  "textDocument/diagnostic",
  "workspace/diagnostic",
}

local function diagnostic_handlers(handler_for)
  local handlers = {}
  for _, method in ipairs(DIAGNOSTIC_METHODS) do
    handlers[method] = handler_for(method)
  end
  return handlers
end

local function ignore() end

local function dictionary_words()
  local path = vim.fn.stdpath("config") .. "/spell/ltex-dictionary.txt"
  if vim.fn.filereadable(path) == 0 then return {} end
  return vim.fn.readfile(path)
end

local function configure_servers()
  -- code servers never report errors/warnings: drop diagnostics (push and pull) at the source
  vim.lsp.config("*", {
    handlers = diagnostic_handlers(function() return ignore end),
  })

  vim.lsp.config("lua_ls", {
    settings = { Lua = { diagnostics = { globals = { "vim" } } } },
  })

  vim.lsp.config("ltex_plus", {
    filetypes = { "markdown", "typst" },
    -- spell/grammar is the one exception: keep its diagnostics
    handlers = diagnostic_handlers(function(method) return vim.lsp.handlers[method] end),
    settings = {
      ltex = {
        language = "en-US",
        dictionary = { ["en-US"] = dictionary_words() },
        additionalRules = { enablePickyRules = true },
      },
    },
  })
end

local function set_buffer_keys(event)
  local function map(lhs, action, desc)
    vim.keymap.set("n", lhs, action, { buffer = event.buf, desc = "LSP: " .. desc })
  end
  map("<leader>gD", vim.lsp.buf.declaration,    "Go to declaration")
  map("<leader>gi", vim.lsp.buf.implementation, "Go to implementation")
  map("<leader>gR", vim.lsp.buf.references,     "References")
  map("<leader>rn", vim.lsp.buf.rename,         "Rename")
  map("<leader>ca", vim.lsp.buf.code_action,    "Code action")
  map("<leader>gl", vim.diagnostic.open_float,  "Line diagnostics")
end

local function setup(_, opts)
  require("mason-lspconfig").setup(opts)
  configure_servers()
  vim.lsp.enable(SERVERS)

  local go_to_definition = require("callo.definition").go
  for _, lhs in ipairs({ "gd", "<leader>gd" }) do
    vim.keymap.set("n", lhs, go_to_definition, { desc = "Go to definition" })
  end

  vim.api.nvim_create_autocmd("LspAttach", {
    group = vim.api.nvim_create_augroup("CalloLsp", { clear = true }),
    callback = set_buffer_keys,
  })
end

return {
  { "mason-org/mason.nvim", opts = {} },
  {
    "mason-org/mason-lspconfig.nvim",
    dependencies = {
      "mason-org/mason.nvim",
      "neovim/nvim-lspconfig",
    },
    opts = {
      ensure_installed = SERVERS,
      automatic_enable = false,
    },
    config = setup,
  },
}
