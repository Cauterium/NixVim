{
  diagnostic.settings = {
    signs.text = {
      "__rawKey__vim.diagnostic.severity.ERROR" = " ";
      "__rawKey__vim.diagnostic.severity.WARN" = " ";
      "__rawKey__vim.diagnostic.severity.HINT" = "󰌵";
      "__rawKey__vim.diagnostic.severity.INFO" = " ";
    };
    virtual_lines = {current_line = true;};
    virtual_text = true;
  };

  plugins = {
    lsp = {
      enable = true;
      servers = {
        # C/C++
        clangd.enable = true;
        # C#
        csharp_ls.enable = true;
        # Haskell
        hls.enable = true;
        hls.installGhc = true;
        # Java
        jdtls.enable = true;
        # Kotlin
        kotlin_language_server.enable = true;
        # LaTeX
        ltex_plus.enable = true;
        # Nix
        nixd.enable = true;
        # XML (Android manifests/layouts)
        lemminx.enable = true;
        # Python
        pylsp.enable = true;
        # Rust
        rust_analyzer.enable = true;
        rust_analyzer.installCargo = true;
        rust_analyzer.installRustc = true;
        rust_analyzer.installRustfmt = true;
      };
    };
  };

  extraConfigLua = ''
    -- ltex reads its settings from the `ltex` namespace (ltex_plus is a
    -- drop-in fork of ltex and kept the original namespace), so words that
    -- Vim's spellchecker learns via `zg` (stored in `spellfile`) are handed
    -- to ltex as a dictionary here.
    local spell_dir = vim.fn.stdpath("data") .. "/spell"

    local spell_files = {
      ["en-US"] = spell_dir .. "/en.utf-8.add",
      ["de-DE"] = spell_dir .. "/de.utf-8.add",
    }

    local function read_spell_words(path)
      local words = {}
      local f = io.open(path, "r")
      if not f then
        return words
      end
      for line in f:lines() do
        -- trim whitespace/newlines
        local word = line:gsub("%s+", "")
        if word ~= "" then
          table.insert(words, word)
        end
      end
      f:close()
      return words
    end

    local function read_spell_dictionary()
      local dictionary = {}
      for lang, path in pairs(spell_files) do
        dictionary[lang] = read_spell_words(path)
      end
      return dictionary
    end

    local initial_dictionary = read_spell_dictionary()
    -- merge into the existing server config instead of replacing it
    -- (assigning to vim.lsp.config["ltex_plus"] would drop everything else)
    vim.lsp.config("ltex_plus", {
      settings = {
        ltex = {
          language = "en-US",
          dictionary = initial_dictionary,
          additionalRules = {
            enablePickyRules = true,
          },
          completionEnabled = true,
        },
      },
    })

    -- `zg` writes the spellfile immediately but fires no autocommand, and
    -- ltex doesn't watch the file either, so watch the spell directory and
    -- push newly learned words to running ltex servers.
    local last_dictionary = initial_dictionary
    local refresh_timer
    local function refresh_ltex_dictionary()
      refresh_timer = nil
      local dictionary = read_spell_dictionary()
      if vim.deep_equal(dictionary, last_dictionary) then
        return
      end
      last_dictionary = dictionary
      -- deep-merge into the stored config so clients started later pick the
      -- new words up (merging preserves the other defaults, e.g. `enabled`)
      vim.lsp.config("ltex_plus", { settings = { ltex = { dictionary = dictionary } } })
      for _, client in ipairs(vim.lsp.get_clients({ name = "ltex_plus" })) do
        -- update the dictionary in place: ltex re-reads its settings through
        -- `workspace/configuration` when it re-checks a document. Never
        -- replace the whole settings table here — that would drop the server
        -- defaults (like `enabled`) that were merged in at startup.
        client.settings.ltex = client.settings.ltex or {}
        client.settings.ltex.dictionary = dictionary
        -- ask ltex to re-check open documents with the updated dictionary
        client:notify("workspace/didChangeConfiguration", { settings = client.settings })
      end
    end

    local spell_watcher = vim.uv.new_fs_event()
    if spell_watcher then
      vim.fn.mkdir(spell_dir, "p")
      local _, start_err = spell_watcher:start(spell_dir, {}, function(err)
        if err or refresh_timer then
          return
        end
        refresh_timer = vim.defer_fn(refresh_ltex_dictionary, 1000)
      end)
      if start_err then
        spell_watcher:close()
      end
    end

    vim.diagnostic.config{
      float={border="rounded"}
    };

    require('lspconfig.ui.windows').default_options = {
      border = "rounded"
    }
  '';
}
