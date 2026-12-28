{
  pkgs,
  lib,
  config,
  ...
}:
{
  options = {
    git_helpers.enable = lib.mkEnableOption "Enable git nixvim plugins module";
  };

  config = lib.mkMerge [
    { git_helpers.enable = lib.mkDefault true; }
    (lib.mkIf config.git_helpers.enable {
      plugins = {
        coverage = {
          enable = true;
          lazyLoad = {
            enable = true;
            settings.cmd = [
              "Coverage"
              "CoverageLoad"
              "CoverageLoadLcov"
              "CoverageShow"
              "CoverageHide"
              "CoverageToggle"
              "CoverageClear"
              "CoverageSummary"
            ];
          };
          settings = {
            command = true;
            lang = {
              go = {
                coverage_file.__raw = "vim.fn.getcwd() .. '/coverage.out'";
              };
            };
          };
        };

        gitsigns = {
          enable = true;
          settings = {
            current_line_blame = true;
            current_line_blame_opts = {
              virt_text = true;
              virt_text_pos = "eol";
            };
            signcolumn = true;
            watch_gitdir = {
              follow_files = true;
            };
          };
        };

        fugitive.enable = true;

        git-conflict = {
          enable = true;
          settings = {
            default_commands = true;
            default_mappings = {
              both = "cb";
              next = "]x";
              none = "c0";
              ours = "co";
              prev = "[x";
              theirs = "ct";
            };
            disable_diagnostics = false;
            highlights = {
              current = "DiffText";
              incoming = "DiffAdd";
            };
            list_opener = "copen";
          };
        };
      };

      autoCmd = [
        {
          event = "FileType";
          pattern = "fugitive";
          callback.__raw = ''
            function()
              local buf = vim.api.nvim_get_current_buf()
              vim.keymap.set("n", "cg", ":Git commit -s<CR>", {
                buffer = buf,
                silent = true,
                desc = "Fugitive commit -s (signoff)",
              })
            end
          '';
        }
      ];

      keymaps = [
        {
          action = ":Git stash push<CR>";
          key = "<leader>lsp";
          options = {
            silent = true;
            noremap = true;
            desc = "Fugitive stash push";
          };
        }
        {
          action = ":Git stash pop<CR>";
          key = "<leader>lsP";
          options = {
            silent = true;
            noremap = true;
            desc = "Fugitive stash pop";
          };
        }
        {
          action = ":Git blame<CR>";
          key = "<leader>gb";
          options = {
            silent = true;
            noremap = true;
            desc = "Fugitive blame";
          };
        }
        {
          action = ":Git<CR>";
          key = "<leader>ldo";
          options = {
            silent = true;
            noremap = true;
            desc = "Fugitive status";
          };
        }
        {
          action = ":Gvdiffsplit HEAD~1<CR>";
          key = "<leader>ldh";
          options = {
            silent = true;
            noremap = true;
            desc = "Fugitive diff vs HEAD~1 (current file)";
          };
        }
        {
          action = "<C-w>c";
          key = "<leader>ldp";
          options = {
            silent = true;
            noremap = true;
            desc = "Close window";
          };
        }
      ];
    })
  ];
}
