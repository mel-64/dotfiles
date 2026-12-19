require 'utils'
require 'autocmds'

-- ============================================================
-- SECTION 1: OPTIONS
-- Core Neovim settings, leaders, options, basic keymaps, basic autocmds
-- ============================================================
do
  vim.loader.enable() -- Cache compiled lua
  vim.o.number = true -- Show line number
  vim.o.relativenumber = true -- Show relative line numbering
  vim.o.mouse = 'a' -- *A*lways enable mouse
  vim.o.showmode = false -- Don't show mode below status line
  vim.schedule(function() vim.o.clipboard = 'unnamedplus' end) -- Sync clipboard to OS. Schedule as it increases startuptime
  vim.o.breakindent = true -- Smart indenting
  vim.o.breakindentopt = 'shift:4,sbr' -- Add 4 *additional* spaces to indent
  vim.o.undofile = true -- Persist do/undo history to file
  vim.o.ignorecase = true -- Ignore case in search by default...
  vim.o.smartcase = true -- ... respect case if search contains any capital letters.
  vim.o.signcolumn = 'yes' -- Always keep left side signcolumn expanded
  vim.o.updatetime = 500 -- Sync to disk after 500ms of inactivity, also triggers the highlighting during downtime
  vim.o.timeoutlen = 300 -- Decrease time to wait for next keystroak after pressing ambiguous key
  vim.o.splitright = true -- New splits to right..
  vim.o.splitbelow = true -- ..and below.
  vim.o.list = true -- Make whitespace visible with..
  vim.opt.listchars = { tab = '» ', trail = '·', nbsp = '␣' } -- .. these chars.
  vim.o.inccommand = 'split' -- Preview search + search and replace
  vim.o.cursorline = true -- Pretty selected line number
  vim.o.scrolloff = 10 -- Margin of lines at top and bottom to current line
  vim.o.confirm = true -- Show dialog when trying to quite with unsaved buffers
  vim.o.autoindent = true -- Copy line indent to next one..
  vim.o.smartindent = true -- ..and also be aware of language.

  -- Diagnostics show errors and warnings by LS'
  vim.diagnostic.config {
    update_in_insert = false, -- Update diagnostics in insert mode
    severity_sort = true, -- sort by severity
    float = { border = 'rounded', source = 'if_many' },
    underline = { severity = { min = vim.diagnostic.severity.WARN } },

    -- Text shows up underneath the line, with virtual lines
    virtual_lines = true,

    -- Auto open the float, so you can easily read the errors when jumping with `[d` and `]d`
    jump = {
      on_jump = function(_, bufnr)
        vim.diagnostic.open_float {
          bufnr = bufnr,
          scope = 'cursor',
          focus = false,
        }
      end,
    },
  }
end

-- ============================================================
-- SECTION 2: KEYMAPS
-- basic keymaps
-- ============================================================
do
  vim.g.mapleader = ' ' -- Leader var
  vim.g.maplocalleader = ' ' -- Leader var part 2
  vim.keymap.set('n', '<Esc>', '<cmd>nohlsearch<CR>') -- Remove search highlights when returning to normal mode

  vim.keymap.set('n', '<leader>q', vim.diagnostic.setloclist, { desc = 'Open diagnostic [Q]uickfix list' })

  -- Easier way to get out of insert mode in a terminal buffer
  vim.keymap.set('t', '<Esc><Esc>', '<C-\\><C-n>', { desc = 'Exit terminal mode' })

  --  Use CTRL+<hjkl> to switch between windows
  vim.keymap.set('n', '<C-h>', '<C-w><C-h>', { desc = 'Move focus to the left pane' })
  vim.keymap.set('n', '<C-l>', '<C-w><C-l>', { desc = 'Move focus to the right pane' })
  vim.keymap.set('n', '<C-j>', '<C-w><C-j>', { desc = 'Move focus to the lower pane' })
  vim.keymap.set('n', '<C-k>', '<C-w><C-k>', { desc = 'Move focus to the upper pane' })

  -- Neotree
  vim.keymap.set('n', '\\', '<Cmd>Neotree reveal<CR>', { desc = 'NeoTree reveal', silent = true })
end
do
  vim.pack.add { GH 'NMAC427/guess-indent.nvim' }
  require('guess-indent').setup {}

  vim.pack.add { GH 'lewis6991/gitsigns.nvim' }
  require('gitsigns').setup {
    signs = {
      add = { text = '+' },
      change = { text = '~' },
      delete = { text = '_' },
      topdelete = { text = '‾' },
      changedelete = { text = '~' },
    },
  }

  -- Shows pending keybinds
  vim.pack.add { GH 'folke/which-key.nvim' }
  require('which-key').setup {
    delay = 0, -- No delay till it opens after keypress
    icons = { mappings = true },
    spec = {
      { '<leader>s', group = '[S]earch', mode = { 'n', 'v' } },
      { '<leader>t', group = '[T]oggle' },
      { '<leader>h', group = 'Git [H]unk', mode = { 'n', 'v' } }, -- Enable gitsigns recommended keymaps first
      { 'gr', group = 'LSP Actions', mode = { 'n' } },
    },
  }

  vim.pack.add { GH 'folke/tokyonight.nvim' }
  ---@diagnostic disable-next-line: missing-fields
  require('tokyonight').setup {
    transparent = true,
  }
  vim.cmd.colorscheme 'tokyonight-night'

  -- Highlight TODO\: markers and similar
  -- TODO: Demo :3
  vim.pack.add { GH 'folke/todo-comments.nvim' }
  require('todo-comments').setup { signs = true }

  -- 'Swiss army knife' of plugins
  vim.pack.add { GH 'nvim-mini/mini.nvim' }

  require('mini.icons').setup()

  -- Better *around*/*inside* text
  require('mini.ai').setup {
    -- NOTE: Avoid conflicts with the built-in incremental selection mappings on Neovim>=0.12 (see `:help treesitter-incremental-selection`)
    mappings = {
      around_next = 'aa',
      inside_next = 'ii',
    },
    n_lines = 500,
  }

  -- Add/delete/replace surroundings
  require('mini.surround').setup()

  require('mini.statusline').setup()
  local statusline = require 'mini.statusline'
  statusline.setup { use_icons = true }

  ---@diagnostic disable-next-line: duplicate-set-field
  statusline.section_location = function() return '%2l:%-2v' end

  local section_default = statusline.section_fileinfo
  ---@diagnostic disable-next-line: duplicate-set-field
  statusline.section_fileinfo = function(args) return (section_default(args) .. ' %Ll') end
end

-- ============================================================
-- SECTION 5: SEARCH
-- Telescope
-- ============================================================
do
  -- Telescope is the popup with the fuzzy-finding
  vim.pack.add {
    GH 'nvim-lua/plenary.nvim',
    GH 'nvim-telescope/telescope.nvim',
    GH 'nvim-telescope/telescope-ui-select.nvim',
    GH 'nvim-telescope/telescope-fzf-native.nvim',
  }

  require('telescope').setup {
    -- per-extension config
    extensions = {
      ['ui-select'] = { require('telescope.themes').get_dropdown() },
    },
  }

  pcall(require('telescope').load_extension, 'fzf')
  pcall(require('telescope').load_extension, 'ui-select')

  local builtin = require 'telescope.builtin'
  vim.keymap.set('n', '<leader>sh', builtin.help_tags, { desc = '[S]earch [H]elp' })
  vim.keymap.set('n', '<leader>sk', builtin.keymaps, { desc = '[S]earch [K]eymaps' })
  vim.keymap.set('n', '<leader>sf', builtin.find_files, { desc = '[S]earch [F]iles' })
  vim.keymap.set('n', '<leader>ss', builtin.builtin, { desc = '[S]earch [S]elect Telescope' })
  vim.keymap.set({ 'n', 'v' }, '<leader>sw', builtin.grep_string, { desc = '[S]earch current [W]ord' })
  vim.keymap.set('n', '<leader>sg', builtin.live_grep, { desc = '[S]earch by [G]rep' })
  vim.keymap.set('n', '<leader>sd', builtin.diagnostics, { desc = '[S]earch [D]iagnostics' })
  vim.keymap.set('n', '<leader>sr', builtin.resume, { desc = '[S]earch [R]esume' })
  vim.keymap.set('n', '<leader>s.', builtin.oldfiles, { desc = '[S]earch Recent Files ("." for repeat)' })
  vim.keymap.set('n', '<leader>sc', builtin.commands, { desc = '[S]earch [C]ommands' })
  vim.keymap.set('n', '<leader><leader>', builtin.buffers, { desc = '[ ] Find existing buffers' })

  -- LSP picker
  vim.api.nvim_create_autocmd('LspAttach', {
    group = vim.api.nvim_create_augroup('telescope-lsp-attach', { clear = true }),

    callback = function(event)
      local buf = event.buf

      vim.keymap.set('n', 'grr', builtin.lsp_references, { buffer = buf, desc = '[G]oto [R]eferences' })
      vim.keymap.set('n', 'gri', builtin.lsp_implementations, { buffer = buf, desc = '[G]oto [I]mplementation' })
      vim.keymap.set('n', 'grd', builtin.lsp_definitions, { buffer = buf, desc = '[G]oto [D]efinition' })
      vim.keymap.set('n', 'gO', builtin.lsp_document_symbols, { buffer = buf, desc = 'Open Document Symbols' })
      vim.keymap.set('n', 'gW', builtin.lsp_dynamic_workspace_symbols, { buffer = buf, desc = 'Open Workspace Symbols' })
      vim.keymap.set('n', 'grt', builtin.lsp_type_definitions, { buffer = buf, desc = '[G]oto [T]ype Definition' })
      vim.keymap.set('n', 'X', builtin.lsp_type_definitions, { buffer = buf, desc = 'GOCK' })
    end,
  })

  vim.keymap.set(
    'n',
    '<leader>/',
    function()
      builtin.current_buffer_fuzzy_find(require('telescope.themes').get_dropdown {
        winblend = 10,
        previewer = false,
      })
    end,
    { desc = '[/] Fuzzily search in current buffer' }
  )

  vim.keymap.set(
    'n',
    '<leader>s/',
    function()
      builtin.live_grep {
        grep_open_files = true,
        prompt_title = 'Live Grep in Open Files',
      }
    end,
    { desc = '[S]earch [/] in Open Files' }
  )

  vim.keymap.set('n', '<leader>sn', function() builtin.find_files { cwd = vim.fn.stdpath 'config', follow = true } end, { desc = '[S]earch [N]eovim files' })
end

-- ============================================================
-- SECTION 6: LSP
-- LSP keymaps, server configuration
-- ============================================================
do
  vim.pack.add { GH 'j-hui/fidget.nvim' }
  -- Notify backand, is the text from LSP in the bottom right corner
  require('fidget').setup {
    progress = {
      display = {
        render_limit = 5,
      },
    },
    notification = {
      override_vim_notify = true,
    },
  }

  vim.api.nvim_create_autocmd('LspAttach', {
    group = vim.api.nvim_create_augroup('lsp-attach', { clear = true }),
    callback = function(event)
      local map = function(keys, func, desc, mode)
        mode = mode or 'n'
        vim.keymap.set(mode, keys, func, { buffer = event.buf, desc = 'LSP: ' .. desc })
      end

      map('grn', vim.lsp.buf.rename, '[R]e[n]ame')
      map('gra', vim.lsp.buf.code_action, '[G]oto Code [A]ction', { 'n', 'x' })
      map('grD', vim.lsp.buf.declaration, '[G]oto [D]eclaration')

      -- Highlights the symbols with the same name after updatetime downtime.
      local client = vim.lsp.get_client_by_id(event.data.client_id)
      if client and client:supports_method('textDocument/documentHighlight', event.buf) then
        local highlight_augroup = vim.api.nvim_create_augroup('lsp-highlight', { clear = false })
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
          group = vim.api.nvim_create_augroup('lsp-detach', { clear = true }),
          callback = function(event2)
            vim.lsp.buf.clear_references()
            vim.api.nvim_clear_autocmds { group = 'lsp-highlight', buffer = event2.buf }
          end,
        })
      end

      if client and client:supports_method('textDocument/inlayHint', event.buf) then
        map('<leader>th', function() vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled { bufnr = event.buf }) end, '[T]oggle Inlay [H]ints')
      end
    end,
  })

  vim.pack.add {
    GH 'neovim/nvim-lspconfig',
    GH 'mrcjkb/rustaceanvim',
    GH 'mason-org/mason.nvim',
    GH 'mason-org/mason-lspconfig.nvim',
    GH 'WhoIsSethDaniel/mason-tool-installer.nvim',
    GH 'folke/lazydev.nvim',
    GH 'b0o/schemastore.nvim',
  }

  ---@type table<string, vim.lsp.Config>
  local servers = {
    -- Add language servers here :3

    stylua = {}, -- For formatting

    ---@type lspconfig.settings.jsonls
    jsonls = {
      filetypes = { 'json', 'jsonc', 'json5' },
      settings = {
        json = {
          schemas = require('schemastore').json.schemas(),
          validate = { enabled = true },
        },
      },
    },

    ---@type lspconfig.settings.yamlls
    yamlls = {
      schemaStore = {
        enable = false,
      },
      schemas = require('schemastore').yaml.schemas(),
    },

    -- Special Lua Config from https://github.com/neovim/nvim-lspconfig/blob/master/lsp/lua_ls.lua, slightly modified
    lua_ls = {
      on_init = function(client)
        client.server_capabilities.documentFormattingProvider = false -- formatting is done by stylua.

        if client.workspace_folders then
          local path = client.workspace_folders[1].name
          -- TLDR: if not is nvim config dir and is lua project.
          if path ~= vim.fn.stdpath 'config' and (vim.uv.fs_stat(path .. '/.luarc.json') or vim.uv.fs_stat(path .. '/.luarc.jsonc')) then return end
        end

        -- Neovim config specific settings
        ---@type lspconfig.settings.lua_ls
        ---@type table<string, unknown>
        local ccsl_overwrite = {
          runtime = {
            version = 'LuaJIT',
            path = { 'lua/?.lua', 'lua/?/init.lua' },
          },
          workspace = {
            checkThirdParty = false,
            library = vim.tbl_filter(function(d) return not d:match(vim.fn.stdpath 'config' .. '/?a?f?t?e?r?') end, vim.api.nvim_get_runtime_file('', true)),
          },
        }

        client.config.settings.Lua = vim.tbl_deep_extend('force', client.config.settings.Lua, ccsl_overwrite)
      end,
      ---@type lspconfig.settings.lua_ls
      ---@type table<string, unknown>
      settings = {
        Lua = {
          format = { enable = false }, -- formatting is done by stylua
        },
      },
    },
  }

  -- Automatically install LSPs and related tools to nvim's stdpath
  require('mason').setup {}
  -- Ensure the servers and tools above are installed
  --
  -- To check the current status of installed tools and/or manually install
  -- other tools manually at runtiem, run
  --    :Mason
  local ensure_installed = vim.tbl_keys(servers or {})
  vim.list_extend(ensure_installed, {
    -- Other stuffs I might want in the future
  })

  require('mason-tool-installer').setup { ensure_installed = ensure_installed }

  for name, server in pairs(servers) do
    vim.lsp.config(name, server)
    vim.lsp.enable(name)
  end
end

-- ============================================================
-- SECTION 7: FORMATTING
-- conform.nvim setup and keymap
-- ============================================================
do
  -- [[ Formatting ]]
  vim.pack.add { GH 'stevearc/conform.nvim' }
  require('conform').setup {
    notify_on_error = true,
    format_on_save = {
      lsp_format = 'fallback',
      timeout_ms = 500,
    },
    default_format_opts = {
      lsp_format = 'fallback', -- Use external formatters by default
    },
    formatters = {
      rustfmt = {},
      jsonls = {}, -- TODO: Doesn't actually format atm
    },
    formatters_by_ft = {
      rust = { 'rustfmt' },
      python = { 'black' },
      lua = { 'stylua' },
      md = { 'codespell' }, -- natural language spelling
    },
  }

  vim.keymap.set({ 'n', 'v' }, '<leader>f', function() require('conform').format { async = true } end, { desc = '[F]ormat buffer' })
end

-- ============================================================
-- SECTION 8: AUTOCOMPLETE
-- blink.cmp
-- ============================================================
do
  -- [[ Autocomplete Engine ]]
  vim.pack.add { { src = GH 'saghen/blink.cmp', version = vim.version.range '1.*' } }
  ---@type blink.cmp.Config
  require('blink.cmp').setup {
    keymap = {
      preset = 'default', -- Similar to nvims integrated autocomplete
    },

    appearance = {
      nerd_font_variant = 'mono',
    },

    completion = {
      documentation = { auto_show = true, auto_show_delay_ms = 1000 },
      ghost_text = {
        enabled = true,
      },
    },

    sources = {
      default = { 'lsp', 'path' },
    },

    -- Is compiled with system cargo config instead
    fuzzy = { implementation = 'rust', prebuilt_binaries = { download = false } },

    signature = { enabled = true },
  }
end

-- ============================================================
-- SECTION 9: TREESITTER
-- Parser installation, syntax highlighting, folds, indentation
-- ============================================================
do
  -- [[ Configure Treesitter ]]
  --  Used to highlight, edit, and navigate code
  --
  --  See `:help nvim-treesitter-intro`

  vim.pack.add { { src = GH 'nvim-treesitter/nvim-treesitter', version = 'main' } }

  -- Ensure basic parsers are installed
  local parsers = { 'bash', 'c', 'diff', 'html', 'lua', 'luadoc', 'markdown', 'markdown_inline', 'query', 'vim', 'vimdoc', 'python', 'json', 'yaml' }
  require('nvim-treesitter').install(parsers)

  ---@param buf integer
  ---@param language string
  local function treesitter_try_attach(buf, language)
    -- Check if a parser exists and load it
    if not vim.treesitter.language.add(language) then return end
    -- Enable syntax highlighting and other treesitter features
    vim.treesitter.start(buf, language)

    -- Check if treesitter indentation is available for this language, if so enable it; fall back onto vims
    local has_indent_query = vim.treesitter.query.get(language, 'indents') ~= nil

    -- Enable treesitter based indentation
    if has_indent_query then vim.bo.indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()" end
  end

  local available_parsers = require('nvim-treesitter').get_available()
  vim.api.nvim_create_autocmd('FileType', {
    callback = function(args)
      local buf, filetype = args.buf, args.match

      local language = vim.treesitter.language.get_lang(filetype)
      if not language then return end

      local installed_parsers = require('nvim-treesitter').get_installed 'parsers'

      if vim.tbl_contains(installed_parsers, language) then
        -- Enable the parser if it is already installed
        treesitter_try_attach(buf, language)
      elseif vim.tbl_contains(available_parsers, language) then
        -- If a parser is available in `nvim-treesitter`, auto-install it and enable it after the installation is done
        require('nvim-treesitter').install(language):await(function() treesitter_try_attach(buf, language) end)
      else
        -- Try to enable treesitter features in case the parser exists but is not available from `nvim-treesitter`
        treesitter_try_attach(buf, language)
      end
    end,
  })
end

-- ============================================================
-- SECTION 10: nvim.image & nvim.diagram
-- Image and diagram preview
-- ============================================================
vim.pack.add { GH '3rd/image.nvim' }
require('image').setup {
  backend = 'kitty',
  kitty_method = 'normal',
  processor = 'magick_cli',
  integrations = {
    markdown = {
      enabled = true,
      download_remote_images = true,
    },
  },
}

vim.pack.add { GH '3rd/diagram.nvim' }
require('diagram').setup {
  integrations = {
    require 'diagram.integrations.markdown',
    require 'diagram.integrations.neorg',
  },
  events = {
    render_buffer = { 'BufWrite', 'BufEnter' },
    clear_buffer = { 'BufLeave' },
  },
  renderer_options = {
    mermaid = {
      cli_args = { '-b', 'black' },
      theme = 'dark',
      scale = 3.0,
    },
    'plantuml',
    'd2',
    'gnuplot',
  },
}

-- ============================================================
-- SECTION 11: NEOTREE
-- File system tree sidebar
-- ============================================================
do
  vim.pack.add {
    GH 'nvim-neo-tree/neo-tree.nvim',
    GH 'nvim-lua/plenary.nvim', -- FS scanning and backand stuff
    GH 'MunifTanjim/nui.nvim', -- UI
    GH 'nvim-tree/nvim-web-devicons', -- Required for icons cuz can't use the mini icons..
  }

  require('neo-tree').setup {
    close_if_last_window = true,
    use_libuv_file_watcher = true,
    filesystem = {
      filtered_items = {
        hide_dotfiles = false,
      },
      follow_current_file = {
        enabled = true,
      },
      window = {
        mappings = {
          ['\\'] = 'close_window',
        },
      },
    },
  }
end

-- The line beneath this is called `modeline`. See `:help modeline`
-- vim: ts=2 sts=2 sw=2 et
