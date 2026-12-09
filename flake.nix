{
  description = "";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-26.05-darwin";
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    treefmt-config = {
      url = "github:furedea/treefmt-config/v0.1.0";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      nixpkgs-unstable,
      treefmt-config,
    }:
    let
      inherit (nixpkgs) lib;
      # x86_64-linux is where the reusable nix-check workflow builds the checks.
      systems = [
        "aarch64-darwin"
        "x86_64-linux"
      ];
      forAllSystems = f: lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});
      treefmtFor =
        pkgs:
        pkgs.treefmt.withConfig [
          treefmt-config.modules.base
          treefmt-config.modules.docs
          treefmt-config.modules.go
        ];
    in
    {
      formatter = forAllSystems treefmtFor;

      checks = forAllSystems (pkgs: {
        formatting = (treefmtFor pkgs).check self;
      });

      devShells = forAllSystems (
        pkgs:
        let
          unstable = nixpkgs-unstable.legacyPackages.${pkgs.stdenv.hostPlatform.system};
        in
        {
          default = pkgs.mkShell {
            env.GOTOOLCHAIN = "local";
            packages = [
              (treefmtFor pkgs)
              pkgs.commitlint
              pkgs.go_1_27
              pkgs.gopls
              pkgs.prek
              # golangci-lint refuses modules newer than the Go that built it.
              unstable.golangci-lint
            ];
            # --overwrite replaces earlier lefthook shims instead of keeping them as `.legacy` hooks.
            # An agent sandbox cannot write the prek cache or the hooks directory; the shell must
            # still start there, including under `set -e` loaders such as direnv.
            shellHook = ''
              prek install --overwrite --quiet || echo "prek install failed; run it outside the sandbox" >&2
            '';
          };
        }
      );
    };
}
