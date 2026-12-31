local config_dir = vim.fs.dirname(debug.getinfo(1, "S").source:sub(2))
-- Use the packaged configuration even when another Neovim config is installed.
vim.opt.rtp:remove(vim.fn.stdpath("config"))
vim.opt.rtp:remove(vim.fn.stdpath("config") .. "/after")
vim.opt.rtp:prepend(config_dir)

vim.g.mapleader = " "
vim.g.maplocalleader = " "
vim.g.have_nerd_font = true
vim.g.loaded_node_provider = 0
vim.g.loaded_perl_provider = 0
vim.g.loaded_python3_provider = 0
vim.g.loaded_ruby_provider = 0

vim.opt.termguicolors = true
vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.mouse = "a"
vim.opt.showmode = false
vim.opt.confirm = true
vim.opt.breakindent = true
vim.opt.undofile = true
vim.opt.ignorecase = true
vim.opt.smartcase = true
vim.opt.signcolumn = "yes"
vim.opt.updatetime = 200
vim.opt.timeoutlen = 400
vim.opt.splitright = true
vim.opt.splitbelow = true
vim.opt.splitkeep = "screen"
vim.opt.list = true
vim.opt.listchars = { tab = "» ", trail = "·", nbsp = "␣", extends = "›", precedes = "‹" }
vim.opt.inccommand = "split"
vim.opt.cursorline = true
vim.opt.cursorlineopt = "number"
vim.opt.scrolloff = 8
vim.opt.sidescrolloff = 8
vim.opt.wrap = false
vim.opt.expandtab = true
vim.opt.smartindent = true
vim.opt.formatoptions = "jcroql"
vim.opt.foldlevel = 99
vim.opt.foldlevelstart = 99
vim.opt.pumheight = 10
vim.opt.completeopt = { "menuone", "noselect" }
vim.opt.tabstop = 4
vim.opt.shiftwidth = 4
vim.opt.shm:append("I")

vim.diagnostic.config({
  virtual_text = { spacing = 2, source = "if_many" },
  signs = true,
  underline = true,
  update_in_insert = false,
  severity_sort = true,
  float = { border = "rounded", source = "if_many" },
})

vim.keymap.set({ "n", "v" }, "<leader>y", '"+y', { desc = "Yank to clipboard" })
vim.keymap.set({ "n", "v" }, "<leader>p", '"+p', { desc = "Paste from clipboard" })
vim.keymap.set("n", "<Esc>", "<cmd>nohlsearch<CR>")
vim.keymap.set("n", "<leader>q", vim.diagnostic.setloclist, { desc = "Open diagnostic location list" })
vim.keymap.set("n", "<leader>cd", vim.diagnostic.open_float, { desc = "Show diagnostic" })
vim.keymap.set("t", "<Esc><Esc>", "<C-\\><C-n>", { desc = "Exit terminal mode" })
vim.keymap.set("n", "<C-h>", "<C-w><C-h>", { desc = "Move focus to the left window" })
vim.keymap.set("n", "<C-l>", "<C-w><C-l>", { desc = "Move focus to the right window" })
vim.keymap.set("n", "<C-j>", "<C-w><C-j>", { desc = "Move focus to the lower window" })
vim.keymap.set("n", "<C-k>", "<C-w><C-k>", { desc = "Move focus to the upper window" })

vim.api.nvim_create_autocmd("TextYankPost", {
  desc = "Highlight when yanking (copying) text",
  group = vim.api.nvim_create_augroup("kickstart-highlight-yank", { clear = true }),
  callback = function()
    (vim.hl or vim.highlight).on_yank()
  end,
})

vim.api.nvim_create_autocmd("BufReadPost", {
  desc = "Restore the cursor position when reopening a file",
  group = vim.api.nvim_create_augroup("restore-cursor", { clear = true }),
  callback = function(event)
    local mark = vim.api.nvim_buf_get_mark(event.buf, '"')
    local line_count = vim.api.nvim_buf_line_count(event.buf)
    if mark[1] > 0 and mark[1] <= line_count then
      pcall(vim.api.nvim_win_set_cursor, 0, mark)
    end
  end,
})

require("lazy").setup({
  -- Nix manages Lazy itself; exclude its read-only files from Lazy's update tasks.
  { "folke/lazy.nvim", enabled = false },

  { "tpope/vim-sleuth", event = { "BufReadPost", "BufNewFile" } },

  {
    "lewis6991/gitsigns.nvim",
    event = "VeryLazy",
    opts = {
      signs = {
        add = { text = "+" },
        change = { text = "~" },
        delete = { text = "_" },
        topdelete = { text = "‾" },
        changedelete = { text = "~" },
      },
      on_attach = function(bufnr)
        local gitsigns = require("gitsigns")

        local function map(mode, l, r, opts)
          opts = opts or {}
          opts.buffer = bufnr
          vim.keymap.set(mode, l, r, opts)
        end

        map("n", "]c", function()
          if vim.wo.diff then
            vim.cmd.normal({ "]c", bang = true })
          else
            gitsigns.nav_hunk("next")
          end
        end, { desc = "Jump to next git [c]hange" })

        map("n", "[c", function()
          if vim.wo.diff then
            vim.cmd.normal({ "[c", bang = true })
          else
            gitsigns.nav_hunk("prev")
          end
        end, { desc = "Jump to previous git [c]hange" })

        map("v", "<leader>hs", function()
          gitsigns.stage_hunk({ vim.fn.line("."), vim.fn.line("v") })
        end, { desc = "stage git hunk" })
        map("v", "<leader>hr", function()
          gitsigns.reset_hunk({ vim.fn.line("."), vim.fn.line("v") })
        end, { desc = "reset git hunk" })
        map("n", "<leader>hs", gitsigns.stage_hunk, { desc = "git [s]tage hunk" })
        map("n", "<leader>hr", gitsigns.reset_hunk, { desc = "git [r]eset hunk" })
        map("n", "<leader>hS", gitsigns.stage_buffer, { desc = "git [S]tage buffer" })
        map("n", "<leader>hu", gitsigns.undo_stage_hunk, { desc = "git [u]ndo stage hunk" })
        map("n", "<leader>hR", gitsigns.reset_buffer, { desc = "git [R]eset buffer" })
        map("n", "<leader>hp", gitsigns.preview_hunk, { desc = "git [p]review hunk" })
        map("n", "<leader>hb", gitsigns.blame_line, { desc = "git [b]lame line" })
        map("n", "<leader>hd", gitsigns.diffthis, { desc = "git [d]iff against index" })
        map("n", "<leader>hD", function()
          gitsigns.diffthis("@")
        end, { desc = "git [D]iff against last commit" })
        map("n", "<leader>tb", gitsigns.toggle_current_line_blame, { desc = "[T]oggle git show [b]lame line" })
        map("n", "<leader>tD", gitsigns.toggle_deleted, { desc = "[T]oggle git show [D]eleted" })
      end,
    },
  },

  {
    "folke/which-key.nvim",
    event = "VeryLazy",
    opts = {
      icons = { mappings = vim.g.have_nerd_font, keys = {} },
      spec = {
        { "<leader>c", group = "[C]ode", mode = { "n", "x" } },
        { "<leader>d", group = "[D]ocument" },
        { "<leader>r", group = "[R]ename" },
        { "<leader>s", group = "[S]earch" },
        { "<leader>w", group = "[W]orkspace" },
        { "<leader>t", group = "[T]oggle" },
        { "<leader>h", group = "Git [H]unk", mode = { "n", "v" } },
      },
    },
  },

  {
    "ibhagwan/fzf-lua",
    cmd = { "FzfLua" },
    -- stylua: ignore
    keys = {
      { "<leader>sh", desc = "[S]earch [H]elp" },
      { "<leader>sk", desc = "[S]earch [K]eymaps" },
      { "<leader>sf", desc = "[S]earch [F]iles" },
      { "<leader>ss", desc = "[S]earch [S]elect" },
      { "<leader>sw", desc = "[S]earch current [W]ord" },
      { "<leader>sg", desc = "[S]earch by [G]rep" },
      { "<leader>sd", desc = "[S]earch [D]iagnostics" },
      { "<leader>sr", desc = "[S]earch [R]esume" },
      { "<leader>s.", desc = '[S]earch Recent Files ("." for repeat)' },
      { "<leader><leader>", desc = "[ ] Find existing buffers" },
      { "<leader>/", desc = "[/] Fuzzily search in current buffer" },
      { "<leader>s/", desc = "[S]earch [/] in Open Files" },
      { "<leader>sn", desc = "[S]earch [N]eovim files" },
    },
    dependencies = {
      { "nvim-tree/nvim-web-devicons", enabled = vim.g.have_nerd_font },
    },
    config = function()
      local fzf = require("fzf-lua")
      fzf.setup({ "default-title" })
      fzf.register_ui_select()

      vim.keymap.set("n", "<leader>sh", fzf.helptags, { desc = "[S]earch [H]elp" })
      vim.keymap.set("n", "<leader>sk", fzf.keymaps, { desc = "[S]earch [K]eymaps" })
      vim.keymap.set("n", "<leader>sf", fzf.files, { desc = "[S]earch [F]iles" })
      vim.keymap.set("n", "<leader>ss", fzf.builtin, { desc = "[S]earch [S]elect" })
      vim.keymap.set("n", "<leader>sw", fzf.grep_cword, { desc = "[S]earch current [W]ord" })
      vim.keymap.set("n", "<leader>sg", fzf.live_grep, { desc = "[S]earch by [G]rep" })
      vim.keymap.set("n", "<leader>sd", fzf.diagnostics_workspace, { desc = "[S]earch [D]iagnostics" })
      vim.keymap.set("n", "<leader>sr", fzf.resume, { desc = "[S]earch [R]esume" })
      vim.keymap.set("n", "<leader>s.", fzf.oldfiles, { desc = '[S]earch Recent Files ("." for repeat)' })
      vim.keymap.set("n", "<leader><leader>", fzf.buffers, { desc = "[ ] Find existing buffers" })

      vim.keymap.set("n", "<leader>/", fzf.lgrep_curbuf, { desc = "[/] Fuzzily search in current buffer" })

      vim.keymap.set("n", "<leader>s/", function()
        local paths = {}
        for _, bufnr in ipairs(vim.api.nvim_list_bufs()) do
          if vim.api.nvim_buf_is_loaded(bufnr) and vim.bo[bufnr].buflisted and vim.bo[bufnr].buftype == "" then
            local name = vim.api.nvim_buf_get_name(bufnr)
            local stat = name ~= "" and vim.uv.fs_stat(name)
            if stat and stat.type == "file" then
              paths[#paths + 1] = name
            end
          end
        end
        if #paths == 0 then
          vim.notify("No open files to search", vim.log.levels.INFO)
          return
        end
        fzf.live_grep({
          rg_opts = "--column --line-number --no-heading --color=always --smart-case --",
          search_paths = paths,
          prompt = "Live Grep (open files)> ",
        })
      end, { desc = "[S]earch [/] in Open Files" })

      vim.keymap.set("n", "<leader>sn", function()
        fzf.files({ cwd = config_dir })
      end, { desc = "[S]earch [N]eovim files" })
    end,
  },

  {
    "neovim/nvim-lspconfig",
    event = { "BufReadPre", "BufNewFile" },
    dependencies = {
      "saghen/blink.cmp",
    },
    config = function()
      local highlight_group = vim.api.nvim_create_augroup("kickstart-lsp-highlight", { clear = true })
      local highlight_method = vim.lsp.protocol.Methods.textDocument_documentHighlight

      vim.api.nvim_create_autocmd("LspAttach", {
        group = vim.api.nvim_create_augroup("kickstart-lsp-attach", { clear = true }),
        callback = function(event)
          local map = function(keys, func, desc, mode)
            mode = mode or "n"
            vim.keymap.set(mode, keys, func, { buffer = event.buf, desc = "LSP: " .. desc })
          end

          map("gd", require("fzf-lua").lsp_definitions, "[G]oto [D]efinition")
          map("gr", require("fzf-lua").lsp_references, "[G]oto [R]eferences")
          map("gI", require("fzf-lua").lsp_implementations, "[G]oto [I]mplementation")
          map("<leader>D", require("fzf-lua").lsp_typedefs, "Type [D]efinition")
          map("<leader>ds", require("fzf-lua").lsp_document_symbols, "[D]ocument [S]ymbols")
          map("<leader>ws", require("fzf-lua").lsp_live_workspace_symbols, "[W]orkspace [S]ymbols")
          map("<leader>rn", vim.lsp.buf.rename, "[R]e[n]ame")
          map("<leader>ca", vim.lsp.buf.code_action, "[C]ode [A]ction", { "n", "x" })

          map("<leader>co", function()
            vim.lsp.buf.code_action({
              context = { only = { "source.organizeImports" } },
              apply = true,
            })
          end, "[C]ode [O]rganize imports")

          map("gD", vim.lsp.buf.declaration, "[G]oto [D]eclaration")
          map("<C-k>", vim.lsp.buf.signature_help, "Signature Help", "i")

          local client = vim.lsp.get_client_by_id(event.data.client_id)
          if client and client:supports_method(highlight_method, event.buf) then
            vim.api.nvim_clear_autocmds({ group = highlight_group, buffer = event.buf })
            vim.api.nvim_create_autocmd({ "CursorHold", "CursorHoldI" }, {
              buffer = event.buf,
              group = highlight_group,
              callback = vim.lsp.buf.document_highlight,
            })

            vim.api.nvim_create_autocmd({ "CursorMoved", "CursorMovedI" }, {
              buffer = event.buf,
              group = highlight_group,
              callback = vim.lsp.buf.clear_references,
            })

            vim.api.nvim_create_autocmd("LspDetach", {
              buffer = event.buf,
              group = highlight_group,
              callback = function(detach)
                for _, attached in ipairs(vim.lsp.get_clients({ bufnr = detach.buf, method = highlight_method })) do
                  if attached.id ~= detach.data.client_id then
                    return
                  end
                end
                vim.api.nvim_buf_call(detach.buf, vim.lsp.buf.clear_references)
                vim.api.nvim_clear_autocmds({ group = highlight_group, buffer = detach.buf })
              end,
            })
          end

          if client and client:supports_method(vim.lsp.protocol.Methods.textDocument_inlayHint) then
            map("<leader>th", function()
              vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = event.buf }), { bufnr = event.buf })
            end, "[T]oggle Inlay [H]ints")
          end
        end,
      })

      local capabilities = vim.lsp.protocol.make_client_capabilities()
      capabilities = vim.tbl_deep_extend("force", capabilities, require("blink.cmp").get_lsp_capabilities())

      local function lsp_command(package, executable, ...)
        local command = { executable }
        if vim.fn.executable(executable) == 0 then
          command = { "nix", "shell", "nixpkgs#" .. package, "--command", executable }
        end
        return vim.list_extend(command, { ... })
      end

      local servers = {
        gopls = {
          cmd = lsp_command("gopls", "gopls"),
          settings = { gopls = { gofumpt = true, staticcheck = true } },
        },
        basedpyright = {
          cmd = lsp_command("basedpyright", "basedpyright-langserver", "--stdio"),
          settings = {
            basedpyright = {
              analysis = { diagnosticMode = "openFilesOnly", typeCheckingMode = "standard" },
            },
          },
        },
        rust_analyzer = {
          cmd = lsp_command("rust-analyzer", "rust-analyzer"),
          cmd_env = {
            CARGO_TARGET_DIR = "target/analyzer",
          },
        },
        zls = { cmd = lsp_command("zls", "zls") },
        elixirls = { cmd = lsp_command("elixir-ls", "elixir-ls") },
        ts_ls = { cmd = lsp_command("typescript-language-server", "typescript-language-server", "--stdio") },
        svelte = { cmd = lsp_command("svelte-language-server", "svelteserver", "--stdio") },
        nil_ls = { cmd = lsp_command("nil", "nil") },
        yamlls = { cmd = lsp_command("yaml-language-server", "yaml-language-server", "--stdio") },
        jsonls = {
          cmd = lsp_command("vscode-langservers-extracted", "vscode-json-language-server", "--stdio"),
        },
        lua_ls = {
          cmd = lsp_command("lua-language-server", "lua-language-server"),
          settings = {
            Lua = {
              runtime = { version = "LuaJIT" },
              diagnostics = { globals = { "vim" } },
              workspace = { checkThirdParty = false },
              telemetry = { enable = false },
            },
          },
        },
      }

      for name, server in pairs(servers) do
        server.capabilities = vim.tbl_deep_extend("force", {}, capabilities, server.capabilities or {})
        vim.lsp.config(name, server)
        vim.lsp.enable(name)
      end
    end,
  },
  {
    "j-hui/fidget.nvim",
    event = "LspAttach",
    opts = {
      notification = {
        window = {
          winblend = 0,
        },
      },
    },
  },

  {
    "stevearc/conform.nvim",
    event = { "BufWritePre" },
    cmd = { "ConformInfo" },
    keys = {
      {
        "<leader>f",
        function()
          vim.lsp.buf.code_action({
            context = { only = { "source.organizeImports" } },
            apply = true,
          })
          require("conform").format({ async = true, lsp_format = "fallback" })
        end,
        mode = "",
        desc = "[F]ormat buffer",
      },
    },
    opts = {
      notify_on_error = false,
      format_on_save = function(bufnr)
        local disable_filetypes = { c = true, cpp = true }
        return {
          timeout_ms = 2000,
          lsp_format = disable_filetypes[vim.bo[bufnr].filetype] and "never" or "fallback",
        }
      end,
      formatters_by_ft = {},
    },
  },

  {
    "saghen/blink.cmp",
    event = "InsertEnter",
    version = "1.*",
    opts = {
      keymap = {
        preset = "none",
        ["<C-n>"] = { "select_next", "fallback" },
        ["<C-p>"] = { "select_prev", "fallback" },
        ["<C-b>"] = { "scroll_documentation_up", "fallback" },
        ["<C-f>"] = { "scroll_documentation_down", "fallback" },
        ["<Tab>"] = { "select_next", "snippet_forward", "fallback" },
        ["<S-Tab>"] = { "select_prev", "snippet_backward", "fallback" },
        ["<CR>"] = { "accept", "fallback" },
        ["<C-e>"] = { "hide", "fallback" },
        ["<S-Space>"] = { "show", "fallback" },
      },
      sources = {
        default = { "lsp", "path", "snippets", "buffer" },
      },
      completion = {
        accept = { auto_brackets = { enabled = true } },
      },
    },
  },

  {
    "stevearc/oil.nvim",
    -- Must load eagerly to hijack directory buffers since netrw is disabled.
    lazy = false,
    keys = {
      { "<leader>e", "<CMD>Oil<CR>", desc = "Open file explorer" },
    },
    opts = { keymaps = { ["<leader>e"] = "actions.close" } },
    dependencies = {
      { "nvim-tree/nvim-web-devicons", enabled = vim.g.have_nerd_font },
    },
  },

  {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    lazy = false,
    build = ":TSUpdate",
    config = function(_, opts)
      local treesitter = require("nvim-treesitter")
      treesitter.setup(opts)

      local installed = treesitter.get_installed()
      vim.opt.foldmethod = "expr"
      vim.opt.foldexpr = "v:lua.vim.treesitter.foldexpr()"
      local function start(buf)
        local ft = vim.bo[buf].filetype
        if ft == "" then
          return
        end
        local lang = vim.treesitter.language.get_lang(ft)
        if lang and vim.tbl_contains(installed, lang) then
          pcall(vim.treesitter.start, buf)
        end
      end
      vim.api.nvim_create_autocmd("FileType", {
        callback = function(args)
          start(args.buf)
        end,
      })
      start(vim.api.nvim_get_current_buf())
    end,
  },

  {
    "windwp/nvim-autopairs",
    event = "InsertEnter",
    opts = {
      fast_wrap = {},
      disable_filetype = { "fzf", "vim" },
    },
  },

  {
    "mg979/vim-visual-multi",
    keys = { { "<C-n>" }, { "<C-S-n>" } },
    init = function()
      vim.g.VM_theme = "codedark"
    end,
  },
  {
    "folke/flash.nvim",
    -- stylua: ignore
    keys = {
      { "s", mode = { "n", "x", "o" }, function() require("flash").jump() end, desc = "Flash" },
      { "S", mode = { "n", "x", "o" }, function() require("flash").treesitter() end, desc = "Flash Treesitter" },
      { "r", mode = "o", function() require("flash").remote() end, desc = "Remote Flash" },
      { "R", mode = { "o", "x" }, function() require("flash").treesitter_search() end, desc = "Treesitter Search" },
      { "<c-s>", mode = { "c" }, function() require("flash").toggle() end, desc = "Toggle Flash Search" },
    },
  },
  {
    "voldikss/vim-floaterm",
    -- stylua: ignore
    keys = {
      { "<C-t>", "<CMD>FloatermToggle<CR>", desc = "Toggle floaterm" },
      { "<C-n>", "<C-\\><C-N>:FloatermNew<CR>", mode = "t", desc = "Create a new floaterm window" },
      { "<C-h>", "<C-\\><C-N><C-w>h", mode = "t", desc = "Move focus to the left window" },
      { "<C-l>", "<C-\\><C-N><C-w>l", mode = "t", desc = "Move focus to the right window" },
      { "<C-k>", "<C-\\><C-N>:FloatermPrev<CR>", mode = "t", desc = "Goto previous floaterm window" },
      { "<C-j>", "<C-\\><C-N>:FloatermNext<CR>", mode = "t", desc = "Goto next floaterm window" },
      { "<C-t>", "<C-\\><C-N>:FloatermToggle<CR>", mode = "t", desc = "Toggle floaterm" },
      { "<C-x>", "<C-\\><C-N>:FloatermKill<CR>", mode = "t", desc = "Kill floaterm" },
    },
    config = function()
      vim.g.floaterm_wintype = "float"
      vim.g.floaterm_position = "bottom"
      vim.g.floaterm_autoinsert = true
      vim.g.floaterm_width = 0.98
      vim.g.floaterm_height = 0.3
      vim.g.floaterm_title = (
        vim.g.have_nerd_font and "─────  Terminal [$1|$2] " or "───── Terminal [$1|$2] "
      )
      vim.cmd.hi("FloatermBorder guibg=none")
    end,
  },

  { import = "plugins" },
}, {
  -- Plugin versions remain managed by Lazy, with its lockfile in writable state.
  lockfile = vim.fn.stdpath("state") .. "/lazy-lock.json",
  rocks = { enabled = false },
  ui = { border = "single" },
  performance = {
    cache = { enabled = true },
    reset_packpath = true,
    rtp = {
      reset = false,
      disabled_plugins = {
        "2html_plugin",
        "tohtml",
        "getscript",
        "getscriptPlugin",
        "gzip",
        "logipat",
        "netrw",
        "netrwPlugin",
        "netrwSettings",
        "netrwFileHandlers",
        "matchit",
        "tar",
        "tarPlugin",
        "rrhelper",
        "spellfile_plugin",
        "vimball",
        "vimballPlugin",
        "zip",
        "zipPlugin",
        "tutor",
        "rplugin",
        "synmenu",
        "optwin",
        "compiler",
        "bugreport",
      },
    },
  },
})
