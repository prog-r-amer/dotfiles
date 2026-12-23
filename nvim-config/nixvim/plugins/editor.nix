{ pkgs, ... }:

let
  key = mode: key: action: desc: {
    inherit mode key action;
    options = { inherit desc; };
  };
  n = key "n";
  lua = body: { __raw = "function() ${body} end"; };
in
{
  plugins.telescope.enable = true;

  plugins.mini = {
    enable = true;
    modules = {
      move.mappings = {
        left = "<A-h>";
        right = "<A-l>";
        down = "<A-j>";
        up = "<A-k>";
      };
      surround.mappings = {
        add = "gma";
        delete = "gmd";
      };
      files = {
        options.use_as_default_explorer = true;
        mappings = {
          go_in = "<C-Right>";
          go_out = "<C-Left>";
          go_in_plus = "<CR>";
          close = "q";
        };
      };
    };
  };

  plugins.flash = {
    enable = true;
    settings.modes.char.highlight.groups.label = "FlashChar";
  };

  plugins.marks = {
    enable = true;
    settings = {
      default_mappings = false;
      mappings.delete_line = "dm";
    };
  };

  plugins.todo-comments = {
    enable = true;
    settings.comments_only = false;
  };

  plugins.toggleterm = {
    enable = true;
    settings = {
      direction = "float";
      shade_terminals = false;
      float_opts = {
        winblend = 0;
        border = "double";
      };
      on_open.__raw = ''
        function(term)
          local colors = {
            "#282828", "#ee5396", "#25be6a", "#08bdba", "#78a9ff", "#be95ff", "#33b1ff", "#dfdfe0",
            "#484848", "#f16da6", "#46c880", "#2dc7c4", "#8cb6ff", "#c8a5ff", "#52bdff", "#ffffff",
          }
          for i, color in ipairs(colors) do
            vim.g["terminal_color_" .. (i - 1)] = color
          end
          vim.api.nvim_set_option_value(
            "winhighlight",
            "Normal:CarbonTermNormal,NormalFloat:CarbonTermNormal,FloatBorder:CarbonTermBorder",
            { scope = "local", win = term.window }
          )
          vim.schedule(function()
            if vim.api.nvim_buf_is_valid(term.bufnr) then
              vim.cmd("startinsert!")
            end
          end)
        end
      '';
    };
  };

  highlightOverride = {
    CarbonTermNormal = {
      fg = "#f2f4f8";
      bg = "#161616";
    };
    CarbonTermBorder = {
      fg = "#7b7c7e";
      bg = "#161616";
    };
  };

  # keep those terminal colors when the colorscheme changes
  autoCmd = [
    {
      event = "ColorScheme";
      callback.__raw = ''
        function()
          vim.api.nvim_set_hl(0, "CarbonTermNormal", { fg = "#f2f4f8", bg = "#161616" })
          vim.api.nvim_set_hl(0, "CarbonTermBorder", { fg = "#7b7c7e", bg = "#161616" })
        end
      '';
    }
    {
      event = "User";
      pattern = "MiniFilesBufferCreate";
      callback.__raw = ''
        function(args)
          vim.keymap.set("n", "<C-CR>", function()
            local fs_entry = MiniFiles.get_fs_entry()
            if fs_entry == nil or fs_entry.fs_type ~= "file" then
              return
            end

            local mf_win = vim.api.nvim_get_current_win()
            local new_target_win = vim.api.nvim_win_call(MiniFiles.get_explorer_state().target_window, function()
              vim.cmd("vsplit")
              return vim.api.nvim_get_current_win()
            end)

            -- refocus mini.files so go_in() knows which file is under the cursor
            vim.api.nvim_set_current_win(mf_win)
            MiniFiles.set_target_window(new_target_win)
            MiniFiles.go_in({ close_on_file = true })
          end, { buffer = args.data.buf_id, desc = "Open file in vertical split" })
        end
      '';
    }
  ];

  keymaps = [
    (n "<leader>e" (lua ''
      if MiniFiles.get_explorer_state() ~= nil then
        MiniFiles.close()
      end
      local file = vim.api.nvim_buf_get_name(0)
      -- empty buffer: fall back to the CWD
      local dir = file == "" and vim.uv.cwd() or vim.fn.fnamemodify(file, ":p:h")
      MiniFiles.open(dir, false)
    '') "File explorer")

    (n "<leader><space>" (lua ''require("telescope.builtin").find_files({ hidden = true })'') "Find files")
    (n "<leader>f" (lua ''
      require("telescope.builtin").lsp_document_symbols({ symbols = { "Function", "Method", "Constructor" } })
    '') "Find functions in file")
    (n "<leader>mm" { __raw = "(function() ${builtins.readFile ../lua/marks-picker.lua} end)()"; } "Global Alpha Marks")
    (n "<leader>s" (lua ''require("telescope.builtin").live_grep()'') "Grep in files")

    (n "s" (lua ''require("flash").jump({ highlight = { backdrop = true } })'') "Toggle Flash Search")
    (n "S" (lua ''require("flash").treesitter()'') "Toggle Flash Search")

    (n "<C-t>" "<cmd>ToggleTerm<CR>" "Toggle terminal")
    (key "t" "<C-t>" "<C-\\><C-n><cmd>ToggleTerm<CR>" "Toggle terminal")
  ];

  # no nixvim module for this one
  extraPlugins = [ pkgs.vimPlugins.nvim-metals ];

  extraConfigLua = ''
    vim.api.nvim_create_autocmd("FileType", {
      pattern = { "scala", "sbt" },
      group = vim.api.nvim_create_augroup("nvim-metals", { clear = true }),
      callback = function()
        require("metals").initialize_or_attach(require("metals").bare_config())
      end,
    })
  '';
}
