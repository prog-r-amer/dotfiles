# Neovim built from ./nixvim.
#   nix-build && ./result/bin/nvim
{
  system ? builtins.currentSystem,
  # defaults to the nixpkgs revision pinned by nixvim
  pkgs ? import ./pkgs.nix { inherit system; },
}:

(import (import ./nixvim-src.nix)).legacyPackages.${system}.makeNixvimWithModule {
  inherit pkgs;
  module = ./nixvim;
}
