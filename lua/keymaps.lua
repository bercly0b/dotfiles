local map = vim.api.nvim_set_keymap
local default_opts = { noremap = true, silent = true }

-- buffer resize
map('n', '<leader>=', ':exe "vertical resize +10"<CR>', default_opts)
map('n', '<leader>-', ':exe "vertical resize -10"<CR>', default_opts)

-- Switch CWD to the directory of the open buffer
map('n', '<leader>cd', ':cd %:p:h<cr>:pwd<cr>', { silent = true })

map('n', '<leader>n', ':noh<CR>', default_opts)

-- add new line in normal mode
map('n', '<S-CR>', 'O<Esc>j', { silent = true })
map('n', '<CR>', 'o<Esc>k', { silent = true })

-- do not jump on search word
map('n', '*', '*``', { silent = true })

-- copy/paste snippet
map('v', '<c-c>', '"*y', default_opts)
map('n', '<c-v>', '"*p', default_opts)

-- go to next/prev buffer
map('n', 'gn', ':bn<CR>', default_opts)
map('n', 'gp', ':bp<CR>', default_opts)

map('i', 'jk', '<ESC>', default_opts)

map('v', 'p', '"_dP', default_opts)

-- Open GH
map('n', '<C-g>h', ':OpenGithubFile<CR>', default_opts)

-- Bufexplorer
map('n', '<leader>o', ':BufExplorer<CR>', default_opts)

-- Fugitive
map('n', '<leader>gs', ':Gstatus<CR>', default_opts)
-- Fugitive Conflict Resolution
map('n', '<leader>gd', ':Gvdiff!<CR>', default_opts)
map('n', 'gdh', ':diffget //2<CR>', default_opts)
map('n', 'gdl', ':diffget //3<CR>', default_opts)
-- Gitsigns
map('n', 'gb', ':Gitsigns toggle_current_line_blame<CR>', default_opts)

-- tree
map('n', '<leader><leader>', ':NvimTreeToggle<CR>', default_opts)
map('n', '<leader>r', ':NvimTreeRefresh<CR>', default_opts)
map('n', '<leader>/', ':NvimTreeFindFile<CR>', default_opts)

-- telescope
map('n', '<Leader>f', ':Telescope find_files<CR>', default_opts)
map('n', '<Leader>a', ':Telescope live_grep<CR>', default_opts)
map('n', '<Leader>w', ':Telescope grep_string<CR>', default_opts)

-- lsp
map('n', 'K', '<cmd>lua vim.lsp.buf.hover()<CR>', default_opts)
map('n', 'L', '<cmd>lua vim.diagnostic.open_float()<CR>', default_opts)

map('n', 'gd', '<cmd>lua vim.lsp.buf.definition()<CR>', default_opts)
map('n', 'gD', '<cmd>lua vim.lsp.buf.declaration()<CR>', default_opts)
map('n', 'gt', '<cmd>lua vim.lsp.buf.type_definition()<CR>', default_opts)
map('n', 'gi', '<cmd>lua vim.lsp.buf.implementation()<CR>', default_opts)
map('n', 'ga', '<cmd>lua vim.lsp.buf.code_action()<CR>', default_opts)

-- linters
map('n', '<c-[>', '<cmd>lua vim.diagnostic.goto_prev()<CR>', default_opts)
map('n', '<c-]>', '<cmd>lua vim.diagnostic.goto_next()<CR>', default_opts)
map('n', 'gs', '<cmd>lua vim.lsp.buf.format({ async = true })<CR>', default_opts)


map('n', '<c-s>o', '<cmd>so ~/.config/nvim/init.vim<CR>', { silent = false, noremap = true })

-- In a Rex pane without tmux, C-h/j/k/l leave vim at the edge split and focus
-- the next Rex pane. vim-tmux-navigator only does that for tmux.
if vim.env.REX_BLOCK and not vim.env.TMUX then
    local directions = { h = 'left', j = 'down', k = 'up', l = 'right' }
    for key, direction in pairs(directions) do
        vim.keymap.set('n', '<C-' .. key .. '>', function()
            local window = vim.api.nvim_get_current_win()
            vim.cmd.wincmd(key)
            if vim.api.nvim_get_current_win() == window then
                vim.system({ 'rex', 'focus', direction, '--wrap' })
            end
        end, { silent = true })
    end
end

-- json prettify
vim.cmd('command! JSONprettify %!python -m json.tool')
-- Rename
vim.cmd('command! Rename lua vim.lsp.buf.rename()')
