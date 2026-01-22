return {
  "stevearc/conform.nvim",
  opts = {
    formatters_by_ft = {
      python             = { "black", "isort" },
    },
    format_on_save = function(bufnr)
      local ft = vim.bo[bufnr].filetype
      local allow = {
        python = true,
      }
      if allow[ft] then
        return { timeout_ms = 2000, lsp_fallback = true }
      end
    end,
  },
}
