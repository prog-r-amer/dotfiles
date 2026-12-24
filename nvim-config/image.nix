# the whole image uses the same nixpkgs as Neovim
{ pkgs ? import ./pkgs.nix { } }:

let
  nvim = import ./default.nix { inherit pkgs; };

  env = pkgs.buildEnv {
    name = "nvim-env";
    pathsToLink = [ "/bin" "/etc" "/share" ];
    paths = with pkgs; [
      # editor and plugin tooling
      nvim git ripgrep fd fzf curl cacert unzip
      bashInteractive coreutils gnumake tree-sitter wl-clipboard
      fish

      # basic tools expected inside a devcontainer
      gnugrep gnused gawk findutils gnutar gzip procps which less openssh
      (lib.hiPrio gcc) # gcc wins over clang for cc, c++, ...

      # language servers
      clang
      clang-tools # clangd, clang-format, clang-tidy
      lua-language-server
      rust-analyzer

      # formatters, linters, debuggers
      typstyle shfmt shellcheck python3Packages.flake8 gdb

      # JavaScript/TypeScript, web and Python tooling
      nodejs typescript_5 typescript-language-server
      vscode-langservers-extracted # eslint, html, css, json
      pyright oxlint oxfmt eslint_d prettier

      # Lua formatter
      stylua
    ];
  };

  # nix-ld runs prebuilt binaries (VS Code server, Mason, npm/pip downloads)
  # that expect a loader at the usual FHS path.
  ldso = pkgs.stdenv.cc.bintools.dynamicLinker;
  ldsoDir = if pkgs.stdenv.hostPlatform.isx86_64 then "lib64" else "lib";
  nixLd = pkgs.runCommand "nix-ld-loader" { } ''
    mkdir -p $out/${ldsoDir}
    ln -s ${pkgs.nix-ld}/libexec/nix-ld $out/${ldsoDir}/${baseNameOf ldso}
  '';
  # libraries those binaries can link against
  nixLdLibraries = with pkgs; [
    stdenv.cc.cc zlib zstd bzip2 xz openssl curl libssh libxml2 libsodium
    acl attr util-linux systemd
  ];

  # Written by hand instead of dockerTools.fakeNss, which can't set root's
  # shell or home directory.
  users = [
    (pkgs.writeTextDir "etc/passwd" ''
      root:x:0:0:root:/root:/bin/fish
      nobody:x:65534:65534:nobody:/var/empty:/bin/sh
    '')
    (pkgs.writeTextDir "etc/group" ''
      root:x:0:
      nobody:x:65534:
    '')
    (pkgs.writeTextDir "etc/nsswitch.conf" ''
      hosts: files dns
    '')
  ];

  osRelease = pkgs.writeTextDir "etc/os-release" ''
    NAME="nvim-env"
    ID=nvim-env
    PRETTY_NAME="nvim-env (Nix)"
  '';
in
pkgs.dockerTools.streamLayeredImage {
  name = "nvim-env";
  tag = "latest";

  contents = [
    env
    pkgs.dockerTools.usrBinEnv # /usr/bin/env
    osRelease
    nixLd
  ] ++ users;

  # compilers need a writable /tmp, and root needs a home
  extraCommands = ''
    mkdir -m 1777 tmp
    mkdir -m 700 root
    # stable path for dcpi, which mounts only /nix into other containers
    mkdir -p nix
    ln -s ${env} nix/nvim-env
  '';

  config = {
    # Cmd, not Entrypoint: devcontainers pass "sleep infinity" as the command
    Cmd = [ "/bin/fish" ];
    Env = [
      "PATH=/bin"
      "HOME=/root"
      "SHELL=/bin/fish"
      "SSL_CERT_FILE=/etc/ssl/certs/ca-bundle.crt"
      "NIX_LD=${ldso}"
      "NIX_LD_LIBRARY_PATH=${pkgs.lib.makeLibraryPath nixLdLibraries}"
    ];
  };
}
