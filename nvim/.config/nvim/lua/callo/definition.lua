-- Go to definition: asks every attached server, then falls back to a text search.
local M = {}

local SERVER_START_TIMEOUT_MS = 3000
local SERVER_POLL_MS = 50

-- In order of preference
local METHODS = {
  "textDocument/definition",
  "textDocument/declaration",
  "textDocument/typeDefinition",
  "textDocument/implementation",
}

local function moved_by(command)
  local before = vim.api.nvim_win_get_cursor(0)
  vim.cmd("normal! " .. command)
  return not vim.deep_equal(before, vim.api.nvim_win_get_cursor(0))
end

local function search_text()
  if moved_by("gd") or moved_by("gD") then return end
  vim.notify("No definition found", vim.log.levels.INFO)
end

-- The first location any server returned, with that server's offset encoding
local function first_location(responses)
  for client_id, response in pairs(responses) do
    local result = response.result
    local client = vim.lsp.get_client_by_id(client_id)
    if client and result and not vim.tbl_isempty(result) then
      return vim.islist(result) and result[1] or result, client.offset_encoding
    end
  end
end

local function jump(index, buf, win)
  local method = METHODS[index]
  if not method then return search_text() end
  if #vim.lsp.get_clients({ bufnr = buf, method = method }) == 0 then
    return jump(index + 1, buf, win)
  end

  local function position(client)
    return vim.lsp.util.make_position_params(win, client.offset_encoding)
  end
  vim.lsp.buf_request_all(buf, method, position, function(responses)
    if vim.api.nvim_get_current_win() ~= win then return end -- user moved on
    local location, encoding = first_location(responses)
    if not location then return jump(index + 1, buf, win) end
    vim.cmd("normal! m'") -- so <C-o> jumps back
    vim.lsp.util.show_document(location, encoding, { focus = true })
  end)
end

local function servers_ready(buf)
  for _, client in ipairs(vim.lsp.get_clients({ bufnr = buf })) do
    if not client.initialized then return false end
  end
  return true
end

function M.go()
  local buf, win = vim.api.nvim_get_current_buf(), vim.api.nvim_get_current_win()
  -- a server still starting up is worth waiting for, rather than searching text too early
  vim.wait(SERVER_START_TIMEOUT_MS, function() return servers_ready(buf) end, SERVER_POLL_MS)
  jump(1, buf, win)
end

return M
