return {
    "rcarriga/nvim-dap-ui",
    dependencies = {
        "mfussenegger/nvim-dap",
        "nvim-neotest/nvim-nio",
        "theHamsta/nvim-dap-virtual-text",
        "jay-babu/mason-nvim-dap.nvim",
    },
    keys = {
        { "<leader>db", function() require("dap").toggle_breakpoint() end },
        { "<leader>dB", function() require("dap").toggle_breakpoint(vim.fn.input('Breakpoint condition: ')) end },
        { "<leader>dc", function() require("dap").continue() end },
        { "<leader>du", function() require("dapui").toggle() end, desc = "DAP UI Toggle" },
        { "<leader>dt", function() require("dap").terminate() end, desc = "Terminate" },
        { "<leader>dC", function() require("dap").run_to_cursor() end, desc = "Run to Cursor" },
        { "<leader>di", function() require("dap").step_into() end, desc = "Step Into" },

  -- { "<leader>dg", function() require("dap").goto_() end, desc = "Go to Line (No Execute)" },
  --   { "<leader>di", function() require("dap").step_into() end, desc = "Step Into" },
  --   { "<leader>dj", function() require("dap").down() end, desc = "Down" },
  --   { "<leader>dk", function() require("dap").up() end, desc = "Up" },
  --   { "<leader>dl", function() require("dap").run_last() end, desc = "Run Last" },
  --   { "<leader>do", function() require("dap").step_out() end, desc = "Step Out" },
  --   { "<leader>dO", function() require("dap").step_over() end, desc = "Step Over" },
  --   { "<leader>dP", function() require("dap").pause() end, desc = "Pause" },
  --   { "<leader>dr", function() require("dap").repl.toggle() end, desc = "Toggle REPL" },
  --   { "<leader>ds", function() require("dap").session() end, desc = "Session" },
    },
    config = function()
        local dap = require("dap")
        local dapui = require("dapui")
        require("mason-nvim-dap").setup({
            ensure_installed = { "php" },
            automatic_installation = true,
        })

        local mason = vim.fn.stdpath("data") .. "/mason/packages"

        local php_debug = mason .. "/php-debug-adapter/extension/out/phpDebug.js"
        local codelldb = mason .. "/codelldb/extension/adapter/codelldb"

        dap.adapters.php = {
            type = "executable",
            command = "node",
            args = { php_debug },
        }

        dap.configurations.php = {
            {
                name = "Listen for Xdebug",
                type = "php",
                request = "launch",
                port = 9003,
                stopOnEntry = false,
                pathMappings = {
                    ['/var/www/app'] = "${workspaceFolder}",
                }
            },
        }
        dap.adapters.codelldb = {
            type = "server",
            port = "${port}",
            executable = {
                command = codelldb,
                args = { "--port", "${port}" },
            },
        }

        dap.configurations.rust = {
            {
                name = "Launch executable",
                type = "codelldb",
                request = "launch",

                program = function()
                    return vim.fn.input(
                        "Executable: ",
                        vim.fn.getcwd() .. "/target/debug/",
                        "file"
                    )
                end,

                cwd = function()
                    return vim.fn.input(
                        "CWD: ",
                        vim.fn.getcwd() .. "/target/debug/",
                        "file"
                    )
                end,
                stopOnEntry = false,
                args = function()
                    local input = vim.fn.input("Arguments: ")
                    return vim.split(input, " +")
                end,
                runInTerminal = false,
            },
        }

        dapui.setup(opts)
        dap.listeners.after.event_initialized["dapui_config"] = function()
            dapui.open({})
        end
        dap.listeners.before.event_terminated["dapui_config"] = function()
            dapui.close({})
        end
        dap.listeners.before.event_exited["dapui_config"] = function()
            dapui.close({})
        end


        -- load mason-nvim-dap here, after all adapters have been setup
        -- if LazyVim.has("mason-nvim-dap.nvim") then
        --     require("mason-nvim-dap").setup(LazyVim.opts("mason-nvim-dap.nvim"))
        -- end

        vim.api.nvim_set_hl(0, "DapStoppedLine", { default = true, link = "Visual" })

        -- for name, sign in pairs(LazyVim.config.icons.dap) do
        --     sign = type(sign) == "table" and sign or { sign }
        --     vim.fn.sign_define(
        --         "Dap" .. name,
        --         { text = sign[1], texthl = sign[2] or "DiagnosticInfo", linehl = sign[3], numhl = sign[3] }
        --     )
        -- end

        -- setup dap config by VsCode launch.json file
        local vscode = require("dap.ext.vscode")
        local json = require("plenary.json")
        vscode.json_decode = function(str)
            return vim.json.decode(json.json_strip_comments(str))
        end
    end,
}
