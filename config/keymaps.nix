{

  globals = {
    mapleader = " ";
    maplocalleader = " ";
  };

  keymaps = [
    {
      mode = "n";
      key = "<leader>nn";
      action = ":cnext<CR>";
    }
    {
      mode = "n";
      key = "<leader>pp";
      action = ":cprev<CR>";
    }
    {
      action.__raw = "function() vim.lsp.buf.code_action() end";
      key = "<leader>ca";
      options = {
        silent = true;
        noremap = true;
        desc = "Code Actions";
      };
    }
    {
      action = ":m '>+1<CR>gv=gv'";
      key = "J";
      mode = "v";
      options = {
        silent = true;
        noremap = true;
        desc = "Move selection down";
      };
    }
    {
      action = ">gv";
      key = ">";
      mode = "v";
      options = {
        silent = true;
        noremap = true;
        desc = "Move selection right";
      };
    }
    {
      action = "<gv";
      key = "<";
      mode = "v";
      options = {
        silent = true;
        noremap = true;
        desc = "Move selection left";
      };
    }
    {
      action = ":m '<-2<CR>gv=gv'";
      key = "K";
      mode = "v";
      options = {
        silent = true;
        noremap = true;
        desc = "Move selection up";
      };
    }
    {
      action = ":wincmd k<CR>";
      key = "<c-k>";
      options = {
        silent = true;
        noremap = true;
      };
    }
    {
      action = ":wincmd j<CR>";
      key = "<c-j>";
      options = {
        silent = true;
        noremap = true;
      };
    }
    {
      action = ":wincmd h<CR>";
      key = "<c-h>";
      options = {
        silent = true;
        noremap = true;
      };
    }
    {
      action = ":wincmd l<CR>";
      key = "<c-l>";
      options = {
        silent = true;
        noremap = true;
      };
    }
    {
      action.__raw = ''
        function()
          vim.cmd("horizontal split")
          vim.cmd("terminal")
          vim.cmd.startinsert()
        end
      '';
      key = "<leader>tt";
      options = {
        silent = true;
        noremap = true;
        desc = "Open horizontal split terminal";
      };
    }
  ];
}
