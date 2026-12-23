# the nixpkgs revision pinned by nixvim
{ system ? builtins.currentSystem }:

import (import "${import ./nixvim-src.nix}/nixpkgs.nix") { inherit system; }
