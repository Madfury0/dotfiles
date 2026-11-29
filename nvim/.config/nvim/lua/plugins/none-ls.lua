return {
  "nvimtools/none-ls.nvim",
  dependencies = { "nvim-lua/plenary.nvim" },
  config = function()
    local null_ls = require("null-ls")

    local verible = {
      method = null_ls.methods.FORMATTING,
      filetypes = { "verilog", "systemverilog" },
      generator = null_ls.formatter({
        command = "verible-verilog-format",
        args = { "-" },
        to_stdin = true,
      }),
    }

    null_ls.setup({
      sources = {
        -- Formatting
        null_ls.builtins.formatting.stylua,
        null_ls.builtins.formatting.clang_format,
        null_ls.builtins.formatting.black,
        null_ls.builtins.formatting.isort,
        null_ls.builtins.formatting.shellharden,
        verible,

        -- Linting
        null_ls.builtins.diagnostics.zsh,
        null_ls.builtins.diagnostics.yamllint,
        null_ls.builtins.diagnostics.cmake_lint,
      },
    })

    vim.keymap.set({ "n", "v" }, "<leader>ff", function()
      vim.lsp.buf.format({ async = true })
    end, { desc = "Format document" })
  end,
}
