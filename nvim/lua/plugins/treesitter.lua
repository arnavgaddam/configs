return {
  {
    "nvim-treesitter/nvim-treesitter",
    build = ":TSUpdate",
    config = function()
      local ts = require("nvim-treesitter")
      local wanted = {
        "bash",
        "c",
        "cpp",
        "go",
        "java",
        "javascript",
        "lua",
        "python",
        "rust",
        "typescript",
        "vim",
        "vimdoc",
        "zig",
      }

      local installed = ts.get_installed("parsers")
      local missing = vim.tbl_filter(function(lang)
        return not vim.list_contains(installed, lang)
      end, wanted)

      if #missing > 0 then
        ts.install(missing):wait(300000)
      end
    end,
  },
  {
    "nvim-treesitter/nvim-treesitter-context",
    event = { "BufReadPost", "BufNewFile" },
    config = function()
      require("treesitter-context").setup({
        max_lines = 3,
        trim_scope = "outer",
      })
    end,
  },
}
