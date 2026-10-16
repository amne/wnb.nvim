-- debug.lua
--
-- Shows how to use the DAP plugin to debug your code.
--
-- Primarily focused on configuring the debugger for Go, but can
-- be extended to other languages as well. That's why it's called
-- kickstart.nvim and not kitchen-sink.nvim ;)

return {
  -- NOTE: Yes, you can install new plugins here!
  'mfussenegger/nvim-dap',
  -- NOTE: And you can specify dependencies as well
  dependencies = {
    -- Creates a beautiful debugger UI
    'rcarriga/nvim-dap-ui',

    -- Installs the debug adapters for you
    'williamboman/mason.nvim',
    'jay-babu/mason-nvim-dap.nvim',

    -- Add your own debuggers here
    'leoluz/nvim-dap-go',
  },
  config = function()
    local dap = require 'dap'
    local dapui = require 'dapui'

    require('mason-nvim-dap').setup {
      -- Makes a best effort to setup the various debuggers with
      -- reasonable debug configurations
      automatic_setup = true,

      -- You can provide additional configuration to the handlers,
      -- see mason-nvim-dap README for more information
      handlers = {
        function(config)
          require('mason-nvim-dap').default_setup(config)
        end,
        python = function() end, -- configured manually below
        js = function() end, -- configured manually below
        php = function(config)
          config.configurations = {
            {
              type = 'php',
              request = 'launch',
              name = "Listen for XDebug",
              port = 9003,
              log = true,
--              pathMappings = {
--                ['/var/www/html/'] = vim.fn.getcwd() .. '/',
--              },
              hostname = '0.0.0.0',
              serverSourceRoot = '/var/www/html/',
              localSourceRoot = vim.fn.getcwd() .. '/',
            }
          }

          config.adapters = {
              type = 'executable',
              command = 'node',
              args = { vim.fn.stdpath('data') .. '/mason/packages/php-debug-adapter/extension/out/phpDebug.js' },
              -- you probabily want the exepath approach. I just cloned the vs extension and rebuilt it using node 16 while debugging
              -- a DAP issue and left it like this
              -- command = vim.fn.exepath('php-debug-adapter'),
          }

          require('mason-nvim-dap').default_setup(config) -- don't forget this!
        end,
      },

      -- Install debuggers needed by this configuration.
      ensure_installed = {
        'delve',
        'php-debug-adapter',
        'debugpy',
        'js-debug-adapter',
      },
    }

    -- Basic debugging keymaps, feel free to change to your liking!
    vim.keymap.set('n', '<F5>', dap.continue, { desc = 'Debug: Start/Continue' })
    vim.keymap.set('n', '<F1>', dap.step_into, { desc = 'Debug: Step Into' })
    vim.keymap.set('n', '<F2>', dap.step_over, { desc = 'Debug: Step Over' })
    vim.keymap.set('n', '<F3>', dap.step_out, { desc = 'Debug: Step Out' })
    -- F10 added after debugging DAP issue with xdebug and testing if I also had session closing issue
    vim.keymap.set("n", '<F10>',
                        "<cmd>lua require'dap'.disconnect({ terminateDebuggee = true })<CR><cmd>lua require'dap'.close()<CR>",
                        {})
    vim.keymap.set('n', '<leader>b', dap.toggle_breakpoint, { desc = 'Debug: Toggle Breakpoint' })
    vim.keymap.set('n', '<leader>B', function()
      dap.set_breakpoint(vim.fn.input 'Breakpoint condition: ')
    end, { desc = 'Debug: Set Breakpoint' })

    -- Dap UI setup
    -- For more information, see |:help nvim-dap-ui|
    dapui.setup {
      -- Set icons to characters that are more likely to work in every terminal.
      --    Feel free to remove or use ones that you like more! :)
      --    Don't feel like these are good choices.
      icons = { expanded = '▾', collapsed = '▸', current_frame = '*' },
      controls = {
        icons = {
          pause = '⏸',
          play = '▶',
          step_into = '⏎',
          step_over = '⏭',
          step_out = '⏮',
          step_back = 'b',
          run_last = '▶▶',
          terminate = '⏹',
          disconnect = '⏏',
        },
      },
    }

    -- Toggle to see last session result. Without this, you can't see session output in case of unhandled exception.
    vim.keymap.set('n', '<F7>', dapui.toggle, { desc = 'Debug: See last session result.' })

    dap.listeners.after.event_initialized['dapui_config'] = dapui.open
    dap.listeners.before.event_terminated['dapui_config'] = dapui.close
    dap.listeners.before.event_exited['dapui_config'] = dapui.close

    -- Install golang specific config
    require('dap-go').setup()

    -- Python (debugpy). Adapter installed by Mason as `debugpy`.
    dap.adapters.python = {
      type = 'executable',
      command = vim.fn.stdpath 'data' .. '/mason/bin/debugpy-adapter',
    }
    dap.configurations.python = {
      {
        type = 'python',
        request = 'launch',
        name = 'Python: Launch current file',
        program = '${file}',
        cwd = '${workspaceFolder}',
        console = 'integratedTerminal',
      },
      {
        type = 'python',
        request = 'launch',
        name = 'Python: Launch current file with arguments',
        program = '${file}',
        cwd = '${workspaceFolder}',
        console = 'integratedTerminal',
        args = function()
          return vim.split(vim.fn.input 'Args: ', ' ')
        end,
      },
      {
        type = 'python',
        request = 'attach',
        name = 'Python: Attach to process (pick)',
        processId = require('dap.utils').pick_process,
        cwd = '${workspaceFolder}',
      },
      {
        type = 'python',
        request = 'attach',
        name = 'Python: Attach to host:port (debugpy.listen)',
        connect = { host = '127.0.0.1', port = 5678 },
        pathMappings = { { localRoot = '${workspaceFolder}', remoteRoot = '${workspaceFolder}' } },
      },
    }

    -- JavaScript / TypeScript (js-debug). Adapter installed by Mason as `js-debug-adapter`.
    local js_debug = vim.fn.stdpath 'data' .. '/mason/bin/js-debug-adapter'
    dap.adapters['pwa-node'] = {
      type = 'server',
      host = 'localhost',
      port = '${port}',
      executable = {
        command = js_debug,
        args = { '${port}' },
      },
    }
    local js_configurations = {
      {
        type = 'pwa-node',
        request = 'launch',
        name = 'Node: Launch current file',
        program = '${file}',
        cwd = '${workspaceFolder}',
        sourceMaps = true,
        console = 'integratedTerminal',
      },
      {
        type = 'pwa-node',
        request = 'launch',
        name = 'Node: Launch current file with arguments',
        program = '${file}',
        cwd = '${workspaceFolder}',
        sourceMaps = true,
        console = 'integratedTerminal',
        args = function()
          return vim.split(vim.fn.input 'Args: ', ' ')
        end,
      },
      {
        type = 'pwa-node',
        request = 'attach',
        name = 'Node: Attach to process (pick)',
        processId = require('dap.utils').pick_process,
        cwd = '${workspaceFolder}',
        sourceMaps = true,
        skipFiles = { '<node_internals>/**' },
      },
      {
        type = 'pwa-node',
        request = 'attach',
        name = 'Node: Attach to port 9229 (--inspect)',
        address = '127.0.0.1',
        port = 9229,
        cwd = '${workspaceFolder}',
        sourceMaps = true,
        restart = true,
        skipFiles = { '<node_internals>/**' },
      },
    }
    for _, ft in ipairs { 'javascript', 'javascriptreact', 'typescript', 'typescriptreact' } do
      dap.configurations[ft] = js_configurations
    end


  end,
}
