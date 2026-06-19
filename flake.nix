{
  description = "Development environment for the Ladybird browser";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs = { self, nixpkgs }:
    let
      systems = [ "x86_64-linux" "aarch64-linux" ];
      forEachSystem = f:
        nixpkgs.lib.genAttrs systems (system: f {
          inherit system;
          pkgs = import nixpkgs { inherit system; };
        });
    in
    {
      devShells = forEachSystem ({ pkgs, system }:
        let
          packages = with pkgs; [
            gcc14
            llvmPackages_19.clang
            llvmPackages_19.libcxx

            cmake
            ninja
            nasm
            ccache
            pkg-config
            python3
            rustup

            autoconf
            automake
            libtool
            m4
            perl
            gettext

            git
            curl
            wget
            zip
            unzip
            gnutar
            gzip
            zstd

            qt6.qtbase
            qt6.qttools
            qt6.qtwayland
            qt6.qtmultimedia
            qt6.qtdeclarative

            libGL
            mesa
            libdrm
            vulkan-loader
            wayland
            libxkbcommon
            fontconfig
            freetype
            alsa-lib
            pulseaudio
            dbus
            sqlite
            openssl
            zlib

            libx11
            libxext
            libxrandr
            libxcursor
            libxi
            libxcb
            libxrender
            libxfixes
          ];

          fhs = pkgs.buildFHSEnv {
            name = "ladybird-dev";
            targetPkgs = _: packages;
            runScript = "bash";
            profile = ''
              export CC=gcc
              export CXX=g++
              export CCACHE_DIR=$HOME/.cache/ladybird-ccache
              export QT_QPA_PLATFORM_PLUGIN_PATH=${pkgs.qt6.qtbase}/lib/qt-6/plugins/platforms
              echo "Ladybird dev shell. Build with:"
              echo "  ./Meta/ladybird.py run"
              echo "  cmake --preset Release && cmake --build --preset Release"
            '';
          };
        in
        {
          default = fhs.env;
        });
    };
}
