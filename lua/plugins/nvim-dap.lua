return {
  {
    "mfussenegger/nvim-dap",
    lazy = true,
    ft = { "rust", "c", "cpp", "zig" },
    cmd = { "DapUiNext", "DapUiFloat", "DapRepl" },
    keys = {
      { "<F5>",  function() require("dap").continue() end, desc = "DAP Continue" },
      { "<F10>", function() require("dap").step_over() end, desc = "DAP Step Over" },
      { "<F11>", function() require("dap").step_into() end, desc = "DAP Step Into" },
      { "<F12>", function() require("dap").step_out() end, desc = "DAP Step Out" },
      { "<leader>db", function() require("dap").toggle_breakpoint() end, desc = "DAP Breakpoint" },
      { 
        "<leader>dt", 
        function() 
          require("dap").terminate() 
          require("dapui").close()
          -- Fecha janelas de assembly ou terminais de debug que sobraram
          for _, win in ipairs(vim.api.nvim_list_wins()) do
            local buf = vim.api.nvim_win_get_buf(win)
            if vim.bo[buf].buftype == "terminal" or vim.bo[buf].filetype == "dap-float" then
              vim.api.nvim_win_close(win, true)
            end
          end
        end, 
        desc = "DAP Terminate (Stop Everything)" 
      },
      { "<leader>du", function() require("dapui").toggle() end, desc = "DAP UI: Toggle" },
      { "<leader>dw", "<cmd>DapUiNext<cr>", desc = "DAP UI: Alternar entre janelas/tabs do debug" },
      { "<leader>df", function() require("dapui").float_element() end, desc = "DAP UI: Selecionar tab do debug" },
      { "<leader>dr", function() require("dap").repl.toggle() end, desc = "DAP UI: Alternar REPL" },
    },
    dependencies = {
      { "rcarriga/nvim-dap-ui", opts = {} },
      { "nvim-neotest/nvim-nio" },
      { "jay-babu/mason-nvim-dap.nvim" },
    },
    config = function()
      local dap = require("dap")
      local dapui = require("dapui")

      require("mason-nvim-dap").setup({
        automatic_setup = true,
        ensure_installed = {
          "codelldb",
        },
        handlers = {
          function(config)
            -- Mantenha o setup padrão do mason-nvim-dap
            require('mason-nvim-dap').default_setup(config)
          end,
        },
      })

      -- Configuração específica para C e C++ usando codelldb
      dap.configurations.c = {
        {
          name = "Launch file",
          type = "codelldb",
          request = "launch",
          program = function()
            local path = vim.fn.input('Path to executable: ', vim.fn.getcwd() .. '/', 'file')
            if not path or path == "" then
              return dap.ABORT
            end
            return path
          end,
          cwd = '${workspaceFolder}',
          stopOnEntry = false,
        },
      }
      dap.configurations.cpp = dap.configurations.c

      -- Função auxiliar para achar executável do Zig em zig-out/bin
      local function get_zig_executable()
        local cwd = vim.fn.getcwd()
        local bin_dir = cwd .. "/zig-out/bin"
        if vim.fn.isdirectory(bin_dir) == 1 then
          local files = vim.fn.readdir(bin_dir)
          for _, file in ipairs(files) do
            local full_path = bin_dir .. "/" .. file
            if vim.fn.executable(full_path) == 1 then
              return full_path
            end
          end
        end
        return nil
      end

      -- Configuração específica para Zig usando codelldb
      dap.configurations.zig = {
        {
          name = "Debug current file (zig build-exe)",
          type = "codelldb",
          request = "launch",
          program = function()
            local file = vim.fn.expand("%:p")
            local output = vim.fn.expand("%:p:r")
            vim.notify("Compilando " .. vim.fn.expand("%:t") .. " com símbolos de debug...", vim.log.levels.INFO)
            local out = vim.fn.system(string.format("zig build-exe -O Debug '%s' -femit-bin='%s'", file, output))
            if vim.v.shell_error ~= 0 then
              vim.notify("Erro na compilação do Zig:\n" .. out, vim.log.levels.ERROR)
              return dap.ABORT
            end
            return output
          end,
          cwd = "${workspaceFolder}",
          stopOnEntry = false,
        },
        {
          name = "Build & Debug project (zig build)",
          type = "codelldb",
          request = "launch",
          program = function()
            vim.notify("Executando 'zig build'...", vim.log.levels.INFO)
            local out = vim.fn.system("zig build")
            if vim.v.shell_error ~= 0 then
              vim.notify("Erro na compilação ('zig build'):\n" .. out, vim.log.levels.ERROR)
              return dap.ABORT
            end
            local default = get_zig_executable() or (vim.fn.getcwd() .. "/")
            local path = vim.fn.input("Path to executable: ", default, "file")
            if not path or path == "" then
              return dap.ABORT
            end
            return path
          end,
          cwd = "${workspaceFolder}",
          stopOnEntry = false,
        },
        {
          name = "Launch executable (manual / zig-out)",
          type = "codelldb",
          request = "launch",
          program = function()
            local default = get_zig_executable() or (vim.fn.getcwd() .. "/")
            local path = vim.fn.input("Path to executable: ", default, "file")
            if not path or path == "" then
              return dap.ABORT
            end
            return path
          end,
          cwd = "${workspaceFolder}",
          stopOnEntry = false,
        },
      }

      dapui.setup()

      -- Função para alternar/circular entre as janelas e abas do DAP-UI e Terminal
      local function cycle_dap_windows()
        local current_win = vim.api.nvim_get_current_win()
        local dap_wins = {}
        for _, win in ipairs(vim.api.nvim_list_wins()) do
          local buf = vim.api.nvim_win_get_buf(win)
          local ft = vim.bo[buf].filetype
          local bt = vim.bo[buf].buftype
          if ft:match("^dap") or ft:match("^dapui") or bt == "terminal" then
            table.insert(dap_wins, win)
          end
        end
        if #dap_wins == 0 then
          vim.notify("Nenhuma janela de debug aberta", vim.log.levels.INFO)
          return
        end
        for i, win in ipairs(dap_wins) do
          if win == current_win then
            local next_win = dap_wins[(i % #dap_wins) + 1]
            vim.api.nvim_set_current_win(next_win)
            return
          end
        end
        vim.api.nvim_set_current_win(dap_wins[1])
      end

      vim.api.nvim_create_user_command("DapUiNext", cycle_dap_windows, { desc = "Alternar entre as janelas/tabs do debug" })
      vim.api.nvim_create_user_command("DapUiFloat", function() dapui.float_element() end, { desc = "Selecionar aba do debug (Scopes, Stacks, Repl, etc)" })
      vim.api.nvim_create_user_command("DapRepl", function() dap.repl.toggle() end, { desc = "Alternar terminal REPL do debug" })

      -- Abre e fecha a UI automaticamente
      dap.listeners.before.attach.dapui_config = function()
        dapui.open()
      end
      dap.listeners.before.launch.dapui_config = function()
        dapui.open()
      end
      dap.listeners.before.event_terminated.dapui_config = function()
        dapui.close()
      end
      dap.listeners.before.event_exited.dapui_config = function()
        dapui.close()
      end
    end,
  },
}
