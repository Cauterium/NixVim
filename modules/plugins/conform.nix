{
  plugins.conform-nvim = {
    enable = true;
    autoInstall = {
      enable = true;
      enableWarnings = true;
    };

    settings = {
      format_on_save = {
        # google-java-format has a JVM cold start that exceeds 200ms
        timeout_ms = 1000;
        lsp_format = "fallback";
      };
      formatters_by_ft = {
        nix = ["alejandra"];
        c = ["clang-format"];
        cpp = ["clang-format"];
        java = ["google-java-format"];
        kotlin = ["ktlint"];
        plaintex = ["latexindent"];
        tex = ["latexindent"];
        latex = ["latexindent"];
        python = ["ruff_format" "isort"];
        rust = ["rustfmt"];
      };
    };
  };
}
