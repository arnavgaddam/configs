return {
  {
    "neovim/nvim-lspconfig",
    event = { "BufReadPre", "BufNewFile" },
    dependencies = {
      "williamboman/mason.nvim",
      "williamboman/mason-lspconfig.nvim",
      "hrsh7th/cmp-nvim-lsp",
    },
    config = function()
      local mason = require("mason")
      local mason_lspconfig = require("mason-lspconfig")
      local capabilities = require("cmp_nvim_lsp").default_capabilities()

      mason.setup()
      mason_lspconfig.setup({
        ensure_installed = {
          "clangd",
          "lua_ls",
          "pyright",
        },
      })

      local function executable(path)
        return path and vim.uv.fs_stat(path) ~= nil
      end

      local function find_python(root)
        local candidates = {}

        -- Prefer the environment active when Neovim started.
        if vim.env.VIRTUAL_ENV then
          table.insert(candidates, vim.env.VIRTUAL_ENV .. "/bin/python")
        end

        -- Fall back to project-local virtual environments.
        table.insert(candidates, root .. "/.venv/bin/python")
        table.insert(candidates, root .. "/venv/bin/python")

        for _, path in ipairs(candidates) do
          if executable(path) then
            return path
          end
        end

        return vim.fn.exepath("python3")
      end

      local servers = {
        clangd = {},
        pyright = {
          settings = {
            python = {},
          },
          before_init = function(params, config)
            if not params.root_uri then
              return
            end

            local root = vim.uri_to_fname(params.root_uri)
            local python = find_python(root)

            if python ~= "" then
              local extra_paths = {}
              local project_paths = {
                root .. "/src/python",
                root .. "/configs",
                root .. "/util",
              }

              for _, path in ipairs(project_paths) do
                if vim.fn.isdirectory(path) == 1 then
                  table.insert(extra_paths, path)
                end
              end

              -- gem5 may also generate Python modules inside build/<variant>/python.
              for _, path in ipairs(vim.fn.glob(root .. "/build/*/python", false, true)) do
                if vim.fn.isdirectory(path) == 1 then
                  table.insert(extra_paths, path)
                end
              end

              config.settings = vim.tbl_deep_extend("force", config.settings or {}, {
                python = {
                  pythonPath = python,
                  analysis = {
                    extraPaths = extra_paths,
                  },
                },
              })
            end
          end,
        },
        lua_ls = {
          settings = {
            Lua = {
              runtime = {
                version = "LuaJIT",
              },
              diagnostics = {
                globals = { "vim" },
              },
              workspace = {
                checkThirdParty = false,
                library = {
                  vim.env.VIMRUNTIME,
                },
              },
              telemetry = {
                enable = false,
              },
            },
          },
        },
      }

      for server, config in pairs(servers) do
        config.capabilities = vim.tbl_deep_extend("force", {}, capabilities, config.capabilities or {})
        vim.lsp.config(server, config)
        vim.lsp.enable(server)
      end

      vim.diagnostic.config({
        virtual_text = true,
        severity_sort = true,
        update_in_insert = false,
        float = {
          border = "rounded",
        },
      })

      vim.api.nvim_create_autocmd("LspAttach", {
        callback = function(event)
          local opts = { buffer = event.buf, silent = true }

          vim.keymap.set("n", "gd", vim.lsp.buf.definition, opts)
          vim.keymap.set("n", "gD", vim.lsp.buf.declaration, opts)
          vim.keymap.set("n", "K", function()
            vim.lsp.buf.hover({
              border = "rounded",
              max_width = 100,
              max_height = 30,
            })
          end, vim.tbl_extend("force", opts, {
            desc = "Show type and documentation",
          }))
          vim.keymap.set("n", "gK", vim.lsp.buf.signature_help, vim.tbl_extend("force", opts, {
            desc = "Show function signature",
          }))
          vim.keymap.set("n", "gr", vim.lsp.buf.references, opts)
          vim.keymap.set("n", "<leader>rn", vim.lsp.buf.rename, opts)
          vim.keymap.set("n", "<leader>ca", vim.lsp.buf.code_action, opts)
        end,
      })
    end,
  },
}
