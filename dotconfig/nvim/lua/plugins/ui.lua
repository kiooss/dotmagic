return {
  -- floating winbar
  {
    "b0o/incline.nvim",
    event = "BufReadPre",
    config = function()
      local colors = require("tokyonight.colors").setup()
      require("incline").setup({
        highlight = {
          groups = {
            InclineNormal = { guibg = "#FC56B1", guifg = colors.black },
            InclineNormalNC = { guifg = "#FC56B1", guibg = colors.black },
          },
        },
        window = { margin = { vertical = 0, horizontal = 1 } },
        render = function(props)
          local filename = vim.fn.fnamemodify(vim.api.nvim_buf_get_name(props.buf), ":t")
          local icon, color = require("nvim-web-devicons").get_icon_color(filename)
          return { { icon, guifg = color }, { " " }, { filename } }
        end,
      })
    end,
  },

  -- dashboard
  -- { "goolord/alpha-nvim", enabled = true },

  -- bufferline
  {
    "akinsho/bufferline.nvim",
    opts = {
      options = {
        indicator = {
          style = "underline",
        },
        -- always_show_bufferline = true,
        modified_icon = "",
        numbers = function(opts)
          return string.format("%s", opts.raise(opts.ordinal))
        end,
        show_close_icon = false,
        show_buffer_close_icons = false,
        separator_style = { "", "" },
        -- separator_style = "thin",
        -- separator_style = "slant" | "slope" | "thick" | "thin" | { 'any', 'any' },
        offsets = {
          {
            filetype = "NvimTree",
            highlight = "Directory",
            text = " File Explorer",
            text_align = "left",
          },
        },
      },
    },
  },

  -- noicer ui
  {
    "folke/noice.nvim",
    lazy = false,
    opts = {
      presets = {
        bottom_search = false,
        command_palette = false,
        long_message_to_split = true,
        inc_rename = true,
      },
    },
  },

  -- markdown: hide editing aids only while rendered (insert mode / <leader>um raw view keeps them).
  -- tables are padded to the full window width, so the eol listchar overflowed every row into a
  -- phantom "↪ ↲" screen line.
  {
    "MeanderingProgrammer/render-markdown.nvim",
    opts = {
      win_options = {
        list = { default = true, rendered = false },
        -- "" = fall back to the global ↪; NONE = no showbreak for this window
        showbreak = { default = "", rendered = "NONE" },
        -- wrapped list items hang under their text instead of restarting at column 0
        breakindent = { default = false, rendered = true },
        breakindentopt = { default = "", rendered = "list:-1" },
      },
    },
  },

  {
    "nvim-mini/mini.hipatterns",
    opts = function(_, opts)
      vim.list_extend(opts.tailwind.ft, {
        "eruby",
      })
      -- hex colors are already painted by nvim-colorizer (which also does rgb()/hsl());
      -- keep hipatterns for tailwind classes only
      opts.highlighters.hex_color = nil
    end,
  },
}
