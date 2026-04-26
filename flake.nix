{
  description = "RikkiClaw monorepo development environment";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs =
    {
      self,
      nixpkgs,
      flake-utils,
    }:
    flake-utils.lib.eachDefaultSystem (
      system:
      let
        pkgs = import nixpkgs {
          inherit system;
        };

        commonPackages = with pkgs; [
          cargo-audit
          cargo-deny
          cargo-edit
          cargo-nextest
          cargo-watch
          clang
          git
          jq
          just
          nodejs_22
          nixfmt-rfc-style
          openssl
          pkg-config
          pnpm
          protobuf
          rust-analyzer
          rustup
          taplo
        ];

        libclangPath = pkgs.lib.makeLibraryPath [ pkgs.llvmPackages.libclang.lib ];
      in
      {
        formatter = pkgs.nixfmt-rfc-style;

        devShells.default = pkgs.mkShell {
          packages = commonPackages;

          env = {
            LIBCLANG_PATH = libclangPath;
            RIKKICLAW_BACKEND_ADDR = "127.0.0.1:8787";
            RIKKICLAW_WEB_ADDR = "127.0.0.1:5173";
            RUST_BACKTRACE = "1";
            RUST_LOG = "rikkiclaw=debug,tower_http=info";
          };

          shellHook = ''
            echo "RikkiClaw dev shell ready"
            echo "Rust: $(rustc --version 2>/dev/null || echo 'install with rustup toolchain install stable')"
            echo "Node: $(node --version)"
            echo "pnpm: $(pnpm --version)"
          '';
        };

        checks.dev-shell = self.devShells.${system}.default;
      }
    );
}
