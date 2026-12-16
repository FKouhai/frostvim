{
  pkgs,
  config,
  lib,
  ...
}:
{
  options = {
    blink.enable = lib.mkEnableOption "Enable blink-cmp as completion engine (mutually exclusive with cmp)";
  };

  config = lib.mkMerge [
    { blink.enable = lib.mkDefault true; }
    (lib.mkIf config.blink.enable (
      lib.mkMerge [

        {
          # Loaded via blink's default snippet source (scans runtimepaths)
          extraPlugins = with pkgs.vimPlugins; [
            friendly-snippets
          ];

          plugins = {
            blink-cmp = {
              enable = true;
              lazyLoad.enable = false;
              settings = {
                appearance = {
                  # "mono" for Nerd Font Mono variants, "normal" for regular Nerd Font
                  nerd_font_variant = "mono";
                };

                completion = {
                  accept.auto_brackets.enabled = true;
                  documentation = {
                    auto_show = true;
                    auto_show_delay_ms = 200;
                  };
                  ghost_text.enabled = true;
                };

                keymap = {
                  preset = "enter";
                  # Tab/S-Tab cycle completions; also jump forward/backward inside snippets
                  "<Tab>" = [
                    "select_next"
                    "snippet_forward"
                    "fallback"
                  ];
                  "<S-Tab>" = [
                    "select_prev"
                    "snippet_backward"
                    "fallback"
                  ];
                };
                signature.enabled = true;

                # Native vim.snippet engine via blink's default preset;
                # friendly-snippets (incl. nix) load from the runtimepath
                snippets.preset = "default";

                sources = {
                  default = [
                    "lsp"
                    "path"
                    "snippets"
                    "buffer"
                    "spell"
                    "dictionary"
                  ];
                  providers = {
                    # blink-cmp-spell: vim's built-in spellcheck as a completion source
                    spell = {
                      module = "blink-cmp-spell";
                      name = "Spell";
                      score_offset = 20;
                      opts = { };
                    };
                    # blink-cmp-words: dictionary word completion
                    dictionary = {
                      name = "blink-cmp-words";
                      module = "blink-cmp-words.dictionary";
                      opts = {
                        dictionary_search_threshold = 3;
                        score_offset = 0;
                      };
                    };
                  };
                };
              };
            };

            # Compatibility shim so plugins that register nvim-cmp sources
            # are picked up by blink automatically
            blink-compat = {
              enable = true;
              settings.impersonate_nvim_cmp = true;
            };

            # Auto-pairs — highlights off, matchparen still works via neovim built-in
            blink-pairs = {
              enable = true;
              settings = {
                mappings.enabled = true;
                highlights.enabled = false;
              };
            };

            # Subtle indent guides — single muted column line, coloured scope underline
            blink-indent = {
              enable = true;
              settings = {
                static.highlights = [ "NonText" ];
                scope = {
                  highlights = [ "Comment" ];
                  underline.enable = true;
                };
              };
            };

            # Sources are configured above through blink-cmp's sources.providers
            blink-cmp-spell.enable = true;
            blink-cmp-words.enable = true;
          };
        }
      ]
    ))
  ];
}
