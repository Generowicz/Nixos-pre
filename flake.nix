{
  description = "Marek's NixOS configuration";

  inputs = {
    # → Latest packages (nixos-unstable)
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    # → home-manager master branch
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { self, nixpkgs, home-manager, ... }@inputs:
    let
      system = "x86_64-linux";
    in
    {
      nixosConfigurations.nixos = nixpkgs.lib.nixosSystem {
        inherit system;
        # This passes 'inputs' to all your sub-modules (configuration.nix, etc.)
        specialArgs = { inherit inputs; }; 
        modules = [
          ./configuration.nix

          home-manager.nixosModules.home-manager
          {
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            # Changed path from ../home-manager/home.nix to ./home-manager/home.nix
            home-manager.users.marek = import ./home-manager/home.nix;
          }
        ];
      };
    };
}
