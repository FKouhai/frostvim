{
  pkgs,
  lib,
  config,
  ...
}:
{
  options = {
    clipboard-image.enable = lib.mkEnableOption "Enable clipboard-image nixvim plugin module";
  };

  config = lib.mkMerge [
    { clipboard-image.enable = lib.mkDefault true; }
    (lib.mkIf config.clipboard-image.enable {
      plugins.clipboard-image = {
        enable = true;
        clipboardPackage = if pkgs.stdenv.hostPlatform.isLinux then pkgs.wl-clipboard else pkgs.pngpaste;
        settings = {
          img_dir.__raw = "vim.fn.expand('~/vaults/personal/assets/imgs')";
          affix = "![]({img_path})";
        };
      };

      keymaps = [
        {
          action = ":PasteImg<CR>";
          key = "<leader>pi";
          options = {
            silent = true;
            noremap = true;
            desc = "Paste image from clipboard";
          };
        }
      ];
    })
  ];
}
