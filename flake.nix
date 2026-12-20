{
  description = "Raid Playbook - <Stay Inside> raid strategies as a WoW Forever addon and a static website";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = { self, nixpkgs }:
    let
      systems = [ "x86_64-linux" "aarch64-linux" "x86_64-darwin" "aarch64-darwin" ];
      forAll = f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});

      # Every tool the Makefile calls. Lua 5.1 on purpose: it is the dialect the WoW client embeds.
      tools = pkgs: [
        (pkgs.lua5_1.withPackages (ps: [
          ps.busted         # unit tests
          ps.luacheck       # static analysis
          ps.luafilesystem  # directory listing for tools/build.lua
        ]))
        pkgs.stylua
        pkgs.gnumake
        pkgs.zip
        pkgs.diffutils      # golden-file diffs in spec/build_spec.lua
        pkgs.imagemagick    # PNG -> TGA conversion of boss icons and diagrams for the addon
        pkgs.rsync          # make deploy (temporary, until official infra): upload dist/web over ssh
      ];

      version = self.shortRev or self.dirtyShortRev or "dev";
    in {
      devShells = forAll (pkgs: {
        default = pkgs.mkShell { packages = tools pkgs; };
      });

      # `nix build` -> result/RaidPlaybook-<rev>.zip, result/raid-playbook-web-<rev>.zip, result/web/
      packages = forAll (pkgs: {
        default = pkgs.stdenvNoCC.mkDerivation {
          pname = "raid-playbook";
          inherit version;
          src = self;
          nativeBuildInputs = tools pkgs;
          buildPhase = "make IN_NIX_SHELL=1 VERSION=${version} package";
          installPhase = ''
            mkdir -p $out
            cp dist/*.zip $out/
            cp -r dist/web $out/web
          '';
        };
      });

      # `nix flake check` -> format, lint, tests and a full build.
      checks = forAll (pkgs: {
        default = pkgs.stdenvNoCC.mkDerivation {
          name = "raid-playbook-check";
          src = self;
          nativeBuildInputs = tools pkgs;
          buildPhase = "make IN_NIX_SHELL=1 VERSION=${version} check";
          installPhase = "touch $out";
        };
      });
    };
}
