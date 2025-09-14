-- Java Development Tools Language Server (jdtls) configuration
-- This plugin provides Java LSP features like completion, diagnostics, and refactoring
return {
  'mfussenegger/nvim-jdtls',
  ft = 'java', -- Only load when opening Java files
  config = function()
    local jdtls = require('jdtls')

    -- Find root of Java project by looking for common project markers
    local root_markers = { ".git", "mvnw", "gradlew", "pom.xml", "build.gradle" }
    local root_dir = require('jdtls.setup').find_root(root_markers)

    -- Path setup for jdtls installed via Mason
    local jdtls_path = vim.fn.stdpath('data') .. '/mason/packages/jdtls'
    local path_to_jar = jdtls_path .. '/plugins/org.eclipse.equinox.launcher_*.jar'
    local path_to_config = jdtls_path .. '/config_linux'

    -- Create unique workspace directory for each project
    -- This prevents conflicts between different Java projects
    local workspace_dir = vim.fn.stdpath('data') .. '/workspace/' .. vim.fn.fnamemodify(root_dir, ':p:h:t')

    local config = {
      -- Java command to start the language server
      cmd = {
        'java',
        -- Eclipse JDT LS specific configuration
        '-Declipse.application=org.eclipse.jdt.ls.core.id1',
        '-Dosgi.bundles.defaultStartLevel=4',
        '-Declipse.product=org.eclipse.jdt.ls.core.product',
        '-Dlog.protocol=true',
        '-Dlog.level=ALL',
        -- JVM memory settings - adjust based on project size
        '-Xms1g', -- Initial heap size: 1GB
        '-Xmx2G', -- Maximum heap size: 2GB
        -- Java 9+ module system compatibility
        '--add-modules=ALL-SYSTEM',
        '--add-opens', 'java.base/java.util=ALL-UNNAMED',
        '--add-opens', 'java.base/java.lang=ALL-UNNAMED',

        '-jar', vim.fn.glob(path_to_jar),
        '-configuration', path_to_config,
        '-data', workspace_dir,
      },

      root_dir = root_dir,

      -- Language server settings
      settings = {
        java = {
          eclipse = {
            downloadSources = true, -- Download source JARs for better navigation
          },
          configuration = {
            updateBuildConfiguration = "interactive", -- Ask before updating build config
          },
          maven = {
            downloadSources = true, -- Download Maven dependency sources
          },
          -- Code lens features (shows references/implementations above methods)
          implementationsCodeLens = {
            enabled = true,
          },
          referencesCodeLens = {
            enabled = true,
          },
          references = {
            includeDecompiledSources = true, -- Include decompiled sources in references
          },
          format = {
            enabled = true, -- Enable code formatting
          },
        },
        signatureHelp = { enabled = true }, -- Show method signatures while typing
        completion = {
          -- Static methods that appear first in completion suggestions
          favoriteStaticMembers = {
            "org.hamcrest.MatcherAssert.assertThat",
            "org.hamcrest.Matchers.*",
            "org.hamcrest.CoreMatchers.*",
            "org.junit.jupiter.api.Assertions.*",
            "java.util.Objects.requireNonNull",
            "java.util.Objects.requireNonNullElse",
            "org.mockito.Mockito.*",
          },
        },
        contentProvider = { preferred = 'fernflower' }, -- Decompiler preference
        extendedClientCapabilities = jdtls.extendedClientCapabilities,
        sources = {
          organizeImports = {
            starThreshold = 9999, -- Use explicit imports instead of star imports
            staticStarThreshold = 9999,
          },
        },
        codeGeneration = {
          toString = {
            -- Template for generated toString methods
            template = "${object.className}{${member.name()}=${member.value}, ${otherMembers}}",
          },
          useBlocks = true, -- Always use braces for code blocks
        },
      },

      init_options = {
        bundles = {}, -- Additional bundles (e.g., for debugging, testing)
        -- Disable status notifications
        statusSupport = false,
      },
    }

    -- Start or attach to jdtls language server
    -- This will either start a new server or connect to existing one for this project
    jdtls.start_or_attach(config)
  end,
}

