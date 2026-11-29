require("conform").setup {
  formatters_by_ft = {
    lua = { "stylua" },
    cpp = { "clang-format" },
    c = { "clang-format" },
    nix = { "nixfmt" },
    json = { "prettier" },
    jsonc = { "prettier" },
  },
  format_on_save = {
    lsp_format = "fallback",
    timeout_ms = 500,
  },
}
