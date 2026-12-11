# Nixvim Config

My Neovim config using nixvim.

## Configuring

To start configuring, just add or modify the nix files in `./modules`.
Every `.nix` file in that directory is picked up automatically (via
[import-tree](https://github.com/vic/import-tree)); files prefixed with `_`
are skipped.

## Testing your new configuration

To test your configuration simply run the following command

```
nix run .
```

To run my configuration, you can run:

```
nix run 'github:Cauterium/NixVim'
```
