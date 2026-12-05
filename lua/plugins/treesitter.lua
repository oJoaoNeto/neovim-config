return {
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    lazy = false,
    build = ":TSUpdate",
    config = function()
      local ts = require("nvim-treesitter")

      ts.setup({
        install_dir = vim.fn.stdpath("data") .. "/site",
      })

      -- Instala os parsers desejados
      ts.install({
        "zig",
        "lua",
        "vim",
        "vimdoc",
        "c",
        "markdown",
        "markdown_inline",
        "java",
        "cpp",
        "python",
        "javascript",
        "typescript",
        "html",
        "css",
        "json",
        "toml",
        "bash",
        "rust",
      })

      -- Habilita syntax highlighting nativo do Neovim 0.12+ para filetypes suportados
      vim.api.nvim_create_autocmd("FileType", {
        desc = "Inicia treesitter highlighting e indentação nativos",
        callback = function(args)
          local lang = vim.treesitter.language.get_lang(vim.bo[args.buf].filetype)
          if lang and pcall(vim.treesitter.start, args.buf, lang) then
            vim.bo[args.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
          end
        end,
      })

      -- Seleção incremental nativa do Neovim (substituindo o módulo descontinuado)
      vim.keymap.set("n", "<C-space>", "van", { remap = true, desc = "TS: Iniciar seleção incremental" })
      vim.keymap.set("x", "<C-space>", "an", { remap = true, desc = "TS: Incrementar nó" })
      vim.keymap.set("x", "<bs>", "in", { remap = true, desc = "TS: Decrementar nó" })
    end,
  },
}

