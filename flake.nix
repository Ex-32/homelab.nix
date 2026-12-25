{
  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    colmena = {
      url = "github:nix-community/colmena";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    impermanence.url = "github:nix-community/impermanence";
    nixos-hardware.url = "github:NixOS/nixos-hardware/master";

    nixos-generators = {
      url = "github:nix-community/nixos-generators";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    copyparty = {
      url = "github:9001/copyparty";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    oh-my-pi = {
      url = "github:can1357/oh-my-pi";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = inputs @ {
    self,
    nixpkgs,
    colmena,
    ...
  }: let
    forSystems = nixpkgs.lib.genAttrs [
      "aarch64-linux"
      "x86_64-linux"
    ];
    nixpkgsFor = forSystems (system: nixpkgs.legacyPackages.${system});

    machines = {
      astrocontrol = {
        system = "aarch64-linux";
        modules = [./astrocontrol];
      };
      kiroshi = {
        system = "x86_64-linux";
        modules = [./kiroshi];
      };
      memory-hole = {
        system = "x86_64-linux";
        modules = [./memory-hole];
      };
      parlor = {
        system = "x86_64-linux";
        modules = [./parlor];
      };
      relic = {
        system = "x86_64-linux";
        modules = [./relic];
      };
    };
  in {
    nixosConfigurations =
      nixpkgs.lib.mapAttrs
      (_: machine:
        nixpkgs.lib.nixosSystem {
          inherit (machine) system modules;
          specialArgs = {inherit inputs;};
        })
      machines;

    colmenaHive = colmena.lib.makeHive self.outputs.colmena;

    colmena =
      {
        meta = {
          specialArgs = {inherit inputs;};
          # this is the build platform
          nixpkgs = nixpkgsFor."x86_64-linux";
        };

        defaults.imports = [./common/deploy.nix];
      }
      // nixpkgs.lib.mapAttrs (_: machine: {imports = machine.modules;}) machines;

    packages = forSystems (system: {
      astrocontrol-image = inputs.nixos-generators.nixosGenerate {
        inherit system;
        format = "sd-aarch64";
        specialArgs = {inherit inputs;};
        modules = machines.astrocontrol.modules;
      };
    });

    devShells = forSystems (system: let
      pkgs = nixpkgsFor.${system};
      colmenaPkg = inputs.colmena.packages.${system}.default;
    in {
      default = pkgs.mkShell {
        packages = [
          colmenaPkg
          pkgs.sops
          pkgs.ssh-to-age
        ];
      };
    });
  };
}
