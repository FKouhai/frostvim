{
  lib,
  config,
  pkgs,
  ...
}:
{
  options = {
    lsp.enable = lib.mkEnableOption "Enable lsp nixvim plugins module";
  };
  config = lib.mkMerge [
    { lsp.enable = lib.mkDefault true; }
    (lib.mkIf config.lsp.enable {
      # Native format-on-save (replaces lsp-format.nvim); commenting is native gc/gcc
      extraConfigLua = ''
        vim.api.nvim_create_autocmd("BufWritePre", {
          pattern = "*",
          callback = function()
            vim.lsp.buf.format({
              timeout_ms = 2000,
              filter = function(client)
                return vim.tbl_contains({ "jdtls", "gopls", "nixd", "rust_analyzer" }, client.name)
              end,
            })
          end,
        })
      '';

      plugins = {
        lsp = {
          enable = true;
          inlayHints = true;
          keymaps = {
            silent = true;
            diagnostic = {
              # Navigate in diagnostics
              "<leader>k" = "goto_prev";
              "<leader>j" = "goto_next";
            };
            lspBuf = {
              gd = "definition";
              gD = "references";
              gt = "type_definition";
              gi = "implementation";
              K = "hover";
              grn = "rename";
            };
          };
          servers = {
            gopls = {
              enable = true;
              settings.formatting.command = "gofmt";
            };
            lua_ls.enable = true;
            gleam.enable = true;
            pyrefly.enable = true;
            marksman.enable = false;
            markdown_oxide = {
              enable = true;
              filetypes = [
                "markdown"
                "md"
              ];
            };
            tflint.enable = true;
            astro.enable = true;
            nixd = {
              enable = true;
              settings = {
                formatting.command = [ "nixfmt" ];
              };
            };
            jdtls = {
              enable = true;
              settings.formatting.url = "https://raw.githubusercontent.com/google/styleguide/gh-pages/eclipse-java-google-style.xml";
            };
            statix.enable = true;
            ts_ls.enable = true;
            elixirls = {
              enable = true;
            };
            rust_analyzer = {
              enable = true;
              installRustc = false;
              installCargo = false;
              settings = {
                formatting.command = "cargo fmt";
                procMacro = {
                  enable = true;
                }; # to avoid having issues with the proc-macro-srv you need to add rustPlatform.rustLibSrc to your system/shell packages

              };
            };
            terraform_lsp.enable = true;
          };
        };
      };
    })
  ];
}
