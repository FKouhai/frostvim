{
  pkgs,
  lib,
  config,
  ...
}:
{
  options = {
    lualine.enable = lib.mkEnableOption "Enable lualine nixvim plugin module";
  };

  config = lib.mkMerge [
    { lualine.enable = lib.mkDefault true; }
    (lib.mkIf config.lualine.enable {
      plugins.lualine = {
        enable = true;
        settings = {
          extensions = [ "fzf" ];
          options = {
            theme = lib.mkDefault (if config.colorschemes.kanagawa.enable then "kanagawa" else "auto");
          };
          globalstatus = true;

          # +-------------------------------------------------+
          # | A | B | C                             X | Y | Z |
          # +-------------------------------------------------+
          sections = {
            lualine_a = [ "mode" ];
            lualine_b = [ "branch" ];
            lualine_c = [
              "filename"
              "diff"
            ];
            lualine_x = [
              {
                __raw = "function() return vim.ui.progress_status() end";
              }
              "diagnostics"
              # Show active language server
              {
                __raw = ''
                  function()
                      local msg = ""
                      local buf_ft = vim.bo.filetype
                      local clients = vim.lsp.get_clients({ bufnr = 0 })
                      if next(clients) == nil then
                          return msg
                      end
                      for _, client in ipairs(clients) do
                          local filetypes = client.config.filetypes
                          if filetypes and vim.fn.index(filetypes, buf_ft) ~= -1 then
                              return client.name
                          end
                      end
                      return msg
                  end
                '';
                color = {
                  fg = "#ffffff";
                };
              }

              # Add macro recording status to lualine_x section
              {
                __raw = ''
                  function()
                      local recording_register = vim.fn.reg_recording()
                      if recording_register == "" then
                          return ""
                      else
                          return "Recording @" .. recording_register
                      end
                  end
                '';
                color = {
                  fg = "#ff0000"; # Red color to make it noticeable
                };
              }
              "encoding"
              "fileformat"
              "filetype"
            ];
          };
        };
      };
    })
  ];
}
