return {
    'ibhagwan/fzf-lua',
    opts = function()
        local fzf = require('fzf-lua')
        return {
            actions = {
                files = {
                    ['enter'] = fzf.actions.file_edit,
                    ['ctrl-o'] = function()
                        local filename = fzf.config.__resume_data.last_query
                        vim.cmd.edit(filename)
                    end,
                },
            },
        }
    end,
    config = function(_, opts)
        local fzf = require('fzf-lua')
        local map = vim.keymap.set
        fzf.setup(opts)
        -- Setup the familiar fzf.nvim commands
        fzf.setup_fzfvim_cmds()
        map('n', '<leader>f', fzf.files,
            { silent = true, desc = 'Find files using fzf' })
        map('n', '<leader>b', fzf.buffers,
            { desc = 'Search buffers and go' })
        map('n', '<leader>g', fzf.live_grep_native,
            { desc = 'Live grep the current project' })
    end,
}
