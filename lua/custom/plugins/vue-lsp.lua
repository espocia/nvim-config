-- Vue.js LSP Configuration Extension
-- This extends the main LSP config with Vue-specific configurations
-- Based on the working configuration from nvim.vue.bak

return {
  {
    "neovim/nvim-lspconfig",
    dependencies = { "hoffs/omnisharp-extended-lsp.nvim" },
    lazy = false,
    -- This will run after the main LSP config to add Vue-specific setups
    config = function()
      local lspconfig = require("lspconfig")
      local capabilities = require("cmp_nvim_lsp").default_capabilities()

      -- Vue.js TypeScript Language Server with Vue plugin
      local vue_language_server = vim.fn.stdpath("data")
        .. "/mason/packages/vue-language-server/node_modules/@vue/language-server"

      -- Override the existing ts_ls setup to include Vue support
      lspconfig.ts_ls.setup({
        capabilities = capabilities,
        init_options = {
          plugins = {
            {
              name = "@vue/typescript-plugin",
              location = vue_language_server,
              languages = { "vue" },
            },
          },
        },
        filetypes = { "typescript", "javascript", "javascriptreact", "typescriptreact", "vue" },
        -- Disable formatting to avoid conflicts with conform.nvim
        on_attach = function(client, bufnr)
          client.server_capabilities.documentFormattingProvider = false
          client.server_capabilities.documentRangeFormattingProvider = false
        end,
      })

      -- HTML LSP removed - not needed for Vue development
      -- Prettier handles HTML formatting, and Vue files get proper support from TypeScript LSP

      -- Override CSS LSP to include Vue support
      lspconfig.cssls.setup({
        filetypes = { "css", "vue", "scss", "less" },
        capabilities = capabilities,
        -- Disable formatting to avoid conflicts with conform.nvim
        on_attach = function(client, bufnr)
          client.server_capabilities.documentFormattingProvider = false
          client.server_capabilities.documentRangeFormattingProvider = false
        end,
      })

      -- Add Emmet Language Server with Vue support
      lspconfig.emmet_language_server.setup({
        filetypes = { "html", "css", "javascriptreact", "typescriptreact", "vue" },
        capabilities = capabilities,
      })

      -- Add Tailwind CSS Language Server
      lspconfig.tailwindcss.setup({
        capabilities = capabilities,
      })

      -- Add ESLint configuration with auto-fix on save
      lspconfig.eslint.setup({
        on_attach = function(client, bufnr)
          -- Disable formatting to avoid conflicts with conform.nvim
          client.server_capabilities.documentFormattingProvider = false
          client.server_capabilities.documentRangeFormattingProvider = false
          
          vim.api.nvim_create_autocmd("BufWritePre", {
            buffer = bufnr,
            command = "EslintFixAll",
          })
        end,
        on_new_config = function(config, new_root_dir)
          config.settings.workspaceFolder = {
            uri = vim.uri_from_fname(new_root_dir),
            name = vim.fn.fnamemodify(new_root_dir, ":t"),
          }
        end,
      })

      -- Add OmniSharp configuration for C# development
      local omnisharpCommand = vim.fn.stdpath("data") .. "/mason/bin/OmniSharp.cmd"
      lspconfig.omnisharp.setup({
        handlers = {
          ["textDocument/definition"] = require("omnisharp_extended").handler,
        },
        cmd = { omnisharpCommand },
        capabilities = capabilities,
        settings = {
          FormattingOptions = {
            EnableEditorConfigSupport = true,
            OrganizeImports = true,
          },
          RoslynExtensionsOptions = {
            DocumentAnalysisTimeoutMs = 30000,
            EnableAnalyzersSupport = true,
            EnableImportCompletion = true,
          },
          Sdk = {
            IncludePrereleases = true,
          },
        },
      })

      -- Add Go Language Server
      lspconfig.gopls.setup({
        capabilities = capabilities,
      })

      -- Enhanced LSP keymaps with special handling for OmniSharp
      -- Only set up keymaps for specific language servers, don't override all LSP keymaps
      vim.api.nvim_create_autocmd("LspAttach", {
        group = vim.api.nvim_create_augroup("VueLspConfig", {}),
        callback = function(ev)
          local client = vim.lsp.get_client_by_id(ev.data.client_id)
          local omnisharp = require("omnisharp_extended")

          if client.name == "omnisharp" then
            -- OmniSharp specific keymaps with telescope integration
            vim.keymap.set(
              "n",
              "gd",
              omnisharp.telescope_lsp_definition,
              { desc = "Go to definition", buffer = ev.buf }
            )

            vim.keymap.set(
              "n",
              "gi",
              omnisharp.telescope_lsp_implementation,
              { desc = "Go to implementation", buffer = ev.buf }
            )

            vim.keymap.set(
              "n",
              "gr",
              omnisharp.telescope_lsp_references,
              { desc = "Go to references", buffer = ev.buf }
            )

            vim.keymap.set(
              "n",
              "<leader>D",
              omnisharp.telescope_lsp_type_definition,
              { desc = "Go to type definition", buffer = ev.buf }
            )
          elseif client.name == "ts_ls" or client.name == "cssls" or client.name == "eslint" or client.name == "emmet_language_server" or client.name == "tailwindcss" or client.name == "gopls" then
            -- Only set up keymaps for Vue-related and other specific language servers
            -- Don't override keymaps for Godot LSP (gdscript) or other language servers
            vim.keymap.set(
              "n",
              "gd",
              vim.lsp.buf.definition,
              { desc = "Go to definition", buffer = ev.buf }
            )

            vim.keymap.set(
              "n",
              "gD",
              vim.lsp.buf.declaration,
              { desc = "Go to declaration", buffer = ev.buf }
            )

            vim.keymap.set(
              "n",
              "gi",
              vim.lsp.buf.implementation,
              { desc = "Go to implementation", buffer = ev.buf }
            )

            vim.keymap.set(
              "n",
              "gr",
              vim.lsp.buf.references,
              { desc = "Go to references", buffer = ev.buf }
            )

            vim.keymap.set(
              "n",
              "<leader>D",
              vim.lsp.buf.type_definition,
              { desc = "Go to type definition", buffer = ev.buf }
            )
          end
          -- For all other language servers (including gdscript), let the main LSP config handle keymaps
        end,
      })
    end,
  },
}
