local servers = {
  "clangd",
  "gopls",
  "pyright",
  "lua_ls",
  "ts_ls",
  "tinymist",
  "ltex_plus",
}

return {
  {
    "mason-org/mason.nvim",
    opts = {},
  },
  {
    "mason-org/mason-lspconfig.nvim",
    dependencies = {
      "mason-org/mason.nvim",
      "neovim/nvim-lspconfig",
    },
    opts = {
      ensure_installed = servers,
      automatic_enable = false,
    },
    config = function(_, opts)
      require("mason-lspconfig").setup(opts)

      -- code servers never report errors/warnings: drop diagnostics (push and pull) at the source
      local function ignore() end
      vim.lsp.config("*", {
        handlers = {
          ["textDocument/publishDiagnostics"] = ignore,
          ["textDocument/diagnostic"]         = ignore,
          ["workspace/diagnostic"]            = ignore,
        },
      })

      vim.lsp.config("lua_ls", {
        settings = { Lua = { diagnostics = { globals = { "vim" } } } },
      })
      local dict_path = vim.fn.stdpath("config") .. "/spell/ltex-dictionary.txt"
      vim.lsp.config("ltex_plus", {
        filetypes = { "markdown", "typst" },
        -- spell/grammar is the one exception: keep its diagnostics
        handlers = {
          ["textDocument/publishDiagnostics"] = vim.lsp.handlers["textDocument/publishDiagnostics"],
          ["textDocument/diagnostic"]         = vim.lsp.handlers["textDocument/diagnostic"],
          ["workspace/diagnostic"]            = vim.lsp.handlers["workspace/diagnostic"],
        },
        settings = {
          ltex = {
            language = "en-US",
            dictionary = {
              ["en-US"] = vim.fn.filereadable(dict_path) == 1 and vim.fn.readfile(dict_path) or {},
            },
            additionalRules = { enablePickyRules = true },
          },
        },
      })
      vim.lsp.enable(servers)

      local function text_fallback()
        local before = vim.api.nvim_win_get_cursor(0)
        vim.cmd("normal! gd")
        if vim.deep_equal(before, vim.api.nvim_win_get_cursor(0)) then
          vim.cmd("normal! gD")
        end
        if vim.deep_equal(before, vim.api.nvim_win_get_cursor(0)) then
          vim.notify("No definition found", vim.log.levels.INFO)
        end
      end

      -- try each method in order across all attached servers; jump straight to the first hit
      local function lsp_jump(methods, buf, win)
        local method = table.remove(methods, 1)
        if not method then return text_fallback() end
        if #vim.lsp.get_clients({ bufnr = buf, method = method }) == 0 then
          return lsp_jump(methods, buf, win)
        end
        vim.lsp.buf_request_all(buf, method, function(client)
          return vim.lsp.util.make_position_params(win, client.offset_encoding)
        end, function(results)
          if vim.api.nvim_get_current_win() ~= win then return end -- user moved on
          for client_id, res in pairs(results) do
            local r = res.result
            if r and not vim.tbl_isempty(r) then
              local client = vim.lsp.get_client_by_id(client_id)
              vim.cmd("normal! m'") -- so <C-o> jumps back
              vim.lsp.util.show_document(vim.islist(r) and r[1] or r, client.offset_encoding, { focus = true })
              return
            end
          end
          lsp_jump(methods, buf, win)
        end)
      end

      local function goto_def()
        local buf, win = vim.api.nvim_get_current_buf(), vim.api.nvim_get_current_win()
        -- server still starting up? wait for it instead of silently doing a text search
        vim.wait(3000, function()
          for _, c in ipairs(vim.lsp.get_clients({ bufnr = buf })) do
            if not c.initialized then return false end
          end
          return true
        end, 50)
        lsp_jump({ "textDocument/definition", "textDocument/declaration",
                   "textDocument/typeDefinition", "textDocument/implementation" }, buf, win)
      end
      vim.keymap.set("n", "<leader>gd", goto_def, { desc = "Go to definition" })
      vim.keymap.set("n", "gd",         goto_def, { desc = "Go to definition" })

      vim.api.nvim_create_autocmd("LspAttach", {
        callback = function(ev)
          local function map(lhs, fn, desc)
            vim.keymap.set("n", lhs, fn, { buffer = ev.buf, desc = "LSP: " .. desc })
          end
          map("<leader>gD", vim.lsp.buf.declaration,    "Go to declaration")
          map("<leader>gi", vim.lsp.buf.implementation, "Go to implementation")
          map("<leader>gR", vim.lsp.buf.references,     "References")
          map("<leader>rn", vim.lsp.buf.rename,         "Rename")
          map("<leader>ca", vim.lsp.buf.code_action,    "Code action")
          map("<leader>gl", vim.diagnostic.open_float,  "Line diagnostics")
        end,
      })
    end,
  },
}
