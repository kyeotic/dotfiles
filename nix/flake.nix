{
  description = "nix-darwin system defaults for macOS (packages are in ../packages.yaml)";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixpkgs-unstable";
    nix-darwin = {
      url = "github:lnl7/nix-darwin";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { nixpkgs, nix-darwin, ... }:
    let
      mkDarwin = username:
        nix-darwin.lib.darwinSystem {
          system = "aarch64-darwin";
          specialArgs = { inherit username; };
          modules = [
            ./darwin.nix
            { users.users.${username}.home = "/Users/${username}"; }
          ];
        };
    in
    {
      # Keyed by username, with dots replaced by hyphens (see ./switch)
      darwinConfigurations = {
        "kyeotic" = mkDarwin "kyeotic";
        "tkye" = mkDarwin "tkye";
        "tim-kye" = mkDarwin "tim.kye";
      };
    };
}
