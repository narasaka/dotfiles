vim.g.mapleader = ' '
vim.g.maplocalleader = ' '
vim.g.have_nerd_font = true
vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.mouse = 'a'
vim.opt.showmode = false
vim.opt.breakindent = true
vim.opt.undofile = true
vim.opt.ignorecase = true
vim.opt.smartcase = true
vim.opt.signcolumn = 'yes'
vim.opt.updatetime = 250
vim.opt.timeoutlen = 300
vim.opt.splitright = true
vim.opt.splitbelow = true
vim.opt.inccommand = 'split'
vim.opt.cursorline = true
vim.opt.scrolloff = 10
vim.opt.wrap = false
vim.opt.shiftwidth = 2
vim.opt.tabstop = 2

vim.g.clipboard = {
  name = 'OSC 52',
  copy = {
    ['+'] = require('vim.ui.clipboard.osc52').copy('+'),
    ['*'] = require('vim.ui.clipboard.osc52').copy('*'),
  },
  paste = {
    ['+'] = require('vim.ui.clipboard.osc52').paste('+'),
    ['*'] = require('vim.ui.clipboard.osc52').paste('*'),
  },
}

local map = vim.api.nvim_set_keymap
local defaultOpts = { noremap = true, silent = true }
map('n', '<Esc>', '<cmd>nohlsearch<CR>', defaultOpts)
map('n', '<leader>q', '<cmd>q<CR>', { desc = '[Q]uit' })
map('n', '<leader>e', '<cmd>Oil<CR>', defaultOpts)
map('n', 'gT', '<Cmd>BufferPrevious<CR>', defaultOpts)
map('n', 'gt', '<Cmd>BufferNext<CR>', defaultOpts)
map('n', 'g1', '<Cmd>BufferGoto 1<CR>', defaultOpts)
map('n', 'g2', '<Cmd>BufferGoto 2<CR>', defaultOpts)
map('n', 'g3', '<Cmd>BufferGoto 3<CR>', defaultOpts)
map('n', 'g4', '<Cmd>BufferGoto 4<CR>', defaultOpts)
map('n', 'g5', '<Cmd>BufferGoto 5<CR>', defaultOpts)
map('n', 'g6', '<Cmd>BufferGoto 6<CR>', defaultOpts)
map('n', 'g7', '<Cmd>BufferGoto 7<CR>', defaultOpts)
map('n', 'g8', '<Cmd>BufferGoto 8<CR>', defaultOpts)
map('n', 'g9', '<Cmd>BufferGoto 9<CR>', defaultOpts)
map('n', 'g0', '<Cmd>BufferLast<CR>', defaultOpts)
map('n', '<C-p>', '<Cmd>BufferPick<CR>', defaultOpts)
map('n', '<C-s-p>', '<Cmd>BufferPickDelete<CR>', defaultOpts)
map('n', '<leader>bp', '<Cmd>BufferPin<CR>', defaultOpts)
map('n', '<leader>bc', '<Cmd>BufferClose<CR>', defaultOpts)
map('n', '<leader>br', '<Cmd>BufferRestore<CR>', defaultOpts)
map('n', '<leader>b<', '<Cmd>BufferMovePrevious<CR>', defaultOpts)
map('n', '<leader>b>', '<Cmd>BufferMoveNext<CR>', defaultOpts)
map('n', '<leader>bb', '<Cmd>BufferOrderByBufferNumber<CR>', defaultOpts)
map('n', '<leader>bn', '<Cmd>BufferOrderByName<CR>', defaultOpts)
map('n', '<leader>bd', '<Cmd>BufferOrderByDirectory<CR>', defaultOpts)
map('n', '<leader>bl', '<Cmd>BufferOrderByLanguage<CR>', defaultOpts)
map('n', '<leader>bw', '<Cmd>BufferOrderByWindowNumber<CR>', defaultOpts)
map('n', 'gl', '<Cmd>lua vim.diagnostic.open_float(0, {scope="line"})<CR>', defaultOpts)

vim.api.nvim_create_autocmd('TextYankPost', {
  desc = 'Highlight when yanking (copying) text',
  group = vim.api.nvim_create_augroup('kickstart-highlight-yank', { clear = true }),
  callback = function()
    vim.highlight.on_yank()
  end,
})

local lazypath = vim.fn.stdpath 'data' .. '/lazy/lazy.nvim'
if not (vim.uv or vim.loop).fs_stat(lazypath) then
  local lazyrepo = 'https://github.com/folke/lazy.nvim.git'
  local out = vim.fn.system { 'git', 'clone', '--filter=blob:none', '--branch=stable', lazyrepo, lazypath }
  if vim.v.shell_error ~= 0 then
    error('Error cloning lazy.nvim:\n' .. out)
  end
end ---@diagnostic disable-next-line: undefined-field
vim.opt.rtp:prepend(lazypath)

require('lazy').setup {
  'tpope/vim-sleuth',
  {
    'lewis6991/gitsigns.nvim',
    opts = {
      signs = {
        add = { text = '+' },
        change = { text = '~' },
        delete = { text = '_' },
        topdelete = { text = '‾' },
        changedelete = { text = '~' },
      },
    },
  },
  {
    'folke/which-key.nvim',
    event = 'VimEnter',
    opts = {
      icons = {
        mappings = vim.g.have_nerd_font,
        keys = vim.g.have_nerd_font and {} or {
          Up = '<Up> ',
          Down = '<Down> ',
          Left = '<Left> ',
          Right = '<Right> ',
          C = '<C-…> ',
          M = '<M-…> ',
          D = '<D-…> ',
          S = '<S-…> ',
          CR = '<CR> ',
          Esc = '<Esc> ',
          ScrollWheelDown = '<ScrollWheelDown> ',
          ScrollWheelUp = '<ScrollWheelUp> ',
          NL = '<NL> ',
          BS = '<BS> ',
          Space = '<Space> ',
          Tab = '<Tab> ',
          F1 = '<F1>',
          F2 = '<F2>',
          F3 = '<F3>',
          F4 = '<F4>',
          F5 = '<F5>',
          F6 = '<F6>',
          F7 = '<F7>',
          F8 = '<F8>',
          F9 = '<F9>',
          F10 = '<F10>',
          F11 = '<F11>',
          F12 = '<F12>',
        },
      },
      spec = {
        { '<leader>d', group = '[D]ocument' },
        { '<leader>s', group = '[S]earch' },
        { '<leader>w', group = '[W]orkspace' },
        { '<leader>t', group = '[T]oggle' },
      },
    },
  },
  {
    'nvim-telescope/telescope.nvim',
    event = 'VimEnter',
    tag = 'v0.1.9',
    dependencies = {
      'nvim-lua/plenary.nvim',
      {
        'nvim-telescope/telescope-fzf-native.nvim',
        build = 'make',
        cond = function()
          return vim.fn.executable 'make' == 1
        end,
      },
      { 'nvim-telescope/telescope-ui-select.nvim' },
      { 'nvim-tree/nvim-web-devicons', enabled = vim.g.have_nerd_font },
    },
    config = function()
      require('telescope').setup {
        defaults = { file_ignore_patterns = { 'node_modules', '.git', '.next' } },
        extensions = {
          ['ui-select'] = {
            require('telescope.themes').get_dropdown(),
          },
        },
      }

      pcall(require('telescope').load_extension, 'fzf')
      pcall(require('telescope').load_extension, 'ui-select')

      local builtin = require 'telescope.builtin'
      vim.keymap.set('n', '<leader>sh', builtin.help_tags, { desc = '[S]earch [H]elp' })
      vim.keymap.set('n', '<leader>sk', builtin.keymaps, { desc = '[S]earch [K]eymaps' })
      vim.keymap.set('n', '<leader>sf', function()
        builtin.find_files { hidden = true }
      end, { desc = '[S]earch [F]iles' })
      vim.keymap.set('n', '<leader>ss', builtin.builtin, { desc = '[S]earch [S]elect Telescope' })
      vim.keymap.set('n', '<leader>sw', builtin.grep_string, { desc = '[S]earch current [W]ord' })
      vim.keymap.set('n', '<leader>sg', builtin.live_grep, { desc = '[S]earch by [G]rep' })
      vim.keymap.set('n', '<leader>sd', builtin.diagnostics, { desc = '[S]earch [D]iagnostics' })
      vim.keymap.set('n', '<leader>sr', builtin.resume, { desc = '[S]earch [R]esume' })
      vim.keymap.set('n', '<leader>s.', builtin.oldfiles, { desc = '[S]earch Recent Files ("." for repeat)' })
      vim.keymap.set('n', '<leader><leader>', builtin.buffers, { desc = '[ ] Find existing buffers' })
      vim.keymap.set('n', '<leader>sc', function()
        builtin.current_buffer_fuzzy_find(require('telescope.themes').get_dropdown {
          winblend = 10,
          previewer = false,
        })
      end, { desc = 'Fuzzily [S]earch in [C]urrent buffer' })

      vim.keymap.set('n', '<leader>s/', function()
        builtin.live_grep {
          grep_open_files = true,
          prompt_title = 'Live Grep in Open Files',
        }
      end, { desc = '[S]earch [/] in Open Files' })

      vim.keymap.set('n', '<leader>sn', function()
        builtin.find_files { cwd = vim.fn.stdpath 'config' }
      end, { desc = '[S]earch [N]eovim files' })
    end,
  },

  {
    'folke/lazydev.nvim',
    ft = 'lua',
    opts = {
      library = {
        { path = 'luvit-meta/library', words = { 'vim%.uv' } },
      },
    },
  },
  { 'Bilal2453/luvit-meta', lazy = true },
  {
    'neovim/nvim-lspconfig',
    dependencies = {
      -- append so mise-managed binaries win over anything Mason installs
      { 'williamboman/mason.nvim', opts = { PATH = 'append' } },
      'williamboman/mason-lspconfig.nvim',
      'WhoIsSethDaniel/mason-tool-installer.nvim',
      { 'j-hui/fidget.nvim', opts = {} },
      'hrsh7th/cmp-nvim-lsp',
    },
    config = function()
      vim.api.nvim_create_autocmd('LspAttach', {
        group = vim.api.nvim_create_augroup('kickstart-lsp-attach', { clear = true }),
        callback = function(event)
          local config_mag = function(keys, func, desc, mode)
            mode = mode or 'n'
            vim.keymap.set(mode, keys, func, { buffer = event.buf, desc = 'LSP: ' .. desc })
          end

          config_mag('gd', require('telescope.builtin').lsp_definitions, '[G]oto [D]efinition')
          config_mag('gr', require('telescope.builtin').lsp_references, '[G]oto [R]eferences')
          config_mag('gI', require('telescope.builtin').lsp_implementations, '[G]oto [I]mplementation')
          config_mag('<leader>D', require('telescope.builtin').lsp_type_definitions, 'Type [D]efinition')
          config_mag('<leader>ds', require('telescope.builtin').lsp_document_symbols, '[D]ocument [S]ymbols')
          config_mag('<leader>ws', require('telescope.builtin').lsp_dynamic_workspace_symbols, '[W]orkspace [S]ymbols')
          config_mag('<leader>lr', vim.lsp.buf.rename, 'Rename')
          config_mag('<leader>la', vim.lsp.buf.code_action, 'Code action')
          config_mag('gD', vim.lsp.buf.declaration, '[G]oto [D]eclaration')

          local client = vim.lsp.get_client_by_id(event.data.client_id)
          if client and client:supports_method(vim.lsp.protocol.Methods.textDocument_documentHighlight) then
            local highlight_augroup = vim.api.nvim_create_augroup('kickstart-lsp-highlight', { clear = false })
            vim.api.nvim_create_autocmd({ 'CursorHold', 'CursorHoldI' }, {
              buffer = event.buf,
              group = highlight_augroup,
              callback = vim.lsp.buf.document_highlight,
            })

            vim.api.nvim_create_autocmd({ 'CursorMoved', 'CursorMovedI' }, {
              buffer = event.buf,
              group = highlight_augroup,
              callback = vim.lsp.buf.clear_references,
            })

            vim.api.nvim_create_autocmd('LspDetach', {
              group = vim.api.nvim_create_augroup('kickstart-lsp-detach', { clear = true }),
              callback = function(event2)
                vim.lsp.buf.clear_references()
                vim.api.nvim_clear_autocmds { group = 'kickstart-lsp-highlight', buffer = event2.buf }
              end,
            })
          end
        end,
      })

      local capabilities = vim.lsp.protocol.make_client_capabilities()
      capabilities = vim.tbl_deep_extend('force', capabilities, require('cmp_nvim_lsp').default_capabilities())

      local default_ts_ls = vim.lsp.config.ts_ls
      local node_markers = { 'package.json', 'tsconfig.json', 'jsconfig.json' }
      local bun_types_dir = vim.fn.stdpath 'data' .. '/bun-types'

      local function with_bun_types(callback)
        if vim.uv.fs_stat(bun_types_dir .. '/node_modules/@types/bun') then
          return callback()
        end
        vim.fn.mkdir(bun_types_dir, 'p')
        if not vim.uv.fs_stat(bun_types_dir .. '/package.json') then
          vim.fn.writefile({ '{}' }, bun_types_dir .. '/package.json')
        end
        vim.system({ 'bun', 'add', '@types/bun' }, { cwd = bun_types_dir }, function(result)
          if result.code == 0 then
            vim.schedule(callback)
          else
            vim.schedule(function()
              vim.notify('Failed to install @types/bun: ' .. result.stderr, vim.log.levels.WARN)
            end)
          end
        end)
      end

      -- Files outside any node project land in ts_ls inferred projects; give those Bun's globals and settings.
      local function use_bun_types(client)
        client:request('workspace/executeCommand', {
          command = 'typescript.tsserverRequest',
          arguments = {
            'compilerOptionsForInferredProjects',
            {
              options = {
                lib = { 'lib.esnext.d.ts' },
                target = 'ESNext',
                module = 'Preserve',
                moduleDetection = 'force',
                moduleResolution = 'Bundler',
                jsx = 'react-jsx',
                allowJs = true,
                allowImportingTsExtensions = true,
                allowNonTsExtensions = true,
                allowSyntheticDefaultImports = true,
                resolveJsonModule = true,
                noEmit = true,
                strict = true,
                skipLibCheck = true,
                types = { 'bun' },
                typeRoots = { bun_types_dir .. '/node_modules/@types' },
              },
            },
          },
        }, function() end)
      end

      local servers = {
        clangd = {},
        gopls = {},
        pyright = {},
        rust_analyzer = {},
        tailwindcss = {
          on_attach = function(client)
            client.server_capabilities.semanticTokensProvider = nil
            client.server_capabilities.colorProvider = false
            client.server_capabilities.documentColorProvider = false
          end,
          settings = {
            tailwindCSS = {
              colorDecorators = false,
              experimental = {
                classRegex = {
                  { 'cva\\(([^)]*)\\)', '["\'`]([^"\'`]*).*?["\'`]' },
                },
              },
            },
          },
        },
        ts_ls = {
          on_attach = function(client, bufnr)
            client.server_capabilities.documentFormattingProvider = false
            default_ts_ls.on_attach(client, bufnr)
          end,
          root_dir = function(bufnr, on_dir)
            default_ts_ls.root_dir(bufnr, function(root)
              local node_root = vim.fs.root(bufnr, node_markers)
              if node_root then
                return on_dir(vim.fs.root(root, node_markers) and root or node_root)
              end
              local fname = vim.api.nvim_buf_get_name(bufnr)
              on_dir(vim.fs.root(bufnr, '.git') or (fname ~= '' and vim.fs.dirname(fname)) or vim.fn.getcwd())
            end)
          end,
          on_init = function(client)
            if not vim.fs.root(client.root_dir, node_markers) and vim.fn.executable 'bun' == 1 then
              with_bun_types(function()
                use_bun_types(client)
              end)
            end
          end,
        },
        denols = {
          -- skip deno when a package.json is closer than deno.json (e.g. a Bun project inside a Deno tree)
          root_dir = function(bufnr, on_dir)
            local deno_root = vim.fs.root(bufnr, { 'deno.json', 'deno.jsonc' })
            local node_root = vim.fs.root(bufnr, { 'package.json' })
            if deno_root and not (node_root and #node_root > #deno_root) then
              on_dir(deno_root)
            end
          end,
        },
        lua_ls = {
          settings = {
            Lua = {
              completion = {
                callSnippet = 'Replace',
              },
              -- You can toggle below to ignore Lua_LS's noisy `missing-fields` warnings
              diagnostics = { disable = { 'missing-fields' } },
            },
          },
        },
        biome = {},
        ruff = {},
      }

      -- Mason only installs the TypeScript/web tooling. Everything else (clangd, gopls, pyright,
      -- rust_analyzer, lua_ls, ruff, stylua) is managed by mise: ~/.config/mise/config.toml
      require('mason-tool-installer').setup { ensure_installed = { 'ts_ls', 'tailwindcss', 'biome', 'denols' } }
      for server_name, server in pairs(servers) do
        server.capabilities = vim.tbl_deep_extend('force', {}, capabilities, server.capabilities or {})
        vim.lsp.config(server_name, server)
        vim.lsp.enable(server_name)
      end
      require('mason-lspconfig').setup { automatic_enable = false }
    end,
  },
  {
    'stevearc/conform.nvim',
    event = { 'BufWritePre' },
    cmd = { 'ConformInfo' },
    keys = {
      {
        '<leader>lf',
        function()
          require('conform').format { async = true, lsp_format = 'fallback' }
        end,
        mode = '',
        desc = '[F]ormat buffer',
      },
    },
    opts = {
      notify_on_error = false,
      formatters_by_ft = {
        lua = { 'stylua' },
        python = { 'ruff' },
        astro = { 'biome', 'prettier' },
        javascript = { 'biome', 'prettier' },
        javascriptreact = { 'biome', 'prettier' },
        typescript = { 'biome', 'prettier' },
        typescriptreact = { 'biome', 'prettier' },
        sql = { 'sqlfmt' },
        markdown = { 'deno_fmt' },
      },
    },
  },
  {
    'hrsh7th/nvim-cmp',
    event = 'InsertEnter',
    dependencies = {
      {
        'L3MON4D3/LuaSnip',
        build = (function()
          if vim.fn.has 'win32' == 1 or vim.fn.executable 'make' == 0 then
            return
          end
          return 'make install_jsregexp'
        end)(),
        dependencies = {
          {
            'rafamadriz/friendly-snippets',
            config = function()
              require('luasnip.loaders.from_vscode').lazy_load { include = { 'html', 'typescriptreact' } }
            end,
          },
        },
      },
      'saadparwaiz1/cmp_luasnip',
      'hrsh7th/cmp-nvim-lsp',
      'hrsh7th/cmp-path',
    },
    config = function()
      local cmp = require 'cmp'
      local luasnip = require 'luasnip'
      luasnip.config.setup {}

      cmp.setup {
        snippet = {
          expand = function(args)
            luasnip.lsp_expand(args.body)
          end,
        },
        completion = { completeopt = 'menu,menuone,noinsert' },
        mapping = cmp.mapping.preset.insert {
          ['<C-n>'] = cmp.mapping.select_next_item(),
          ['<C-p>'] = cmp.mapping.select_prev_item(),
          ['<C-b>'] = cmp.mapping.scroll_docs(-4),
          ['<C-f>'] = cmp.mapping.scroll_docs(4),
          ['<C-y>'] = cmp.mapping.confirm { select = true },
          ['<C-Space>'] = cmp.mapping.complete {},
          ['<C-l>'] = cmp.mapping(function()
            if luasnip.expand_or_locally_jumpable() then
              luasnip.expand_or_jump()
            end
          end, { 'i', 's' }),
          ['<C-h>'] = cmp.mapping(function()
            if luasnip.locally_jumpable(-1) then
              luasnip.jump(-1)
            end
          end, { 'i', 's' }),
        },
        sources = {
          {
            name = 'lazydev',
            group_index = 0,
          },
          { name = 'nvim_lsp' },
          { name = 'luasnip' },
          { name = 'path' },
        },
      }
    end,
  },
  {
    'wtfox/jellybeans.nvim',
    lazy = false,
    priority = 1000,
    config = function()
      vim.cmd [[colorscheme jellybeans]]
    end,
  },
  { 'folke/todo-comments.nvim', event = 'VimEnter', dependencies = { 'nvim-lua/plenary.nvim' }, opts = { signs = false } },
  {
    'echasnovski/mini.nvim',
    config = function()
      require('mini.ai').setup { n_lines = 500 }
      require('mini.comment').setup {
        mappings = {
          comment_line = '<leader>/',
          comment_visual = '<leader>/',
        },
      }
      local statusline = require 'mini.statusline'
      statusline.setup { use_icons = vim.g.have_nerd_font }

      ---@diagnostic disable-next-line: duplicate-set-field
      statusline.section_location = function()
        return '%2l:%-2v'
      end
    end,
  },
  {
    'nvim-treesitter/nvim-treesitter',
    branch = 'main',
    lazy = false,
    build = ':TSUpdate',
    config = function()
      local parsers = { 'bash', 'c', 'javascript', 'typescript', 'tsx', 'jsx', 'diff', 'html', 'lua', 'luadoc', 'markdown', 'markdown_inline', 'query', 'vim', 'vimdoc', 'ruby' }
      for _, parser in ipairs(parsers) do
        require('nvim-treesitter').install(parser)
      end

      vim.api.nvim_create_autocmd('FileType', {
        pattern = { 'bash', 'sh', 'c', 'javascript', 'typescript', 'typescriptreact', 'javascriptreact', 'diff', 'html', 'lua', 'markdown', 'query', 'vim', 'vimdoc', 'ruby' },
        callback = function()
          vim.treesitter.start()
          if vim.bo.filetype ~= 'ruby' then
            vim.bo.indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
          end
        end,
      })
    end,
  },
  { 'tpope/vim-surround' },
  { 'tpope/vim-repeat' },
  {
    'stevearc/oil.nvim',
    ---@module 'oil'
    ---@type oil.SetupOpts
    opts = {
      view_options = {
        show_hidden = true,
      },
    },
    dependencies = { { 'echasnovski/mini.icons', opts = {} } },
  },
  {
    'folke/trouble.nvim',
    opts = {},
    cmd = 'Trouble',
    keys = {
      {
        'T',
        '<cmd>Trouble diagnostics toggle focus=true<cr>',
        desc = 'Diagnostics (Trouble)',
      },
      {
        '<leader>xL',
        '<cmd>Trouble loclist toggle<cr>',
        desc = 'Location List (Trouble)',
      },
      {
        '<leader>xQ',
        '<cmd>Trouble qflist toggle<cr>',
        desc = 'Quickfix List (Trouble)',
      },
    },
  },
  {
    'lukas-reineke/indent-blankline.nvim',
    main = 'ibl',
    ---@module "ibl"
    ---@type ibl.config
    opts = {
      indent = { highlight = { 'CursorColumn', 'Whitespace' }, char = '' },
      whitespace = {
        highlight = {
          'CursorColumn',
          'Whitespace',
        },
        remove_blankline_trail = false,
      },
      scope = { enabled = false },
    },
  },
  {
    'mrjones2014/smart-splits.nvim',
    config = function()
      require('smart-splits').setup {
        resize = { amount = 3 },
        move = { at_edge = 'wrap' },
      }

      vim.keymap.set('n', '<C-h>', require('smart-splits').move_cursor_left)
      vim.keymap.set('n', '<C-j>', require('smart-splits').move_cursor_down)
      vim.keymap.set('n', '<C-k>', require('smart-splits').move_cursor_up)
      vim.keymap.set('n', '<C-l>', require('smart-splits').move_cursor_right)
      vim.keymap.set('n', '<C-\\>', '<C-w>p')

      vim.keymap.set('n', '<A-h>', require('smart-splits').resize_left)
      vim.keymap.set('n', '<A-j>', require('smart-splits').resize_down)
      vim.keymap.set('n', '<A-k>', require('smart-splits').resize_up)
      vim.keymap.set('n', '<A-l>', require('smart-splits').resize_right)

      vim.keymap.set('n', '<leader><leader>h', require('smart-splits').swap_buf_left)
      vim.keymap.set('n', '<leader><leader>j', require('smart-splits').swap_buf_down)
      vim.keymap.set('n', '<leader><leader>k', require('smart-splits').swap_buf_up)
      vim.keymap.set('n', '<leader><leader>l', require('smart-splits').swap_buf_right)
    end,
  },
  { 'nvim-treesitter/nvim-treesitter-context' },
  {
    'kristijanhusak/vim-dadbod-ui',
    dependencies = {
      { 'tpope/vim-dadbod', lazy = true },
      { 'kristijanhusak/vim-dadbod-completion', ft = { 'sql', 'mysql', 'plsql' }, lazy = true },
    },
    cmd = {
      'DBUI',
      'DBUIToggle',
      'DBUIAddConnection',
      'DBUIFindBuffer',
    },
    init = function()
      vim.g.db_ui_use_nerd_fonts = 1
    end,
  },
  {
    'romgrk/barbar.nvim',
    dependencies = {
      'lewis6991/gitsigns.nvim',
      'nvim-tree/nvim-web-devicons',
    },
    init = function()
      vim.g.barbar_auto_setup = true
    end,
    opts = {
      animation = false,
    },
  },
  {
    'goolord/alpha-nvim',
    dependencies = { 'echasnovski/mini.icons' },
    config = function()
      require('alpha').setup(require('alpha.themes.startify').config)
    end,
  },
  {
    'OXY2DEV/markview.nvim',
    lazy = false,
    config = function()
      vim.api.nvim_create_autocmd('FileType', {
        pattern = 'markdown',
        callback = function()
          vim.cmd 'silent! Markview Disable'
        end,
      })
    end,
  },
}

local luasnip = require 'luasnip'
luasnip.filetype_extend('typescriptreact', { 'html' })
luasnip.filetype_extend('typescript', { 'javascript' })
