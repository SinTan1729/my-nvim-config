return {
    'nvim-treesitter/nvim-treesitter',
    build = ':TSUpdate',
    lazy = false,
    branch = 'main',
    dependencies = {
        {
            'faergeek/Comment.nvim',
            branch = 'nvim-0.12-compatibility',
            commit = '9386e876191b455d30a66dd97ecdb0e4dac4ef0f',
            opts = {},
        },
        {
            'nvim-treesitter/nvim-treesitter-textobjects',
            init = function()
                vim.g.no_plugin_maps = true
            end,
            opts = {
                select = { lookahead = true },
                move = { set_jumps = true },
            },
        },
        {
            'nvim-treesitter/nvim-treesitter-context',
            opts = {
                enable = true,
                max_lines = 3,
                multiline_threshold = 1,
                mode = 'cursor',
            },
        }
    },
    opts = {
        ts_filetypes = {
            'lua', 'vim', 'vimdoc', 'yaml', 'dockerfile',
            'bash', 'json', 'python', 'fish', 'diff',
            'toml', 'ini', 'caddy', 'c', 'markdown' },
    },
    config = function(_, opts)
        local ts = require('nvim-treesitter')
        local map = vim.keymap.set

        ts.install(opts.ts_filetypes):wait(60000)

        local group = vim.api.nvim_create_augroup('treesitter', { clear = true })
        vim.api.nvim_create_autocmd('FileType', {
            desc = 'Configure treesitter based movements',
            group = group,
            pattern = opts.ts_filetypes,
            callback = function(args)
                vim.treesitter.start()
                vim.bo.indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"

                local tobj_select = require('nvim-treesitter-textobjects.select')
                local tobj_select_maps = {
                    -- You can use the capture groups defined in textobjects.scm
                    ['a='] = { query = '@assignment.outer', desc = 'Select outer part of an assignment' },
                    ['i='] = { query = '@assignment.inner', desc = 'Select inner part of an assignment' },
                    ['l='] = { query = '@assignment.lhs', desc = 'Select left hand side of an assignment' },
                    ['r='] = { query = '@assignment.rhs', desc = 'Select right hand side of an assignment' },

                    ['aa'] = { query = '@parameter.outer', desc = 'Select outer part of a parameter/argument' },
                    ['ia'] = { query = '@parameter.inner', desc = 'Select inner part of a parameter/argument' },

                    ['ai'] = { query = '@conditional.outer', desc = 'Select outer part of a conditional' },
                    ['ii'] = { query = '@conditional.inner', desc = 'Select inner part of a conditional' },

                    ['al'] = { query = '@loop.outer', desc = 'Select outer part of a loop' },
                    ['il'] = { query = '@loop.inner', desc = 'Select inner part of a loop' },

                    ['af'] = { query = '@call.outer', desc = 'Select outer part of a function call' },
                    ['if'] = { query = '@call.inner', desc = 'Select inner part of a function call' },

                    ['am'] = { query = '@function.outer', desc = 'Select outer part of a method/function definition' },
                    ['im'] = { query = '@function.inner', desc = 'Select inner part of a method/function definition' },

                    ['ac'] = { query = '@class.outer', desc = 'Select outer part of a class' },
                    ['ic'] = { query = '@class.inner', desc = 'Select inner part of a class' },
                }
                for key, spec in pairs(tobj_select_maps) do
                    map({ 'o', 'x' }, key, function()
                        tobj_select.select_textobject(spec.query, 'textobjects')
                    end, { buf = args.buf, desc = spec.desc })
                end

                local tobj_move = require('nvim-treesitter-textobjects.move')
                local tobj_move_maps = {
                    goto_next_start = {
                        [']f'] = { query = '@call.outer', desc = 'Next function call start' },
                        [']m'] = { query = '@function.outer', desc = 'Next method/function def start' },
                        [']c'] = { query = '@class.outer', desc = 'Next class start' },
                        [']i'] = { query = '@conditional.outer', desc = 'Next conditional start' },
                        [']l'] = { query = '@loop.outer', desc = 'Next loop start' },

                        -- You can pass a query group to use query from `queries/<lang>/<query_group>.scm file in your runtime path.
                        -- Below example nvim-treesitter's `locals.scm` and `folds.scm`. They also provide highlights.scm and indent.scm.
                        [']s'] = { query = '@scope', query_group = 'locals', desc = 'Next scope' },
                        [']z'] = { query = '@fold', query_group = 'folds', desc = 'Next fold' },
                    },
                    goto_next_end = {
                        [']F'] = { query = '@call.outer', desc = 'Next function call end' },
                        [']M'] = { query = '@function.outer', desc = 'Next method/function def end' },
                        [']C'] = { query = '@class.outer', desc = 'Next class end' },
                        [']I'] = { query = '@conditional.outer', desc = 'Next conditional end' },
                        [']L'] = { query = '@loop.outer', desc = 'Next loop end' },
                    },
                    goto_previous_start = {
                        ['[f'] = { query = '@call.outer', desc = 'Prev function call start' },
                        ['[m'] = { query = '@function.outer', desc = 'Prev method/function def start' },
                        ['[c'] = { query = '@class.outer', desc = 'Prev class start' },
                        ['[i'] = { query = '@conditional.outer', desc = 'Prev conditional start' },
                        ['[l'] = { query = '@loop.outer', desc = 'Prev loop start' },
                    },
                    goto_previous_end = {
                        ['[F'] = { query = '@call.outer', desc = 'Prev function call end' },
                        ['[M'] = { query = '@function.outer', desc = 'Prev method/function def end' },
                        ['[C'] = { query = '@class.outer', desc = 'Prev class end' },
                        ['[I'] = { query = '@conditional.outer', desc = 'Prev conditional end' },
                        ['[L'] = { query = '@loop.outer', desc = 'Prev loop end' },
                    },
                }
                for group_name, move_group in pairs(tobj_move_maps) do
                    for key, spec in pairs(move_group) do
                        map({ 'n', 'o', 'x' }, key, function()
                            tobj_move[group_name](spec.query, 'textobjects')
                        end, { buf = args.buf, desc = spec.desc })
                    end
                end
            end,
        })
    end,
}
