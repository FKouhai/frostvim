{
  lib,
  config,
  ...
}:
{
  options = {
    ui2.enable = lib.mkEnableOption "Enable native ui2 nixvim plugin module (Neovim 0.12+, replaces noice.nvim)";
  };

  config = lib.mkMerge [
    { ui2.enable = lib.mkDefault true; }
    (lib.mkIf config.ui2.enable {
      extraConfigLuaPre = ''
        require('vim._core.ui2').enable({
          msg = {
            targets = { default = 'cmd', progress = 'msg' },
          },
        })
      '';

      opts.winborder = "rounded";
    })
  ];
}
