return {
    'nvim-treesitter/nvim-treesitter',
    dependencies = {
        {
            'cxwx/rainbow-delimiters.nvim',
            branch = 'fix-vim-query-v2-grammar',
            commit = '1a2cdbde538a5b18c3179930ead83b2218b2ed40',
        }
    },
    opts = function(_, opts)
        local extra_filetypes = {
            'rust', 'ocaml', 'html', 'javascript', 'css',
            'go', 'haskell', 'regex', 'xml', 'markdown_inline',
            'cpp', 'typst', 'just' }
        table.move(extra_filetypes, 1, #extra_filetypes, #opts.ts_filetypes + 1, opts.ts_filetypes)
        return opts
    end,
}
