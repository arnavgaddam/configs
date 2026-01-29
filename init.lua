-- ===============================
-- Basic Settings & Leader Keys
-- ===============================
vim.g.mapleader = " "
vim.g.maplocalleader = " "

vim.g.have_nerd_font = true
vim.o.number = true
vim.o.relativenumber = true
vim.o.clipboard = "unnamedplus"
vim.o.breakindent = true
vim.o.undofile = true
vim.o.ignorecase = true
vim.o.smartcase = true
vim.o.signcolumn = "yes"
vim.o.updatetime = 250
vim.o.timeoutlen = 300
vim.o.splitright = true
vim.o.splitbelow = true
vim.o.cursorline = true
vim.o.scrolloff = 10

-- Tabs & Indentation
vim.opt.tabstop = 4
vim.opt.shiftwidth = 4
vim.opt.expandtab = true
vim.opt.smartindent = true

-- Keymaps
vim.keymap.set('n', '<Esc>', '<cmd>nohlsearch<CR>')
-- Basic Window Navigation
vim.keymap.set('n', '<C-h>', '<C-w><C-h>')
vim.keymap.set('n', '<C-l>', '<C-w><C-l>')
vim.keymap.set('n', '<C-j>', '<C-w><C-j>')
vim.keymap.set('n', '<C-k>', '<C-w><C-k>')
-- Use Esc to exit terminal mode
vim.keymap.set('t', '<Esc>', [[<C-\><C-n>]], { desc = 'Exit terminal mode' })
-- Yank Highlight
vim.api.nvim_create_autocmd('TextYankPost', {
  desc = 'Highlight when yanking',
  group = vim.api.nvim_create_augroup('highlight_yank', { clear = true }),
  callback = function() vim.hl.on_yank() end,
})

-- ===============================
-- Bootstrap Lazy.nvim
-- ===============================
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
  local lazyrepo = "https://github.com/folke/lazy.nvim.git"
  vim.fn.system({ "git", "clone", "--filter=blob:none", "--branch=stable", lazyrepo, lazypath })
end
vim.opt.rtp:prepend(lazypath)

-- ===============================
-- Lazy.nvim Plugin Setup
-- ===============================
require("lazy").setup({
  spec = {
    -- theme
    { 
      "rebelot/kanagawa.nvim", 
      priority = 1000, 
      config = function()
        vim.cmd.colorscheme("kanagawa")
      end
    },

    -- statusline
    {
      'nvim-lualine/lualine.nvim',
      dependencies = { 'nvim-tree/nvim-web-devicons' },
      opts = {
        options = {
          theme = 'kanagawa',
          component_separators = '|',
          section_separators = '',
        },
      },
    },

    -- treesitter
    {
      'nvim-treesitter/nvim-treesitter',
      lazy = false, 
      build = ':TSUpdate',
      config = function()
        -- This is the safe place to put it
        require('nvim-treesitter').install({ 
          "java", "python", "lua", "bash", "cpp", "c" 
        })

        -- This actually turns on the colors for those languages
        vim.api.nvim_create_autocmd('FileType', {
          pattern = { "java", "python", "lua", "sh", "cpp", "c", "rust", "javascript", "zig" },
          callback = function() 
            vim.treesitter.start() 
          end,
        })
      end,
    },
    -- treesitter context
    { "nvim-treesitter/nvim-treesitter-context" },
    
    -- telescope
    {
      'nvim-telescope/telescope.nvim',
      tag = '0.1.6',
      dependencies = {
        'nvim-lua/plenary.nvim',
        { 'nvim-telescope/telescope-fzf-native.nvim', build = 'make' },
      },
      config = function()
        local builtin = require('telescope.builtin')
        -- Find files by name
        vim.keymap.set('n', '<leader>ff', builtin.find_files, { desc = 'Find Files' })
        -- Search for string globally (requires ripgrep installed on your OS)
        vim.keymap.set('n', '<leader>fg', builtin.live_grep, { desc = 'Live Grep' })
        -- Search through open buffers
        vim.keymap.set('n', '<leader>fb', builtin.buffers, { desc = 'Find Buffers' })
        -- Search through help tags
        vim.keymap.set('n', '<leader>fh', builtin.help_tags, { desc = 'Find Help' })
        
        -- Load fzf extension
        require('telescope').load_extension('fzf')
      end,
    },

    -- filetree
    {
      "nvim-neo-tree/neo-tree.nvim",
      lazy=false,
      branch = "v3.x",
      dependencies = {
        "nvim-lua/plenary.nvim",
        "nvim-tree/nvim-web-devicons",
        "MunifTanjim/nui.nvim",
      },
      keys = {
        { "<leader>e", "<cmd>Neotree toggle<cr>", desc = "NeoTree" },
      },
      opts = {
        filesystem = {
          filtered_items = {
            visible = true,
          },
          follow_current_file = {
            enabled = true,
          },
        },
      },
    },
    -- nvim-cmp 
    {
      "hrsh7th/nvim-cmp",
      -- This ensures cmp loads BEFORE its sources try to call it
      event = "InsertEnter", 
      dependencies = {
        "hrsh7th/cmp-nvim-lsp",
        "hrsh7th/cmp-buffer",
        "hrsh7th/cmp-path",
        "L3MON4D3/LuaSnip",
        "saadparwaiz1/cmp_luasnip",
        "rafamadriz/friendly-snippets",
      },
      config = function()
        -- IMPORTANT: The actual require('cmp') must happen inside here
        local cmp = require('cmp')
        local luasnip = require('luasnip')
        
        -- ... rest of your cmp setup code ...
      end
    },
    -- LSP Configuration
    {
      "neovim/nvim-lspconfig",
      dependencies = {
        "williamboman/mason.nvim",
        "williamboman/mason-lspconfig.nvim",
        "hrsh7th/cmp-nvim-lsp",
      },
      config = function()
        -- 1. Setup Mason to handle downloads
        require("mason").setup()
        require("mason-lspconfig").setup({
          ensure_installed = { "pyright", "clangd" },
        })

        -- 2. Capabilities for autocompletion
        local capabilities = require('cmp_nvim_lsp').default_capabilities()

        -- 3. Configure and Enable servers
        -- Instead of setup(), we use config() to define settings 
        -- and enable() to turn them on.
        local servers = { "pyright", "clangd", "gopls" }
        
        for _, server in ipairs(servers) do
          vim.lsp.config(server, {
            capabilities = capabilities,
            -- You can add server-specific settings here
          })
          vim.lsp.enable(server)
        end

        -- 4. Global Keymaps on LspAttach
        vim.api.nvim_create_autocmd('LspAttach', {
          callback = function(event)
            local opts = { buffer = event.buf }
            vim.keymap.set('n', 'gd', vim.lsp.buf.definition, opts)
            vim.keymap.set('n', 'K', vim.lsp.buf.hover, opts)
            vim.keymap.set('n', '<leader>rn', vim.lsp.buf.rename, opts)
            vim.keymap.set('n', '<leader>ca', vim.lsp.buf.code_action, opts)
            vim.keymap.set('n', 'gr', vim.lsp.buf.references, opts)
          end,
        })
      end
    },

    -- 7. Remote SSH Support
    {
      "inhesrom/remote-ssh.nvim",
      dependencies = { "nvim-lua/plenary.nvim" },
      config = function()
        require("remote-ssh").setup({
          -- Default options are usually fine
          -- It uses your ~/.ssh/config for host details
        })
      end,
    },
  }, -- End of spec

  install = { colorscheme = { "kanagawa" } },
  checker = { enabled = false },
})
