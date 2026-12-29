return {
    'neovim/nvim-lspconfig',
    dependencies = {
        { 'smjonas/inc-rename.nvim',     opts = {} },
        { 'aznhe21/actions-preview.nvim' },
        {
            'chrisgrieser/nvim-lsp-endhints',
            event = 'LspAttach',
            opts = {},
        },
    },
    config = function()
        local map = vim.keymap.set
        local lsp = vim.lsp

        -- Helper function for LSP configs
        local lsp_config = function(server, config)
            lsp.config(server, config)
            lsp.enable(server)
        end

        local group = vim.api.nvim_create_augroup('lspconfig', { clear = true })
        vim.api.nvim_create_autocmd('LspAttach', {
            desc = 'Configure LSP based movements',
            group = group,
            callback = function(args)
                local buf = args.buf
                map('n', '<localleader>k', lsp.buf.hover,
                    { buf = buf, desc = 'Hover using LSP' })
                map({ 'v', 'n' }, '<localleader>a', require('actions-preview').code_actions,
                    { buf = buf, desc = 'Preview LSP actions' })
                map('n', '<localleader>f', lsp.buf.definition,
                    { buf = buf, desc = 'Jump to definition' })
                map('n', '<localleader>i', lsp.buf.references,
                    { buf = buf, desc = 'List all uses' })
                map('n', '<localleader>d', vim.diagnostic.open_float,
                    { buf = buf, desc = 'Show current diagnostic message' })
                map('n', '<localleader>n', vim.diagnostic.goto_next,
                    { buf = buf, desc = 'Go to next diagnostic message' })
                map('n', '<localleader>N', vim.diagnostic.goto_prev,
                    { buf = buf, desc = 'Go to previous diagnostic message' })
                map('n', '<leader>r', function() return ':IncRename ' .. vim.fn.expand('<cword>') end,
                    { buf = buf, expr = true, desc = 'Rename variable using LSP' })
            end,
        })

        -- Python
        lsp.enable('ty')
        lsp_config('ruff', {
            init_options = {
                settings = {
                    lineLength = 100,
                    configuration = {
                        format = {
                            ['quote-style'] = 'single'
                        }
                    },
                },
            },
        })

        -- Golang
        lsp_config('gopls', {
            settings = {
                gopls = {
                    hints = {
                        rangeVariableTypes = true,
                        parameterNames = true,
                        constantValues = true,
                        assignVariableTypes = true,
                        compositeLiteralFields = true,
                        compositeLiteralTypes = true,
                        functionTypeParameters = true,
                    },
                    analyses = {
                        inline = false,
                    },
                },
            },
        })

        -- Lua
        lsp_config('luals', {
            cmd = { 'lua-language-server' },
            filetypes = { 'lua' },
            settings = {
                Lua = {
                    diagnostics = { globals = { 'vim' } },
                    telemetry = { enable = false },
                    hint = { enable = true },
                    format = {
                        defaultConfig = {
                            quote_style = 'single',
                        },
                    },
                },
            },
        })
        vim.api.nvim_create_autocmd('LspAttach', {
            desc = 'Hack to make the diagnostics appear at launch',
            group = group,
            callback = function(args)
                if vim.bo[args.buf].filetype ~= 'lua' then return end
                vim.defer_fn(function()
                    vim.api.nvim_buf_call(args.buf, function()
                        local view = vim.fn.winsaveview()
                        if vim.bo.modified then
                            return
                        end
                        vim.cmd('silent keepjumps normal! >>')
                        vim.cmd('silent keepjumps undo')
                        vim.fn.winrestview(view)
                    end)
                end, 1000)
            end,
        })

        -- Harper grammar checker
        lsp_config('harper', {
            cmd = { 'harper-ls', '--stdio' },
            filetypes = { 'markdown', 'text', 'asciidoc', 'tex', 'typst' },
            settings = {
                ['harper-ls'] = {
                    diagnosticSeverity = 'hint',
                    dialect = 'American',
                    isolateEnglish = true,
                    linters = {
                        SpellCheck = false, -- Delegate spelling to Neovim
                    },
                },
            },
        })

        -- Typst
        lsp_config('tinymist', {
            settings = {
                formatterMode = 'typstyle',
                exportPdf = 'onSave',
                semanticTokens = 'enable',
                lint = {
                    when = 'onType',
                    enabled = true,
                },
            }
        })
        vim.api.nvim_create_autocmd('FileType', {
            desc = 'Typst keymaps',
            group = group,
            pattern = { 'typst' },
            callback = function(args)
                local buf = args.buf
                map({ 'n' }, '<localleader>lv', function()
                        local filepath = vim.api.nvim_buf_get_name(0)
                        local pdf_path = filepath:gsub('%.typ$', '.pdf')
                        if vim.fn.filereadable(pdf_path) == 0 then
                            vim.cmd('LspTinymistExportPdf')
                        end
                        vim.system({ 'xdg-open', pdf_path })
                    end,
                    { buf = buf, desc = 'Preview LSP actions' })
            end,
        })

        -- Misc
        lsp.enable({ 'bashls', 'fish_lsp', 'hls', 'ts_ls', 'tombi', 'just' })

        vim.api.nvim_create_autocmd('FileType', {
            desc = 'Warn about failed LSP configs',
            group = group,
            pattern = { 'lua', 'python', 'rust', 'fish', 'bash',
                'sh', 'go', 'haskell', 'javascript' },
            callback = function(args)
                local bufnr = args.buf
                local tick = vim.api.nvim_buf_get_changedtick(bufnr)

                vim.defer_fn(function()
                    if not vim.api.nvim_buf_is_valid(bufnr) then return end
                    if not vim.api.nvim_buf_is_loaded(bufnr) then return end
                    if vim.api.nvim_buf_get_changedtick(bufnr) ~= tick then return end

                    local clients = vim.lsp.get_clients({ bufnr = bufnr })
                    if #clients <= 0 then
                        vim.notify('No LSP attached\n(possible startup failure)',
                            vim.log.levels.WARN)
                    end
                end, 2000)
            end,
        })
    end,
}
