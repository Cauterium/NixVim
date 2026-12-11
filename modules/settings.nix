{lib, ...}: {
  nixpkgs.config.allowUnfree = true;

  clipboard = {
    providers.wl-copy.enable = true;
    register = "unnamedplus";
  };

  globals = {
    mapleader = " ";
  };

  opts = {
    number = true;
    relativenumber = true;
    clipboard = "unnamedplus";
    tabstop = 2;
    softtabstop = 2;
    shiftwidth = 2;
    expandtab = true;
    signcolumn = "yes";
    smartindent = true;
    breakindent = true;
    wrap = true;
    linebreak = true;
    cursorline = true;
    scrolloff = 8;
    sidescrolloff = 8;

    foldmethod = "manual";
    foldenable = false;

    termguicolors = true;
    winborder = "rounded";
    splitright = true;
    splitbelow = true;

    ignorecase = true;

    spellfile = lib.nixvim.mkRaw ''vim.fn.stdpath("data") .. "/spell/en.utf-8.add"'';
  };
}
