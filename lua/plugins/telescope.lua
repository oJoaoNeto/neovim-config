return {
  'nvim-telescope/telescope.nvim',
  branch = 'master',
  dependencies = { 'nvim-lua/plenary.nvim' },
  keys = {
    { '<leader>ff',
      function()
        require('telescope.builtin').find_files()
      end,
      desc = 'Telescope find files'
    },
    { '<leader>fg',
      function()
        require('telescope.builtin').live_grep()
      end,
      desc = 'Telescope live grep'
    },
    { '<leader>fb',
      function()
        require('telescope.builtin').buffers()
      end,
      desc = 'Telescope buffers'
    },
    { '<leader>fh',
      function()
        require('telescope.builtin').help_tags()
      end,
      desc = 'Telescope help tags'
    },
    { '<leader>fc',
      function()
        require('telescope.builtin').current_buffer_fuzzy_find()
      end,
      desc = 'Telescope current buffer fuzzy find'
    },
    { '<leader>fk',
      function()
        require('telescope.builtin').keymaps()
      end,
      desc = 'Telescope keymaps'
    },
    { '<leader>fm',
      function()
        require('telescope.builtin').commands()
      end,
      desc = 'Telescope commands'
    },
  },

  config = function()
    require('telescope').setup({
      defaults = {
        mappings = {
          i = {
            ["<C-j>"] = "move_selection_next",
            ["<C-k>"] = "move_selection_previous",
          }
        }
      }
    })
  end
}
