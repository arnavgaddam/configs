local yank_group = vim.api.nvim_create_augroup("highlight_yank", { clear = true })
local autoread_group = vim.api.nvim_create_augroup("autoread_external_changes", { clear = true })

vim.opt.autoread = true

vim.api.nvim_create_autocmd({ "FocusGained", "BufEnter", "CursorHold", "CursorHoldI" }, {
  desc = "Reload files changed outside Neovim",
  group = autoread_group,
  command = "checktime",
})

vim.api.nvim_create_autocmd("TextYankPost", {
  desc = "Highlight text when yanking",
  group = yank_group,
  callback = function()
    vim.hl.on_yank()
  end,
})

vim.api.nvim_create_autocmd("FileType", {
  desc = "Start Treesitter for file buffers",
  callback = function(event)
    if vim.bo[event.buf].buftype ~= "" then
      return
    end

    local ok = pcall(vim.treesitter.start)
    local use_treesitter_indent = ok and vim.bo[event.buf].filetype ~= "python"

    if use_treesitter_indent then
      vim.bo[event.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
    end
  end,
})
