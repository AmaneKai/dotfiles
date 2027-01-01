local CONTEXT_LINES = 2

local function expand()
  require("quicker").expand({
    before = CONTEXT_LINES,
    after = CONTEXT_LINES,
    add_to_existing = true,
  })
end

return {
  "stevearc/quicker.nvim",
  ft = "qf",
  opts = {
    keys = {
      { ">", expand, desc = "Expand quickfix context" },
      { "<", function() require("quicker").collapse() end, desc = "Collapse quickfix context" },
    },
  },
}
