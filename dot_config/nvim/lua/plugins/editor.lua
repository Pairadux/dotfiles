--[[
    editor.lua
    -------------
    This file is for plugins that modify general editor behavior.
    Include plugins for file navigation, editing enhancements,
    and overall improvements to the editor experience.
]]

return {

    { 'NMAC427/guess-indent.nvim', cond = false }, -- auto indent-detection; disabled in favor of ftplugin/formatter-driven indentation

    -- Mini {{{
    {
        'nvim-mini/mini.ai',
        -- Capitalised so the built-in an/in (treesitter selection) and al/il (buffer/line) stay reachable
        opts = {
            mappings = {
                around_next = 'aN',
                inside_next = 'iN',
                around_last = 'aL',
                inside_last = 'iL',
            },
        },
    },

    { 'nvim-mini/mini.align', opts = {} },

    {
        'nvim-mini/mini.files',
        cond = false,
        opts = {
            mappings = {
                go_in = '',
                go_in_plus = 'l',
                go_out = '',
                go_out_plus = 'h',
            },
        },
        keys = {
            {
                '<C-n>',
                function(...)
                    local mini_files = require 'mini.files'
                    if not mini_files.close() then
                        mini_files.open(...)
                    end
                end,
                desc = 'Toggle Mini.files',
            },
        },
    },

    { 'nvim-mini/mini.move', event = 'VeryLazy', opts = {} }, -- }}}

    -- Todo Comments {{{
    {
        'folke/todo-comments.nvim',
        event = 'VimEnter',
        dependencies = { 'nvim-lua/plenary.nvim' },
        opts = {
            signs = false,
            keywords = {
                IDEA = { icon = '󰟶 ', color = 'test' },
            },
        },
        keys = {
            {
                '<leader>ft',
                function()
                    ---@diagnostic disable-next-line: undefined-field
                    require('snacks').picker.todo_comments()
                end,
                desc = '[F]ind [T]odo',
            },
        },
    }, -- }}}

    -- Nvim Surround {{{
    {
        'kylechui/nvim-surround',
        version = '*', -- Use for stability; omit to use `main` branch for the latest features
        event = 'VeryLazy',
        opts = {},
    }, -- }}}

    -- Neo Tree {{{
    {
        'nvim-neo-tree/neo-tree.nvim',
        version = '*',
        cond = false,
        lazy = false,
        dependencies = {
            'nvim-lua/plenary.nvim',
            'nvim-mini/mini.icons', -- not strictly required, but recommended
            'MunifTanjim/nui.nvim',
        },
        keys = {
            { '<C-n>', '<cmd>Neotree toggle reveal<CR>', desc = 'NeoTree Toggle', silent = true },
        },
        opts = {
            close_if_last_window = true,
            window = {
                width = 30,
            },
            -- filesystem = {
            --     window = {
            --         mappings = {
            --             ['<C-n>'] = 'close_window',
            --         },
            --     },
            -- },
        },
    }, -- }}}

    -- Harpoon {{{
    {
        'ThePrimeagen/harpoon',
        branch = 'harpoon2',
        cond = false,
        event = 'VeryLazy',
        dependencies = { 'nvim-lua/plenary.nvim' },
        opts = {},
        keys = {
            -- stylua: ignore start
            { '<leader>oh',        function() require("harpoon").ui:toggle_quick_menu(require("harpoon"):list()) end, desc = '[O]pen [H]arpoon' },
            { '<leader><space>',   function() require('harpoon'):list():add()     end, desc = 'Harpoon Add' },
            { '<leader><BS>',      function() require('harpoon'):list():remove()  end, desc = 'Harpoon Remove' },
            { '<C-n>',             function() require('harpoon'):list():next()    end, desc = 'Harpoon Next Location' },
            { '<C-p>',             function() require('harpoon'):list():prev()    end, desc = 'Harpoon Previous Location' },
            { '<C-h>',             function() require('harpoon'):list():select(1) end, desc = 'Harpoon 1' },
            { '<C-j>',             function() require('harpoon'):list():select(2) end, desc = 'Harpoon 2' },
            { '<C-k>',             function() require('harpoon'):list():select(3) end, desc = 'Harpoon 3' },
            { '<C-l>',             function() require('harpoon'):list():select(4) end, desc = 'Harpoon 4' },
            -- stylua: ignore end
        },
    }, -- }}}

    -- Oil {{{
    {
        'stevearc/oil.nvim',
        lazy = false,
        cond = false,
        dependencies = { 'nvim-mini/mini.icons' },
        cmd = 'Oil',
        keys = {
            { '<leader>oo', '<cmd>Oil --preview<CR>', desc = '[O]pen [O]il' },
        },
        opts = {
            default_file_explorer = true,
            skip_confirm_for_simple_edits = true,
            watch_for_changes = true,
            columns = {
                'permissions',
                'size',
                'icon',
            },
            view_options = {
                show_hidden = true,
                is_always_hidden = function(name)
                    return name == '.git' or name == '.DS_Store'
                end,
            },
            keymaps = {
                ['h'] = 'actions.parent',
                ['l'] = 'actions.select',
                ['q'] = 'actions.close',
            },
            delete_to_trash = true,
        },
    }, -- }}}

    -- Yazi {{{
    {
        'mikavilpas/yazi.nvim',
        cmd = 'Yazi',
        dependencies = { 'folke/snacks.nvim' },
        keys = {
            {
                '<leader>oy',
                mode = { 'n', 'v' },
                '<cmd>Yazi<cr>',
                desc = '[O]pen [Y]azi',
            },
        },
        opts = {
            open_for_directories = false,
            keymaps = {
                show_help = '<f1>',
            },
        },
    }, -- }}}

    -- GrugFar {{{
    {
        'MagicDuck/grug-far.nvim',
        cmd = 'GrugFar',
        opts = {
            headerMaxWidth = 80,
            keymaps = {
                close = { n = '<C-c>' },
            },
        },
        keys = {
            {
                '<leader>sr',
                function()
                    local grug = require 'grug-far'
                    local ext = vim.bo.buftype == '' and vim.fn.expand '%:e'
                    grug.open {
                        transient = true,
                        prefills = {
                            filesFilter = ext and ext ~= '' and '*.' .. ext or nil,
                        },
                    }
                end,
                mode = { 'n', 'v' },
                desc = '[S]earch and [R]eplace',
            },
            {
                '<leader>si',
                function()
                    local grug = require 'grug-far'
                    grug.open { visualSelectionUsage = 'operate-within-range' }
                end,
                mode = { 'n', 'v' },
                desc = '[S]earch and Replace [I]n Range',
            },
        },
    }, -- }}}

    -- Nvim Autopairs {{{
    {
        'windwp/nvim-autopairs',
        event = 'InsertEnter',
        opts = {},
    }, -- }}}

    -- Vim Tmux Navigator {{{
    {
        'christoomey/vim-tmux-navigator',
        cond = false,
        keys = {
            { '<C-h>', '<cmd>TmuxNavigateLeft<CR>', desc = 'Tmux Window Left' },
            { '<C-l>', '<cmd>TmuxNavigateRight<CR>', desc = 'Tmux Window Right' },
            { '<C-A-j>', '<cmd>TmuxNavigateDown<CR>', desc = 'Tmux Window Down' },
            { '<C-A-k>', '<cmd>TmuxNavigateUp<CR>', desc = 'Tmux Window Up' },
        },
        cmd = {
            'TmuxNavigateLeft',
            'TmuxNavigateDown',
            'TmuxNavigateUp',
            'TmuxNavigateRight',
            'TmuxNavigatePrevious',
        },
    }, -- }}}

    -- WhichKey {{{
    {
        'folke/which-key.nvim',
        event = 'VimEnter', -- Sets the loading event to 'VimEnter'
        opts = {
            preset = 'helix',
            keys = {
                scroll_down = '<c-Down>',
                scroll_up = '<c-Up>',
            },
            filter = function(mapping)
                -- example to exclude mappings without a description
                return mapping.desc and mapping.desc ~= ''
            end,
            -- delay between pressing a key and opening which-key (milliseconds)
            -- this setting is independent of vim.o.timeoutlen
            delay = 0,
            icons = {
                mappings = vim.g.have_nerd_font,
            },
            -- Document existing key chains
            spec = {
                { '<leader>f', group = '[F]ind', icon = { icon = '', color = 'orange' } },
                { '<leader>a', group = '[A]I Chat', icon = { icon = '', color = 'orange' }, mode = { 'n', 'v' } },
                { '<leader>c', group = '[C]urrent', icon = { icon = '󰠶', color = 'orange' } },
                { '<leader>g', group = '[G]it', icon = { icon = '', color = 'orange' }, mode = { 'n', 'v' } },
                { '<leader>o', group = '[O]pen', icon = { icon = '', color = 'orange' } },
                { '<leader>s', group = '[S]earch', icon = { icon = '󰛔', color = 'orange' } },
                { '<leader>i', group = '[I]nsert', icon = { icon = '', color = 'orange' } },
                { '<leader>l', group = '[L]anguage', icon = { icon = '󰒋', color = 'orange' } },
                { '<leader>t', group = '[T]oggle', icon = { icon = '', color = 'orange' } },
                { '<leader>w', group = '[W]indow', icon = { icon = '', color = 'orange' } },
                { '<localleader>n', group = '[N]eorg', icon = { icon = '󰎚', color = 'blue' } },
                { '[', group = 'Prev' },
                { ']', group = 'Next' },
                { 'g', group = 'Goto' },
                { 'z', group = 'Fold' },
                { 'gx', desc = 'Open with system app' },
                -- TODO: add whichkey group for 'gr', also look into removing current LSP mappings for that
            },
        },
    }, -- }}}

    -- Flash {{{
    {
        'folke/flash.nvim',
        event = 'VeryLazy',
        opts = {
            -- jump = {
            --     autojump = true,
            -- },
            highlight = {
                backdrop = false,
            },
            modes = {
                char = {
                    highlight = { backdrop = false },
                },
            },
        },
        keys = {
            -- stylua: ignore start
            { 's', function() require('flash').jump() end, mode = { 'n' }, desc = 'Flash', },
            { 'S', mode = { 'n', 'x', 'o' }, function() require('flash').treesitter() end, desc = 'Flash Treesitter', },
            { 'r', mode = 'o', function() require('flash').remote() end, desc = 'Remote Flash', },
            { 'R', mode = { 'o', 'x' }, function() require('flash').treesitter_search() end, desc = 'Treesitter Search', },
            -- stylua: ignore end
        },
        config = function(_, opts)
            require('flash').setup(opts)
            vim.api.nvim_set_hl(0, 'FlashLabel', { link = 'IncSearch' })
        end,
    }, -- }}}

    -- ClaudeCode {{{
    {
        'coder/claudecode.nvim',
        enabled = false, -- replaced by codecompanion.nvim; flip to re-enable (and disable codecompanion's keys)
        dependencies = { 'folke/snacks.nvim' },
        config = true,
        -- `cmd` lets lazy.nvim create command stubs that load the plugin on first use,
        -- so `:ClaudeCode` and friends work on a fresh start. Without it, a keys-only
        -- spec defers loading until a <leader>a* mapping is pressed and the commands
        -- would not exist yet.
        cmd = {
            'ClaudeCode',
            'ClaudeCodeFocus',
            'ClaudeCodeSelectModel',
            'ClaudeCodeAdd',
            'ClaudeCodeSend',
            'ClaudeCodeTreeAdd',
            'ClaudeCodeStatus',
            'ClaudeCodeStart',
            'ClaudeCodeStop',
            'ClaudeCodeOpen',
            'ClaudeCodeClose',
            'ClaudeCodeDiffAccept',
            'ClaudeCodeDiffDeny',
            'ClaudeCodeCloseAllDiffs',
        },
        keys = {
            { '<leader>a', nil, desc = 'AI/Claude Code' },
            { '<leader>ac', '<cmd>ClaudeCode<cr>', desc = '[C]laude Toggle' },
            { '<leader>af', '<cmd>ClaudeCodeFocus<cr>', desc = '[C]laude [F]ocus ' },
            { '<leader>ar', '<cmd>ClaudeCode --resume<cr>', desc = '[C]laude [R]esume ' },
            { '<leader>aC', '<cmd>ClaudeCode --continue<cr>', desc = '[C]laude [C]ontinue ' },
            { '<leader>am', '<cmd>ClaudeCodeSelectModel<cr>', desc = '[M]odel Select ' },
            { '<leader>ab', '<cmd>ClaudeCodeAdd %<cr>', desc = '[A]dd Current [B]uffer' },
            { '<leader>as', '<cmd>ClaudeCodeSend<cr>', mode = 'v', desc = '[S]end to Claude' },
            {
                '<leader>aF',
                '<cmd>ClaudeCodeTreeAdd<cr>',
                desc = '[A]dd [F]ile',
                ft = { 'NvimTree', 'neo-tree', 'oil', 'minifiles', 'netrw', 'snacks_picker_list' },
            },
            -- Diff management
            { '<leader>aa', '<cmd>ClaudeCodeDiffAccept<cr>', desc = '[A]ccept diff' },
            { '<leader>ad', '<cmd>ClaudeCodeDiffDeny<cr>', desc = '[D]eny diff' },
        },
    }, -- }}}

    -- CodeCompanion {{{
    {
        'olimorris/codecompanion.nvim',
        version = '^20.0.0',
        dependencies = {
            -- Must track master when codecompanion is pinned to a release (codecompanion#377)
            { 'nvim-lua/plenary.nvim', branch = 'master' },
            'nvim-treesitter/nvim-treesitter',
        },
        cmd = {
            'CodeCompanion',
            'CodeCompanionChat',
            'CodeCompanionActions',
            'CodeCompanionCmd',
            'CodeCompanionCLI',
            'CodeCompanionCodeReview',
        },
        keys = {
            { '<leader>ac', '<cmd>CodeCompanionChat Toggle<cr>', mode = { 'n', 'v' }, desc = '[C]hat Toggle' },
            {
                '<leader>ab',
                function()
                    require('codecompanion').toggle { window_opts = { layout = 'buffer' } }
                end,
                mode = { 'n', 'v' },
                desc = 'Chat Toggle in [B]uffer',
            },
            {
                '<leader>ai',
                function()
                    -- New chat in a float under the cursor for one-off questions; a visual selection is included
                    require('codecompanion').chat {
                        window_opts = { layout = 'float', relative = 'cursor', row = 1, col = 0, width = 0.6, height = 0.4 },
                    }
                end,
                mode = { 'n', 'v' },
                desc = '[I]nline Chat at Cursor',
            },
            { '<leader>aa', '<cmd>CodeCompanionChat Add<cr>', mode = 'v', desc = '[A]dd Selection to Chat' },
            { '<leader>ap', '<cmd>CodeCompanionActions<cr>', mode = { 'n', 'v' }, desc = 'Action [P]alette' },
            { '<leader>an', '<cmd>CodeCompanionChat<cr>', desc = '[N]ew Chat' },
        },
        opts = {
            -- Chat only: Claude Code over ACP with the default (non-yolo) command,
            -- authenticated by the existing Claude Code login
            interactions = {
                chat = { adapter = 'claude_code' },
            },
            adapters = {
                acp = {
                    -- Start every session read-only; otherwise the agent defaults to `auto`,
                    -- which lets Claude edit files and run commands without asking
                    claude_code = function()
                        return require('codecompanion.adapters').extend('claude_code', {
                            defaults = {
                                session_config_options = { mode = 'plan' },
                            },
                        })
                    end,
                },
            },
            display = {
                chat = {
                    window = { layout = 'vertical', position = 'right', width = 0.33 },
                },
            },
        },
    }, -- }}}
}
