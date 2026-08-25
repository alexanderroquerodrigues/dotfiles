-----------------------------------------------------------
-- Leader
-----------------------------------------------------------

vim.g.mapleader = " "
vim.g.maplocalleader = " "

-----------------------------------------------------------
-- Basic settings
-----------------------------------------------------------

vim.opt.number = true
vim.opt.relativenumber = true

vim.opt.expandtab = true
vim.opt.shiftwidth = 4
vim.opt.tabstop = 4
vim.opt.softtabstop = 4

vim.opt.smartindent = true
vim.opt.autoindent = true

vim.opt.termguicolors = true
vim.opt.signcolumn = "yes"
vim.opt.cursorline = true

vim.opt.ignorecase = true
vim.opt.smartcase = true

vim.opt.updatetime = 300
vim.opt.timeoutlen = 500

vim.opt.splitright = true
vim.opt.splitbelow = true

vim.opt.wrap = false
vim.opt.scrolloff = 8
vim.opt.mouse = "a"
vim.opt.clipboard = "unnamedplus"

vim.opt.backup = false
vim.opt.writebackup = false
vim.opt.swapfile = false

-----------------------------------------------------------
-- Window navigation + resizing
-----------------------------------------------------------

vim.keymap.set("n", "<C-h>", "<C-w>h", { silent = true, desc = "Window: focus left" })
vim.keymap.set("n", "<C-j>", "<C-w>j", { silent = true, desc = "Window: focus down" })
vim.keymap.set("n", "<C-k>", "<C-w>k", { silent = true, desc = "Window: focus up" })
vim.keymap.set("n", "<C-l>", "<C-w>l", { silent = true, desc = "Window: focus right" })

-- Hold Alt and tap arrows to resize repeatedly, no <C-w> prefix needed.
vim.keymap.set("n", "<A-Up>", "<cmd>resize +2<CR>", { silent = true, desc = "Window: increase height" })
vim.keymap.set("n", "<A-Down>", "<cmd>resize -2<CR>", { silent = true, desc = "Window: decrease height" })
vim.keymap.set("n", "<A-Left>", "<cmd>vertical resize -2<CR>", { silent = true, desc = "Window: decrease width" })
vim.keymap.set("n", "<A-Right>", "<cmd>vertical resize +2<CR>", { silent = true, desc = "Window: increase width" })

-----------------------------------------------------------
-- Plugins
-----------------------------------------------------------

vim.cmd([[
call plug#begin(stdpath('data') . '/plugged')

Plug 'nvim-treesitter/nvim-treesitter'
Plug 'neovim/nvim-lspconfig'

" Tool installer (gopls, delve, golangci-lint, goimports, gofumpt)
Plug 'williamboman/mason.nvim'
Plug 'WhoIsSethDaniel/mason-tool-installer.nvim'

Plug 'hrsh7th/nvim-cmp'
Plug 'hrsh7th/cmp-nvim-lsp'
Plug 'hrsh7th/cmp-nvim-lsp-signature-help'
Plug 'hrsh7th/cmp-buffer'
Plug 'hrsh7th/cmp-path'

Plug 'L3MON4D3/LuaSnip'
Plug 'saadparwaiz1/cmp_luasnip'

Plug 'nvim-tree/nvim-tree.lua'
Plug 'nvim-tree/nvim-web-devicons'

Plug 'folke/which-key.nvim'

" Fuzzy finding
Plug 'nvim-lua/plenary.nvim'
Plug 'nvim-telescope/telescope.nvim'

" Git
Plug 'lewis6991/gitsigns.nvim'

" Statusline / diagnostics list
Plug 'nvim-lualine/lualine.nvim'
Plug 'folke/trouble.nvim'

" Linting
Plug 'mfussenegger/nvim-lint'

" Debugger (Go)
Plug 'mfussenegger/nvim-dap'
Plug 'nvim-neotest/nvim-nio'
Plug 'rcarriga/nvim-dap-ui'
Plug 'leoluz/nvim-dap-go'
Plug 'theHamsta/nvim-dap-virtual-text'

Plug 'stevearc/dressing.nvim'

call plug#end()
]])


local dressing_ok, dressing = pcall(require, "dressing")

if dressing_ok then
    dressing.setup({
        select = {
            enabled = true,
        },
    })
end

-----------------------------------------------------------
-- Mason (auto-install Go tooling)
-----------------------------------------------------------

local mason_ok, mason = pcall(require, "mason")

if mason_ok then
    mason.setup()
end

local mason_tool_ok, mason_tool_installer = pcall(require, "mason-tool-installer")

if mason_tool_ok then
    mason_tool_installer.setup({
        ensure_installed = {
            "gopls",
            "delve",
            "golangci-lint",
            "goimports",
            "gofumpt",
        },
    })
end

-----------------------------------------------------------
-- Treesitter
-----------------------------------------------------------

local treesitter_ok, treesitter = pcall(require, "nvim-treesitter")

if treesitter_ok then
    treesitter.setup({
        install_dir = vim.fn.stdpath("data") .. "/site",
    })

    vim.api.nvim_create_autocmd("FileType", {
        pattern = {
            "go",
            "gomod",
            "gosum",
            "lua",
            "json",
            "yaml",
            "bash",
            "vim",
            "vimdoc",
        },

        callback = function()
            -- Syntax highlighting
            vim.treesitter.start()

            -- Treesitter indentation
            vim.bo.indentexpr =
                "v:lua.require'nvim-treesitter'.indentexpr()"
        end,
    })
end

-----------------------------------------------------------
-- Completion
-----------------------------------------------------------

local cmp_ok, cmp = pcall(require, "cmp")

if cmp_ok then
    cmp.setup({
        snippet = {
            expand = function(args)
                require("luasnip").lsp_expand(args.body)
            end,
        },

        mapping = cmp.mapping.preset.insert({
            -- Next completion
            ["<C-n>"] = cmp.mapping.select_next_item(),

            -- Previous completion
            ["<C-p>"] = cmp.mapping.select_prev_item(),

            -- Manually trigger completion
            ["<C-Space>"] = cmp.mapping.complete(),

            -- Accept completion
            ["<CR>"] = cmp.mapping.confirm({
                select = true,
            }),

            -- Tab
            ["<Tab>"] = cmp.mapping(function(fallback)
                if cmp.visible() then
                    cmp.select_next_item()

                elseif require("luasnip").expand_or_jumpable() then
                    require("luasnip").expand_or_jump()

                else
                    fallback()
                end
            end, {
                "i",
                "s",
            }),

            -- Shift Tab
            ["<S-Tab>"] = cmp.mapping(function(fallback)
                if cmp.visible() then
                    cmp.select_prev_item()

                elseif require("luasnip").jumpable(-1) then
                    require("luasnip").jump(-1)

                else
                    fallback()
                end
            end, {
                "i",
                "s",
            }),
        }),

        sources = cmp.config.sources({
            { name = "nvim_lsp" },
            { name = "nvim_lsp_signature_help" },
            { name = "luasnip" },
            { name = "buffer" },
            { name = "path" },
        }),
    })
end

-----------------------------------------------------------
-- Go LSP
-----------------------------------------------------------

local cmp_lsp_ok, cmp_nvim_lsp = pcall(require, "cmp_nvim_lsp")

local capabilities = cmp_lsp_ok
    and cmp_nvim_lsp.default_capabilities()
    or vim.lsp.protocol.make_client_capabilities()

vim.lsp.config("gopls", {
    capabilities = capabilities,

    settings = {
        gopls = {
            gofumpt = true,
            staticcheck = true,
            usePlaceholders = true,
            completeUnimported = true,

            analyses = {
                unusedparams = true,
                shadow = true,
            },

            hints = {
                assignVariableTypes = true,
                compositeLiteralFields = true,
                constantValues = true,
                functionTypeParameters = true,
                parameterNames = true,
                rangeVariableTypes = true,
            },
        },
    },
})

vim.lsp.enable("gopls")

-- Turn on inlay hints by default, toggle with <leader>ih
vim.api.nvim_create_autocmd("LspAttach", {
    callback = function(args)
        local client = vim.lsp.get_client_by_id(args.data.client_id)
        if client and client:supports_method("textDocument/inlayHint") then
            vim.lsp.inlay_hint.enable(true, { bufnr = args.buf })
        end
    end,
})

vim.keymap.set("n", "<leader>ih", function()
    vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled())
end, {
    silent = true,
    desc = "Toggle inlay hints",
})

-----------------------------------------------------------
-- LSP keybindings
-----------------------------------------------------------

vim.keymap.set("n", "gd", vim.lsp.buf.definition, {
    silent = true,
    desc = "Go to definition",
})

vim.keymap.set("n", "gy", vim.lsp.buf.type_definition, {
    silent = true,
    desc = "Go to type definition",
})

vim.keymap.set("n", "gi", vim.lsp.buf.implementation, {
    silent = true,
    desc = "Go to implementation",
})

vim.keymap.set("n", "gr", vim.lsp.buf.references, {
    silent = true,
    desc = "Find references",
})

vim.keymap.set("n", "K", vim.lsp.buf.hover, {
    silent = true,
    desc = "Hover documentation",
})

-----------------------------------------------------------
-- Rename
-----------------------------------------------------------

vim.keymap.set("n", "<leader>rn", vim.lsp.buf.rename, {
    silent = true,
    desc = "Rename symbol",
})

-----------------------------------------------------------
-- Code actions
-----------------------------------------------------------

vim.keymap.set("n", "<leader>ca", vim.lsp.buf.code_action, {
    silent = true,
    desc = "Code action",
})

-----------------------------------------------------------
-- Diagnostics
-----------------------------------------------------------
vim.diagnostic.config({
    virtual_text = true,  -- show inline text next to the diagnostic
    float = {
        source = "always",
        border = "rounded",
    },
})

vim.keymap.set("n", "[g", vim.diagnostic.goto_prev, {
    silent = true,
    desc = "Previous diagnostic",
})

vim.keymap.set("n", "]g", vim.diagnostic.goto_next, {
    silent = true,
    desc = "Next diagnostic",
})

vim.keymap.set("n", "<leader>d", vim.diagnostic.open_float, {
    silent = true,
    desc = "Show diagnostic",
})

local trouble_ok, trouble = pcall(require, "trouble")

if trouble_ok then
    trouble.setup()

    vim.keymap.set("n", "<leader>xx", "<cmd>Trouble diagnostics toggle<CR>", {
        silent = true,
        desc = "Toggle diagnostics list",
    })
end

-----------------------------------------------------------
-- Formatting + organize imports on save
-----------------------------------------------------------

vim.keymap.set("n", "<leader>f", function()
    vim.lsp.buf.format({ async = true })
end, {
    silent = true,
    desc = "Format",
})

vim.keymap.set("x", "<leader>f", function()
    vim.lsp.buf.format({ async = true })
end, {
    silent = true,
    desc = "Format selection",
})

vim.keymap.set("n", "<leader>oi", function()
    vim.lsp.buf.code_action({
        context = {
            only = {
                "source.organizeImports",
            },
        },

        apply = true,
    })
end, {
    silent = true,
    desc = "Organize imports",
})

-- goimports + gofumpt automatically on every save of a .go file
vim.api.nvim_create_autocmd("BufWritePre", {
    pattern = "*.go",
    callback = function()
        local params = vim.lsp.util.make_range_params()
        params.context = { only = { "source.organizeImports" } }

        local result = vim.lsp.buf_request_sync(0, "textDocument/codeAction", params, 1000)

        for _, res in pairs(result or {}) do
            for _, r in pairs(res.result or {}) do
                if r.edit then
                    vim.lsp.util.apply_workspace_edit(r.edit, "utf-8")
                end
            end
        end

        vim.lsp.buf.format({ async = false })
    end,
})

-----------------------------------------------------------
-- Linting (golangci-lint)
-----------------------------------------------------------

local lint_ok, lint = pcall(require, "lint")

if lint_ok then
    lint.linters_by_ft = {
        go = { "golangcilint" },
    }

    vim.api.nvim_create_autocmd({ "BufWritePost", "BufReadPost" }, {
        pattern = "*.go",
        callback = function()
            lint.try_lint()
        end,
    })
end

-----------------------------------------------------------
-- Debugger (DAP)
-----------------------------------------------------------

local dap_ok, dap = pcall(require, "dap")
local dapui_ok, dapui = pcall(require, "dapui")
local dap_go_ok, dap_go = pcall(require, "dap-go")
local dap_vt_ok, dap_vt = pcall(require, "nvim-dap-virtual-text")

if dap_go_ok then
    -- Sets up dap.configurations.go with "Debug", "Debug test",
    -- "Debug last test" and "Attach remote" out of the box.
    dap_go.setup({
        delve = {
            detached = vim.fn.has("win32") == 0,
        },
    })
end

if dapui_ok then
    -- No docked `layouts` -- elements are opened individually as large,
    -- centered floats instead (see keymaps below) so they don't get
    -- squeezed into a small corner split.
    dapui.setup({
        floating = {
            max_height = 0.9,
            max_width = 0.9,
            border = "rounded",
        },
    })
end

if dap_vt_ok then
    dap_vt.setup({
        enabled = true,
        enabled_commands = true,
        show_stop_reason = true,
        virt_text_pos = "eol",
        all_frames = false,
    })
end

if dap_ok then
    -- Breakpoint / stopped-line signs
    vim.fn.sign_define("DapBreakpoint", { text = "●", texthl = "DiagnosticSignError", linehl = "", numhl = "" })
    vim.fn.sign_define("DapBreakpointCondition", { text = "◆", texthl = "DiagnosticSignWarn", linehl = "", numhl = "" })
    vim.fn.sign_define("DapLogPoint", { text = "◆", texthl = "DiagnosticSignInfo", linehl = "", numhl = "" })
    vim.fn.sign_define("DapStopped", { text = "▶", texthl = "DiagnosticSignOk", linehl = "CursorLine", numhl = "" })
    vim.fn.sign_define("DapBreakpointRejected", { text = "○", texthl = "DiagnosticSignHint", linehl = "", numhl = "" })

    -- Extra launch configs, appended to whatever dap-go already
    -- registered so "Debug test" / "Attach remote" are kept.
    dap.configurations.go = dap.configurations.go or {}

    table.insert(dap.configurations.go, {
        type = "go",
        name = "Debug (with env)",
        request = "launch",
        program = "${file}",
        env = {
            UX = "0",
            OAK_DEBUG_REPL = "1",
        },
    })

    table.insert(dap.configurations.go, {
        type = "go",
        name = "Debug Package",
        request = "launch",
        program = "${fileDirname}",
    })

    table.insert(dap.configurations.go, {
        type = "go",
        name = "Attach to Process",
        mode = "local",
        request = "attach",
        processId = require("dap.utils").pick_process,
    })

    -- Connects to an already-running *headless* `dlv --headless
    -- --accept-multiclient` server (see DlvHeadlessStart below) instead of
    -- spawning a new dlv. dap-go's adapter switches to "connect" mode
    -- whenever `port` is set on the config, regardless of `mode`/`request`.
    -- Reuse this same config to reconnect after detaching -- multiclient
    -- dlv keeps the target (and its goroutines/TCP connections) alive and
    -- resumes the existing session instead of relaunching it.
    table.insert(dap.configurations.go, {
        type = "go",
        name = "Attach to headless dlv (remote)",
        request = "attach",
        mode = "remote",
        host = "127.0.0.1",
        port = function()
            return tonumber(vim.fn.input("dlv headless port: ", "2345"))
        end,
    })
end

-----------------------------------------------------------
-- Debugger: standalone headless dlv
--
-- `dlv dap` (what dap-go spawns by default) refuses
-- --accept-multiclient and dies with its target the moment the DAP
-- client disconnects -- unusable for a TCP server or a process with
-- background goroutines you want to keep alive across restarts of
-- Neovim or the debugger UI. `dlv debug/exec --headless
-- --accept-multiclient --continue` is delve's own answer: a detached,
-- reconnectable server. Start it here, then connect/reconnect with the
-- "Attach to headless dlv (remote)" config above.
-----------------------------------------------------------

local dlv_headless_job = nil

local function dlv_headless_start()
    if dlv_headless_job then
        vim.notify("dlv headless already running (job " .. dlv_headless_job .. ")", vim.log.levels.WARN)
        return
    end

    local port = vim.fn.input("Listen port: ", "2345")
    if port == "" then
        return
    end

    local target = vim.fn.input("Package/dir to debug: ", vim.fn.expand("%:p:h"), "dir")
    if target == "" then
        return
    end

    local extra_args = vim.fn.input("Program args (space separated): ")

    local cmd = {
        "dlv", "debug", target,
        "--headless",
        "--listen=127.0.0.1:" .. port,
        "--accept-multiclient",
        "--continue",
        "--api-version=2",
    }

    if extra_args ~= "" then
        table.insert(cmd, "--")
        vim.list_extend(cmd, vim.split(extra_args, " "))
    end

    local log_path = vim.fn.stdpath("state") .. "/dlv-headless.log"
    vim.fn.writefile({}, log_path)

    local function append_log(_, data)
        if data then
            vim.fn.writefile(data, log_path, "a")
        end
    end

    -- detach = true puts dlv in its own process group so it survives
    -- Neovim quitting or crashing -- the target keeps running.
    dlv_headless_job = vim.fn.jobstart(cmd, {
        detach = true,
        on_stdout = append_log,
        on_stderr = append_log,
        on_exit = function()
            dlv_headless_job = nil
        end,
    })

    if dlv_headless_job <= 0 then
        vim.notify("failed to start dlv headless", vim.log.levels.ERROR)
        dlv_headless_job = nil
        return
    end

    vim.notify(string.format(
        "dlv headless listening on 127.0.0.1:%s (--accept-multiclient --continue)\n"
            .. "Connect with the 'Attach to headless dlv (remote)' config; detach with <leader>dD to leave it running.\n"
            .. "log: %s",
        port,
        log_path
    ))
end

local function dlv_headless_stop()
    if not dlv_headless_job then
        vim.notify("no dlv headless job tracked by this Neovim instance", vim.log.levels.WARN)
        return
    end

    vim.fn.jobstop(dlv_headless_job)
    dlv_headless_job = nil
end

vim.api.nvim_create_user_command("DlvHeadlessStart", dlv_headless_start, {
    desc = "Start a detached, multiclient headless dlv server",
})

vim.api.nvim_create_user_command("DlvHeadlessStop", dlv_headless_stop, {
    desc = "Stop the dlv headless server started by this Neovim instance (target dies with it)",
})


if dap_ok then
    vim.keymap.set("n", "<F5>", dap.continue, {
        silent = true,
        desc = "Debug: continue / start",
    })

    vim.keymap.set("n", "<F10>", dap.step_over, {
        silent = true,
        desc = "Debug: step over",
    })

    vim.keymap.set("n", "<F11>", dap.step_into, {
        silent = true,
        desc = "Debug: step into",
    })

    vim.keymap.set("n", "<F12>", dap.step_out, {
        silent = true,
        desc = "Debug: step out",
    })

    vim.keymap.set("n", "<leader>bb", dap.toggle_breakpoint, {
        silent = true,
        desc = "Debug: toggle breakpoint",
    })

    vim.keymap.set("n", "<leader>bc", function()
        dap.set_breakpoint(vim.fn.input("Condition: "))
    end, {
        silent = true,
        desc = "Debug: conditional breakpoint",
    })

    vim.keymap.set("n", "<leader>bl", function()
        dap.set_breakpoint(nil, nil, vim.fn.input("Log message: "))
    end, {
        silent = true,
        desc = "Debug: log point",
    })

    vim.keymap.set("n", "<leader>bx", dap.clear_breakpoints, {
        silent = true,
        desc = "Debug: clear all breakpoints",
    })

    vim.keymap.set("n", "<leader>dc", dap.run_to_cursor, {
        silent = true,
        desc = "Debug: run to cursor",
    })

    vim.keymap.set("n", "<leader>db", dap.step_back, {
        silent = true,
        desc = "Debug: step back",
    })

    vim.keymap.set("n", "<leader>dj", dap.down, {
        silent = true,
        desc = "Debug: frame down",
    })

    vim.keymap.set("n", "<leader>dk", dap.up, {
        silent = true,
        desc = "Debug: frame up",
    })

    vim.keymap.set("n", "<leader>dr", dap.repl.open, {
        silent = true,
        desc = "Debug: open REPL",
    })

    vim.keymap.set("n", "<leader>dl", dap.run_last, {
        silent = true,
        desc = "Debug: run last",
    })

    vim.keymap.set("n", "<leader>dq", dap.terminate, {
        silent = true,
        desc = "Debug: terminate (kills debuggee)",
    })

    -- For a headless multiclient dlv session: disconnect the DAP client
    -- without killing the debuggee, so a TCP server/goroutines keep
    -- running and can be reattached to later.
    vim.keymap.set("n", "<leader>dD", function()
        dap.disconnect({ terminateDebuggee = false })
    end, {
        silent = true,
        desc = "Debug: detach (leave process running)",
    })

    vim.keymap.set({ "n", "v" }, "<leader>dh", function()
        require("dap.ui.widgets").hover()
    end, {
        silent = true,
        desc = "Debug: hover value",
    })

    vim.keymap.set("n", "<leader>ds", function()
        local widgets = require("dap.ui.widgets")
        widgets.centered_float(widgets.scopes)
    end, {
        silent = true,
        desc = "Debug: show scopes",
    })

    if dapui_ok then
        local function float_element(name)
            return function()
                dapui.float_element(name, {
                    width = math.floor(vim.o.columns * 0.8),
                    height = math.floor(vim.o.lines * 0.8),
                    enter = true,
                })
            end
        end

        -- Prompts (via dressing.nvim's vim.ui.select) for which element to
        -- float when no name is given.
        vim.keymap.set("n", "<leader>du", float_element(nil), {
            silent = true,
            desc = "Debug: float UI element (pick)",
        })

        vim.keymap.set("n", "<leader>dfb", float_element("breakpoints"), {
            silent = true,
            desc = "Debug: float breakpoints",
        })

        vim.keymap.set("n", "<leader>dfw", float_element("watches"), {
            silent = true,
            desc = "Debug: float watches",
        })

        vim.keymap.set("n", "<leader>dfr", float_element("repl"), {
            silent = true,
            desc = "Debug: float REPL",
        })

        vim.keymap.set("n", "<leader>dfc", float_element("console"), {
            silent = true,
            desc = "Debug: float console",
        })

        vim.keymap.set("n", "<leader>dfs", float_element("stacks"), {
            silent = true,
            desc = "Debug: float stack frames",
        })

        vim.keymap.set({ "n", "v" }, "<leader>de", dapui.eval, {
            silent = true,
            desc = "Debug: eval expression",
        })
    end
end

if dap_go_ok then
    vim.keymap.set("n", "<leader>dt", dap_go.debug_test, {
        silent = true,
        desc = "Debug: nearest test",
    })

    vim.keymap.set("n", "<leader>dT", dap_go.debug_last_test, {
        silent = true,
        desc = "Debug: last test",
    })
end

-----------------------------------------------------------
-- Fuzzy finding (Telescope)
-----------------------------------------------------------

local telescope_ok, telescope = pcall(require, "telescope")

if telescope_ok then
    telescope.setup()

    local builtin = require("telescope.builtin")

    vim.keymap.set("n", "<leader>ff", builtin.find_files, {
        silent = true,
        desc = "Find files",
    })

    vim.keymap.set("n", "<leader>fg", builtin.live_grep, {
        silent = true,
        desc = "Live grep",
    })

    vim.keymap.set("n", "<leader>fb", builtin.buffers, {
        silent = true,
        desc = "Find buffers",
    })

    vim.keymap.set("n", "<leader>fr", builtin.lsp_references, {
        silent = true,
        desc = "Find references",
    })

    vim.keymap.set("n", "<leader>fs", builtin.lsp_document_symbols, {
        silent = true,
        desc = "Document symbols",
    })
end

-----------------------------------------------------------
-- Git signs
-----------------------------------------------------------

local gitsigns_ok, gitsigns = pcall(require, "gitsigns")

if gitsigns_ok then
    gitsigns.setup()
end

-----------------------------------------------------------
-- File browser
-----------------------------------------------------------

local tree_ok, nvim_tree = pcall(require, "nvim-tree")

if tree_ok then
    nvim_tree.setup({
        view = {
            width = 35,
        },

        renderer = {
            group_empty = true,
        },

        filters = {
            dotfiles = false,
        },
    })

    vim.keymap.set("n", "<leader>e", ":NvimTreeToggle<CR>", {
        silent = true,
        desc = "File browser",
    })

    vim.keymap.set("n", "<leader>o", ":NvimTreeFocus<CR>", {
        silent = true,
        desc = "Focus file browser",
    })
end

-----------------------------------------------------------
-- Which Key
-----------------------------------------------------------

local which_key_ok, which_key =
    pcall(require, "which-key")

if which_key_ok then
    which_key.setup()
end

-----------------------------------------------------------
-- Statusline
-----------------------------------------------------------

local lualine_ok, lualine = pcall(require, "lualine")

if lualine_ok then
    lualine.setup({
        options = {
            theme = "auto",
            component_separators = "|",
            section_separators = "",
        },
    })
else
    vim.opt.statusline = "%f %m %= %y"
end
