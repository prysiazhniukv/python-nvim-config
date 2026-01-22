
return {
  { "mason-org/mason.nvim", opts = {} },

  {
    "mason-org/mason-lspconfig.nvim",
    dependencies = { "mason-org/mason.nvim", "neovim/nvim-lspconfig" },
    opts = {
      ensure_installed = { "pyright", "ruff" },
      -- mason-lspconfig v2+: enables installed servers via vim.lsp.enable() by default
      automatic_enable = true,
    },
  },

  {
    "neovim/nvim-lspconfig",
    dependencies = { "hrsh7th/cmp-nvim-lsp" },
    config = function()
      local caps = require("cmp_nvim_lsp").default_capabilities()

      local function on_attach(client, bufnr)
        if client.server_capabilities.inlayHintProvider then
          pcall(vim.lsp.inlay_hint.enable, true, { bufnr = bufnr })
        end

        local opts = { buffer = bufnr, remap = false, desc = "LSP: " }
        vim.keymap.set("n", "gd", vim.lsp.buf.definition,
          vim.tbl_extend("keep", opts, { desc = opts.desc .. "Go to Definition" }))
        vim.keymap.set("n", "gD", vim.lsp.buf.declaration,
          vim.tbl_extend("keep", opts, { desc = opts.desc .. "Go to Declaration" }))
        vim.keymap.set("n", "gr", vim.lsp.buf.references,
          vim.tbl_extend("keep", opts, { desc = opts.desc .. "List References" }))
        vim.keymap.set("n", "gi", vim.lsp.buf.implementation,
          vim.tbl_extend("keep", opts, { desc = opts.desc .. "Go to Implementation" }))
        vim.keymap.set("n", "gt", vim.lsp.buf.type_definition,
          vim.tbl_extend("keep", opts, { desc = opts.desc .. "Type Definition" }))
        vim.keymap.set("n", "K", vim.lsp.buf.hover,
          vim.tbl_extend("keep", opts, { desc = opts.desc .. "Hover Documentation" }))

        vim.keymap.set("n", "<leader>rn", vim.lsp.buf.rename, { buffer = bufnr, desc = "LSP: Rename Symbol" })
        vim.keymap.set("n", "<leader>ca", vim.lsp.buf.code_action, { buffer = bufnr, desc = "LSP: Code Action" })
        vim.keymap.set({ "n", "v" }, "<leader>fo",
          function() require("conform").format({ async = true }) end,
          { buffer = bufnr, desc = "Format (Conform)" })
      end

      -- Helper: only configure servers that actually exist as lsp/<name>.lua configs
      local function has_lspconfig(name)
        return #vim.api.nvim_get_runtime_file("lsp/" .. name .. ".lua", false) > 0
      end

      -- Global defaults for all servers (merged into each server config)
      vim.lsp.config("*", {
        capabilities = caps,
        on_attach = on_attach,
      })

      -- Pyright: override only what you need
      if has_lspconfig("pyright") then
        vim.lsp.config("pyright", {
          settings = {
            python = {
              analysis = {
                typeCheckingMode = "basic",
                autoSearchPaths = true,
                useLibraryCodeForTypes = true,
              },
            },
          },
        })
      end

      -- Ruff: prefer "ruff" (newer), fallback to "ruff_lsp" if that’s what your lspconfig provides
      local ruff_name = nil
      if has_lspconfig("ruff") then
        ruff_name = "ruff"
        vim.lsp.config("ruff", {})
      elseif has_lspconfig("ruff_lsp") then
        ruff_name = "ruff_lsp"
        vim.lsp.config("ruff_lsp", {})
      end

      -- If you want to be explicit (instead of relying on mason-lspconfig automatic_enable):
      -- vim.lsp.enable("pyright")
      -- if ruff_name then vim.lsp.enable(ruff_name) end
    end,
  },
}

