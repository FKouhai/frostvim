{
  lib,
  config,
  ...
}:
{
  options = {
    sitter.enable = lib.mkEnableOption "Enable sitter nixvim plugin module";
  };

  config = lib.mkMerge [
    { sitter.enable = lib.mkDefault true; }
    (lib.mkIf config.sitter.enable {
      plugins = {
        treesitter = {
          enable = true;
          nixvimInjections = true;
          folding.enable = false;
          settings = {
            indent.enable = true;
            highlight.enable = true;
            auto_install = false;
            ensure_installed = "all";
          };
        };
        treesitter-refactor = {
          enable = false;
          settings = {
            highlight_definitions = {
              enable = true;
              clear_on_cursor_move = false;
            };
          };
        };
        hmts.enable = false;
      };
    })
  ];
}
