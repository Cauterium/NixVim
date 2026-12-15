{
  pkgs,
  lib,
  ...
}: {
  plugins.lint = {
    enable = true;

    lintersByFt = {
      bash = ["shellcheck"];
      sh = ["shellcheck"];
      kotlin = ["ktlint"];
      markdown = ["markdownlint-cli2"];
      nix = ["statix"];
      python = ["ruff"];
      plaintex = ["chktex"];
      tex = ["chktex"];
      latex = ["chktex"];
      yaml = ["yamllint"];
    };

    linters = {
      shellcheck.cmd = lib.getExe pkgs.shellcheck;
      ktlint.cmd = lib.getExe pkgs.ktlint;
      ruff.cmd = lib.getExe pkgs.ruff;
      statix.cmd = lib.getExe pkgs.statix;
      markdownlint-cli2.cmd = lib.getExe pkgs.markdownlint-cli2;
      yamllint.cmd = lib.getExe pkgs.yamllint;

      # texlivePackages.chktex has no `meta.mainProgram` (and there is no
      # top-level `pkgs.chktex`), so the binary name is given explicitly.
      chktex.cmd = lib.getExe' pkgs.texlivePackages.chktex "chktex";
      # nixpkgs' chktex rejects the `-v0` verbosity flag that nvim-lint
      # passes ("Illegal verbosity level"), which aborts the run before
      # anything is checked. Drop that one flag; the rest is untouched.
      chktex.args = [
        "-I0"
        "-s"
        ":"
        "-f"
        "%l%b%c%b%d%b%k%b%n%b%m%b%b%b"
      ];
    };
  };
}
