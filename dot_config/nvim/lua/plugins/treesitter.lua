--[[
  treesitter.lua
  ------------------
  This file is for plugins that integrate with Tree-sitter.
  Add plugins for advanced syntax highlighting, parsing, and structural code analysis.
]]

return {
    {
        'nvim-treesitter/nvim-treesitter',
        branch = 'main',
        version = false,
        -- Not ':TSUpdate': it returns before parsers are built, so `Lazy! sync | qa` (topgrade) quits mid-update.
        build = function()
            require('nvim-treesitter').update(nil, { summary = true }):wait(300000)
        end,
        lazy = false,
        config = function()
            local ts = require 'nvim-treesitter'

            -- Parser names, not filetypes (`bash` covers `sh`, `tsx` covers `typescriptreact`).
            -- Installed up front; any other language nvim-treesitter knows is installed on first use.
            local parsers = {
                'bash',
                'c',
                'dart',
                'diff',
                'html',
                'lua',
                'luadoc',
                'markdown',
                'markdown_inline',
                'query',
                'vim',
                'vimdoc',
                'go',
                'gowork',
                'gomod',
                'gosum',
                'sql',
                'gotmpl',
                'json',
                'toml',
                'yaml',
                'hyprlang',
                'comment',
                'regex',
                'css',
                'javascript',
                'latex',
                'scss',
                'svelte',
                'tsx',
                'typst',
                'vue',
                'gdscript',
                'gdshader',
                'godot_resource',
            }

            ts.install(parsers)

            --- Start treesitter highlighting and indentation in `buf`, if a parser for `lang` exists.
            --- @param buf integer
            --- @param lang string
            local function attach(buf, lang)
                if not vim.api.nvim_buf_is_valid(buf) or not vim.treesitter.language.add(lang) then
                    return
                end
                vim.treesitter.start(buf, lang)
                -- gdscript uses Neovim's bundled indent/gdscript.vim (recommended tabs, width 4);
                -- languages without an indent query keep their regular indent script.
                if lang ~= 'gdscript' and vim.treesitter.query.get(lang, 'indents') then
                    vim.bo[buf].indentexpr = ts.indentexpr
                end
            end

            local available = ts.get_available()
            vim.api.nvim_create_autocmd('FileType', {
                callback = function(args)
                    local lang = vim.treesitter.language.get_lang(args.match)
                    if not lang then
                        return
                    end
                    if vim.list_contains(available, lang) and not vim.list_contains(ts.get_installed 'parsers', lang) then
                        ts.install(lang):await(vim.schedule_wrap(function()
                            attach(args.buf, lang)
                        end))
                    else
                        attach(args.buf, lang)
                    end
                end,
            })
        end,

        -- There are additional nvim-treesitter modules that you can use to interact
        -- with nvim-treesitter. You should go explore a few and see what interests you:
        --
        --    - Incremental selection: Included, see `:help nvim-treesitter-incremental-selection-mod`
        --    - Show your current context: https://github.com/nvim-treesitter/nvim-treesitter-context
        --    - Treesitter + textobjects: https://github.com/nvim-treesitter/nvim-treesitter-textobjects
    },
}
