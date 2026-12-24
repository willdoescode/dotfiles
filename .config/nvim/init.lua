-- init.lua
vim.g.mapleader = " "
vim.g.maplocalleader = " "

local opt = vim.opt
local g = vim.g

-- Speed up startup
g.loaded_python3_provider = 0
g.loaded_node_provider = 0
g.loaded_perl_provider = 0
g.loaded_ruby_provider = 0
g.loaded_gzip = 1
g.loaded_zip = 1
g.loaded_zipPlugin = 1
g.loaded_tar = 1
g.loaded_tarPlugin = 1

-- Basic settings
opt.hidden = true
opt.number = true
opt.relativenumber = true
opt.termguicolors = true
opt.updatetime = 100
opt.timeoutlen = 300
opt.scrolloff = 8
opt.shortmess:append("sIc")
opt.lazyredraw = true
opt.showmode = false

-- Additional UI improvements
opt.cursorline = true           -- Highlight current line
opt.signcolumn = "yes"          -- Always show sign column
opt.colorcolumn = "80"          -- Show line length marker
opt.list = true                 -- Show invisible characters
opt.listchars = {               -- Define invisible characters
  tab = "→ ",
  trail = "·",
  extends = "▶",
  precedes = "◀",
}
opt.splitright = true           -- Open vertical splits to the right
opt.splitbelow = true           -- Open horizontal splits below
opt.wrap = false               -- Disable line wrapping

-- Indentation settings (global)
opt.expandtab = true      -- Use spaces instead of tabs
opt.shiftwidth = 2        -- Size of an indent
opt.tabstop = 2          -- Size of a tab
opt.softtabstop = 2      -- Size of a soft tab
opt.autoindent = true    -- Copy indent from current line when starting new line
opt.smartindent = true   -- Smart autoindenting on new lines

-- Transparency settings
vim.api.nvim_set_hl(0, "Normal", { bg = "none" })
vim.api.nvim_set_hl(0, "NormalFloat", { bg = "none" })

-- Better completion performance
opt.complete:remove({ 'i' })
opt.completeopt = 'menuone,noselect'

-- File settings
opt.backup = false
opt.writebackup = false
opt.undofile = true
opt.swapfile = false

-- Search
opt.ignorecase = true
opt.smartcase = true
opt.hlsearch = true      -- Highlight search results
opt.incsearch = true     -- Show search matches as you type

-- Mouse and clipboard integration
opt.mouse = "a"                               -- Enable mouse support
-- Use system clipboard. Set right after startup instead of during it, because
-- setting it makes Neovim look for pbcopy/pbpaste before the first screen draws.
vim.schedule(function()
  opt.clipboard = "unnamedplus"
end)

-- Create in a function to ensure all dependencies are loaded
local function setup_keymaps()
  -- Clear the space key first
  vim.keymap.set({ 'n', 'v' }, '<Space>', '<Nop>', { silent = true })

  -- Essential keymaps with descriptive names for which-key
  vim.keymap.set('n', '<leader>w', ':w<CR>', { silent = true, desc = "Save file" })
  vim.keymap.set('n', '<leader>q', ':q<CR>', { silent = true, desc = "Quit" })
  vim.keymap.set('n', '<leader>h', ':nohl<CR>', { silent = true, desc = "Clear highlights" })

  -- Additional keymaps
  vim.keymap.set('n', '<C-s>', ':w<CR>', { silent = true, desc = "Save file" })
  vim.keymap.set('n', '<C-h>', '<C-w>h', { desc = "Move to left window" })
  vim.keymap.set('n', '<C-j>', '<C-w>j', { desc = "Move to bottom window" })
  vim.keymap.set('n', '<C-k>', '<C-w>k', { desc = "Move to top window" })
  vim.keymap.set('n', '<C-l>', '<C-w>l', { desc = "Move to right window" })
  vim.keymap.set('n', '<S-l>', ':bnext<CR>', { silent = true, desc = "Next buffer" })
  vim.keymap.set('n', '<S-h>', ':bprevious<CR>', { silent = true, desc = "Previous buffer" })
end

setup_keymaps()

-- Install lazy.nvim
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
  vim.fn.system({
    "git", "clone", "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git",
    "--branch=stable", lazypath,
  })
end
vim.opt.rtp:prepend(lazypath)

-- Fast plugins setup
require("lazy").setup({
  -- Tree-sitter: syntax highlighting, indentation and text objects.
  -- `main` is the plugin's rewrite for Neovim 0.12 and newer. The old `master` branch
  -- throws Lua errors there, for example on any Markdown file with a code block.
  -- It compiles parsers with `tree-sitter` (brew install tree-sitter-cli).
  {
    'nvim-treesitter/nvim-treesitter',
    branch = 'main',
    lazy = false,             -- the plugin doesn't support lazy loading
    build = ':TSUpdate',
    config = function()
      -- Installs whatever is missing, in the background
      require('nvim-treesitter').install({ "lua", "rust", "python", "bash", "c" })

      -- Turn highlighting and indentation on in every file that has a parser
      vim.api.nvim_create_autocmd('FileType', {
        group = vim.api.nvim_create_augroup('treesitter_start', { clear = true }),
        callback = function(ev)
          if not pcall(vim.treesitter.start, ev.buf) then return end
          local lang = vim.treesitter.language.get_lang(ev.match)
          if lang and vim.treesitter.query.get(lang, 'indents') then
            vim.bo[ev.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
          end
        end,
      })
      -- Growing a selection node by node is built into Neovim now: `an` and `in` in
      -- visual mode, instead of this plugin's old gnn/grn/grc/grm.
    end,
    dependencies = {
      {
        'nvim-treesitter/nvim-treesitter-textobjects',
        branch = 'main',
        config = function()
          require('nvim-treesitter-textobjects').setup({ select = { lookahead = true } })
          local objects = {
            ["af"] = "@function.outer",
            ["if"] = "@function.inner",
            ["ac"] = "@class.outer",
            ["ic"] = "@class.inner",
          }
          for keys, object in pairs(objects) do
            vim.keymap.set({ 'x', 'o' }, keys, function()
              require('nvim-treesitter-textobjects.select').select_textobject(object, 'textobjects')
            end, { desc = object })
          end
        end,
      },
    },
  },

  -- Better UI
  {
    "folke/which-key.nvim",
    event = "VeryLazy",
    config = function()
      require("which-key").setup()
    end,
  },

  -- LSP Support. Loads when you open a file instead of on every startup.
  {
    'neovim/nvim-lspconfig',
    event = { "BufReadPre", "BufNewFile" },
    dependencies = {
      'williamboman/mason.nvim',
      'williamboman/mason-lspconfig.nvim',
      'hrsh7th/cmp-nvim-lsp',
      {
        'j-hui/fidget.nvim',
        opts = {}
      },
    },
    config = function()
      require("mason-lspconfig").setup({
        ensure_installed = { "lua_ls", "rust_analyzer", "pyright" },
        automatic_installation = true,
      })

      local capabilities = require('cmp_nvim_lsp').default_capabilities()
      local lspconfig = require('lspconfig')

      local servers = { 'rust_analyzer', 'pyright', 'lua_ls' }
      for _, lsp in ipairs(servers) do
        lspconfig[lsp].setup({
          capabilities = capabilities,
          flags = {
            debounce_text_changes = 150,
          }
        })
      end
    end,
  },

  -- Language server installer. Its own spec so :Mason works before a file is open.
  {
    'williamboman/mason.nvim',
    cmd = "Mason",
    opts = {
      ui = {
        border = "none",
        icons = {
          package_installed = "✓",
          package_pending = "➜",
          package_uninstalled = "✗"
        }
      }
    },
  },

  -- Fast completion. Loads the first time you enter insert mode.
  {
    'hrsh7th/nvim-cmp',
    event = "InsertEnter",
    dependencies = {
      'hrsh7th/cmp-nvim-lsp',
      'hrsh7th/cmp-buffer',
      'hrsh7th/cmp-path',
      'L3MON4D3/LuaSnip',
    },
    config = function()
      local cmp = require('cmp')
      local luasnip = require('luasnip')

      cmp.setup({
        snippet = {
          expand = function(args)
            luasnip.lsp_expand(args.body)
          end,
        },
        mapping = cmp.mapping.preset.insert({
          ['<C-d>'] = cmp.mapping.scroll_docs(-4),
          ['<C-f>'] = cmp.mapping.scroll_docs(4),
          ['<C-Space>'] = cmp.mapping.complete(),
          ['<CR>'] = cmp.mapping.confirm({ select = true }),
        }),
        sources = {
          { name = 'nvim_lsp' },
          { name = 'luasnip' },
          { name = 'buffer', keyword_length = 5 },
          { name = 'path' },
        },
        performance = {
          max_view_entries = 30,
        },
      })
    end
  },

-- Modern fuzzy finder
  {
    'nvim-telescope/telescope.nvim',
    dependencies = {
      'nvim-lua/plenary.nvim',
      -- Native sorter, much faster on big projects. Built with `make`.
      { 'nvim-telescope/telescope-fzf-native.nvim', build = 'make' },
    },
    cmd = 'Telescope',
    -- Key bindings for Telescope. Declared here so they work from the start
    -- (and load Telescope on first press), not only after running :Telescope.
    keys = {
      { '<leader>ff', function() require('telescope.builtin').find_files() end, desc = "Find files" },
      { '<leader>fg', function() require('telescope.builtin').live_grep() end, desc = "Live grep" },
      { '<leader>fb', function() require('telescope.builtin').buffers() end, desc = "Find buffers" },
      { '<leader>fh', function() require('telescope.builtin').help_tags() end, desc = "Help tags" },
    },
    config = function()
      local telescope = require('telescope')
      telescope.setup({
        defaults = {
          file_ignore_patterns = { "node_modules", ".git/", "dist/" },
          mappings = {
            i = {
              ["<C-j>"] = "move_selection_next",
              ["<C-k>"] = "move_selection_previous",
            },
          },
        },
      })
      -- Use the native sorter once it's built; quietly skip it if not
      pcall(telescope.load_extension, 'fzf')
    end,
  },

  -- Auto-pairs
  {
    "windwp/nvim-autopairs",
    event = "InsertEnter",
    config = function()
      require("nvim-autopairs").setup()
    end,
  },

  -- Better commenting
  {
    'numToStr/Comment.nvim',
    event = "VeryLazy",
    config = function()
      require('Comment').setup({
        -- Since Neovim 0.12, asking for a parser that isn't installed returns nil instead
        -- of an error. This plugin doesn't expect that, so gcc did nothing in zsh, TOML,
        -- YAML and so on. For those files, answer before it asks.
        pre_hook = function(ctx)
          if vim.treesitter.get_parser(0, nil, { error = false }) then return end
          local linewise = ctx.ctype == require('Comment.utils').ctype.linewise
          return require('Comment.ft').get(vim.bo.filetype, ctx.ctype)
            or (linewise and vim.bo.commentstring or nil)
        end,
      })
    end,
  },

  -- Git signs (lazy loaded)
  {
    'lewis6991/gitsigns.nvim',
    event = { "BufReadPre", "BufNewFile" },
    opts = {
      signs = {
        add = { text = '+' },
        change = { text = '~' },
        delete = { text = '_' },
        topdelete = { text = '‾' },
        changedelete = { text = '~' },
      },
      numhl = false,
      linehl = false,
      watch_gitdir = {
        interval = 1000,
        follow_files = true
      },
      sign_priority = 6,
      update_debounce = 100,
      status_formatter = nil,
    }
  },

  -- ZSH support
  {
    "chrisbra/vim-zsh",
    ft = "zsh",
    config = function()
      -- Ensure proper ZSH file detection
      vim.filetype.add({
        extension = {
          zsh = "zsh",
        },
        filename = {
          [".zshrc"] = "zsh",
          [".zshenv"] = "zsh",
          [".zprofile"] = "zsh",
          [".zlogin"] = "zsh",
          [".zlogout"] = "zsh",
        },
      })
    end
  },
})

-- Performance optimizations for large files
local group = vim.api.nvim_create_augroup("large_file", { clear = true })
vim.api.nvim_create_autocmd("BufReadPre", {
  pattern = "*",
  group = group,
  callback = function()
    local buffer = vim.fn.expand("<afile>")
    local size = vim.fn.getfsize(buffer)
    if size > 1024 * 1024 then  -- 1MB
      vim.opt_local.foldmethod = "manual"
      vim.opt_local.spell = false
      vim.opt_local.undofile = false
      vim.opt_local.swapfile = false
      vim.opt_local.relativenumber = false
      vim.opt_local.number = false
    end
  end,
})

-- Restore cursor position
local cursor_position = vim.api.nvim_create_augroup("cursor_position", { clear = true })
vim.api.nvim_create_autocmd("BufReadPost", {
  pattern = "*",
  group = cursor_position,
  callback = function()
    local mark = vim.api.nvim_buf_get_mark(0, '"')
    local lcount = vim.api.nvim_buf_line_count(0)
    if mark[1] > 0 and mark[1] <= lcount then
      pcall(vim.api.nvim_win_set_cursor, 0, mark)
    end
  end,
})

-- ZSH specific settings
local zsh_group = vim.api.nvim_create_augroup("zsh_config", { clear = true })
vim.api.nvim_create_autocmd("FileType", {
  pattern = "zsh",
  group = zsh_group,
  callback = function()
    vim.bo.commentstring = '# %s'
    vim.bo.expandtab = true
    vim.bo.shiftwidth = 2
    vim.bo.tabstop = 2
    vim.bo.softtabstop = 2
  end,
})


-- Performance optimizations for position restoration
vim.opt.shada = "!,'1000,<50,s10,h"  -- Optimize shada file settings for faster loading
