return {
  -- Navigation
  {
    "andymass/vim-matchup",
    init = function()
      -- vim-matchup expects Vim's matchparen augroup; Nvim 0.13 ships matchparen in Lua
      vim.g.loaded_matchparen = 1
      vim.api.nvim_create_augroup("matchparen", { clear = true })
    end,
  },
  "justinmk/vim-dirvish",
  { "folke/trouble.nvim", config = true },
  { "smoka7/hop.nvim",
    config = function()
    require'hop'.setup { keys = 'etovxqpdygfblzhckisuran' }
  end
},

  -- Interface
  "nvim-tree/nvim-web-devicons",

  -- LSP config defaults (cmd, filetypes)
  "neovim/nvim-lspconfig",
  }
