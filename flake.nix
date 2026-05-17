{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-25.11";
    flake-parts.url = "github:hercules-ci/flake-parts";
    nur-kapack.url = "github:oar-team/nur-kapack/master";
  };
  outputs = inputs@{self, nixpkgs, flake-parts, nur-kapack}: flake-parts.lib.mkFlake {inherit inputs;} {
    systems = [
      "x86_64-linux"
      "aarch64-darwin"
    ];

    perSystem = {pkgs, system, ...}:
    let
      pkgs = import nixpkgs {inherit system;};
      kapack = nur-kapack.packages.${system};      
      functions = {
        simgrid = import ./nix/simgrid.nix;
        batsim = import ./nix/batsim.nix;
        batsched = import ./nix/batsched.nix;
      };
    in rec {
      packages = rec {
        simgrid = pkgs.callPackage functions.simgrid {};
        batsched = pkgs.callPackage functions.batsched {
          inherit (kapack) intervalset redox loguru;
        };
        batsim = pkgs.callPackage functions.batsim {
          inherit simgrid;
          inherit (kapack) intervalset redox;
        };
      };

      devShells = {
        default = pkgs.mkShell {
          buildInputs = [
            packages.simgrid
            packages.batsim
            packages.batsched
          ];
        };
      };
    };
  };
}