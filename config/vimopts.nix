{
  lib,
  pkgs,
  ...
}:
{
  # Native yank highlight (0.13 vim.hl.hl_op replaces deprecated on_yank)
  extraConfigLua = ''
    vim.api.nvim_create_autocmd("TextYankPost", {
      callback = function()
        vim.hl.hl_op()
      end,
    })
  '';

  globals = {
    # Disable useless providers
    loaded_ruby_provider = 0; # Ruby
    loaded_perl_provider = 0; # Perl
    loaded_python_provider = 0; # Python 2
  };

  clipboard = {
    # Use system clipboard
    register = "unnamedplus";

    providers = {
      wl-copy.enable = lib.mkIf pkgs.stdenv.hostPlatform.isLinux true;
      xclip.enable = lib.mkIf pkgs.stdenv.hostPlatform.isLinux true;
      xsel.enable = lib.mkIf pkgs.stdenv.hostPlatform.isLinux true;
    };
  };

  opts = {
    updatetime = 100; # Faster completion
    # Line numbers
    relativenumber = true; # Relative line numbers
    number = true; # Display the absolute line number of the current line
    hidden = false; # Keep closed buffer open in the background
    mouse = "a"; # Enable mouse control
    splitbelow = true; # A new window is put below the current one
    splitright = true; # A new window is put right of the current one
    list = true;
    listchars.__raw = "{ tab = '» ', trail = '·', nbsp = '␣' }";

    swapfile = false; # Disable the swap file
    modeline = true; # Tags such as 'vim:ft=sh'
    modelines = 100; # Sets the type of modelines
    undofile = true; # Automatically save and restore undo history
    incsearch = true; # Incremental search: show match for partly typed search command
    inccommand = "split"; # Search and replace: preview changes in quickfix list
    ignorecase = true; # When the search query is lower-case, match both lower and upper-case
    #   patterns
    smartcase = true; # Override the 'ignorecase' option if the search pattern contains upper
    #   case characters
    scrolloff = 8; # Number of screen lines to show around the cursor
    cursorline = false; # Highlight the screen line of the cursor
    cursorcolumn = false; # Highlight the screen column of the cursor
    signcolumn = "yes"; # Whether to show the signcolumn
    laststatus = 3; # When to use a status line for the last window
    cmdheight = 0; # No cmdline row below the statusline (ui2 overlays the cmdline)
    fileencoding = "utf-8"; # File-content encoding for the current buffer
    termguicolors = true; # Enables 24-bit RGB color in the |TUI|
    spell = false; # Highlight spelling mistakes (local to window)
    wrap = false; # Prevent text from wrapping

    # Tab options
    tabstop = 2; # Number of spaces a <Tab> in the text stands for (local to buffer)
    shiftwidth = 2; # Number of spaces used for each step of (auto)indent (local to buffer)
    expandtab = true; # Expand <Tab> to spaces in Insert mode (local to buffer)
    autoindent = true; # Do clever autoindenting
  };
}
