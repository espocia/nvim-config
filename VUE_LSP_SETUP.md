# Vue.js LSP Integration

This configuration extends the main LSP setup with comprehensive Vue.js development support based on the working setup from `nvim.vue.bak`.

## Features

- **Vue Language Server**: Full Vue.js support with TypeScript integration
- **ESLint Integration**: Auto-fix on save for JavaScript/TypeScript files
- **TypeScript Support**: Enhanced TypeScript language server with Vue plugin
- **HTML/CSS Support**: Language servers for HTML and CSS files with Vue support
- **Emmet Support**: HTML/CSS snippets in Vue files
- **Tailwind CSS**: Tailwind CSS language server support
- **Python Support**: Pyright language server for Python development
- **XML Support**: Lemminx language server for XML files
- **C# Support**: OmniSharp language server with enhanced navigation
- **Go Support**: Go language server

## Language Servers Included

- `vue-language-server` - Vue.js template and script support
- `typescript-language-server` - TypeScript support with Vue plugin integration
- `eslint-lsp` - JavaScript/TypeScript linting
- `emmet-ls` - Emmet snippets for HTML/CSS/Vue files
- `css-lsp` - CSS support with Vue file support
- `tailwindcss-language-server` - Tailwind CSS support
- `pyright` - Python support
- `lemminx` - XML support
- `gopls` - Go support

## Key Features

### Vue.js Development
- Full Vue.js syntax highlighting and IntelliSense
- TypeScript support within Vue components
- Template syntax support
- Component navigation and refactoring
- Emmet snippets in Vue templates

### Enhanced Navigation
- **OmniSharp**: Uses telescope for enhanced navigation (gd, gi, gr, <leader>D)
- **Other LSPs**: Standard LSP navigation (gd, gD, gi, gr)

### Auto-formatting
- **Prettier**: Handles all formatting for Vue, HTML, CSS, JavaScript, and TypeScript files
- **ESLint**: Auto-fix on save for JavaScript/TypeScript files (linting only, no formatting)
- **No Conflicts**: LSP servers have formatting disabled to prevent conflicts with Prettier

## Keymaps

### Common LSP Keymaps
- `<leader>ca` - Code actions
- `<leader>rn` - Rename symbol
- `<leader>e` - Display errors
- `K` - Hover information

### Navigation
- `gd` - Go to definition
- `gD` - Go to declaration
- `gi` - Go to implementation
- `gr` - Go to references

## Installation

The configuration is automatically loaded when you restart Neovim. Mason will automatically install the required language servers.

## Architecture

This Vue LSP configuration works as an **extension** to the main LSP setup in `init.lua`:
- The main `init.lua` handles Mason setup and basic LSP configuration
- The Vue LSP config extends this with Vue-specific language server configurations
- This approach avoids conflicts and duplication while providing comprehensive Vue support

## Configuration Notes

1. **OmniSharp Path**: The OmniSharp configuration uses the Mason-installed binary path.

2. **ESLint**: Make sure you have an ESLint configuration file in your project root for the auto-fix functionality to work.

3. **Vue Project Setup**: For full Vue.js support, ensure your project has the necessary dependencies and configuration files.

## Troubleshooting

- Run `:Mason` to check if all language servers are installed
- Use `:LspInfo` to see which language servers are active for the current buffer
- Check `:checkhealth` for any configuration issues

### Common Issues

1. **Vue files not getting proper LSP support**: Ensure that both `vue-language-server` and `typescript-language-server` are properly configured and running. You can check this with `:LspInfo` when in a Vue file.

2. **TypeScript errors in Vue files**: Make sure `typescript-language-server` is handling TypeScript files and that your project has proper TypeScript configuration.

3. **Leader E keymap**: The `<leader>e` keymap is used for LSP diagnostics. Your original netrw keymap should still work.

4. **Formatting Issues**: If formatting looks weird or inconsistent:
   - Make sure Prettier is installed via Mason (`:Mason`)
   - Check that LSP servers have formatting disabled (they should only provide linting)
   - Use `<leader>f` to manually format files
   - Ensure your project has a `.prettierrc` or `prettier.config.js` file for consistent formatting

5. **HTML LSP Removed**: The HTML language server was removed because:
   - It was causing spawning errors
   - Not essential for Vue development
   - Prettier handles HTML formatting better
   - TypeScript LSP provides sufficient HTML support in Vue files

## File Types Supported

- `.vue` - Vue.js components
- `.js`, `.jsx` - JavaScript files
- `.ts`, `.tsx` - TypeScript files
- `.html` - HTML files
- `.css`, `.scss`, `.less` - CSS files
- `.py` - Python files
- `.xml` - XML files
- `.cs` - C# files
- `.go` - Go files

## Treesitter Languages

The following languages are automatically installed for syntax highlighting:
- `vue`, `typescript`, `javascript`, `tsx`, `css`, `scss`, `json`, `jsonc`
