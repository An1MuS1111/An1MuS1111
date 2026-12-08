return {
  -- Show LSP inlay hints at the end of the line (virtual-types style)
  {
    "chrisgrieser/nvim-lsp-endhints",
    event = "LspAttach",
    opts = {
      icons = { type = ":: ", parameter = "", offspec = "", unknown = "" },
      label = { padding = 0, marginLeft = 2, truncateAtChars = 40 },
    },
    init = function()
      -- virtual-types' grey, re-applied after any colorscheme change
      local function hl()
        vim.api.nvim_set_hl(0, "LspInlayHint", { fg = "#7c6f64", italic = true })
      end
      hl()
      vim.api.nvim_create_autocmd("ColorScheme", { callback = hl })
    end,
  },

  -- Rust: type hints only, like virtual-types
  {
    "mrcjkb/rustaceanvim",
    opts = {
      server = {
        default_settings = {
          ["rust-analyzer"] = {
            inlayHints = {
              typeHints = { enable = true },
              chainingHints = { enable = true },
              parameterHints = { enable = false },
              closingBraceHints = { enable = false },
            },
          },
        },
      },
    },
  },
}
