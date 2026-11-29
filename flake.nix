{
  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs?ref=nixos-unstable";
  };

  outputs = { self, nixpkgs }: 
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "x86_64-darwin"
        "aarch64-darwin"
      ];

      eachSystem = nixpkgs.lib.genAttrs systems;
    in 
    {
      packages = eachSystem (system:
        let 
          pkgs = nixpkgs.legacyPackages.${system};
        in
        {
          topf = pkgs.buildGoModule {
            pname = "topf";
            version = "0.6.2";
            src = pkgs.fetchFromGitHub {
              owner = "postfinance";
              repo = "topf";
              rev = "v0.6.2";
              sha256 = "sha256-frUyZtpA0iyFwHxlN5SqZ0WFfU4sMalmdkHtulg+B3I=";
            };
            vendorHash = "sha256-VLZLPM1/a1Lf5ggk4pwB/AL+Drrdfmm3f9DYjvpBKcA=";
            nativeCheckInputs = [
              pkgs.age
              pkgs.sops
              pkgs.vals
            ];
          };
        }
      );

      devShells = eachSystem (system:
        let 
            pkgs = nixpkgs.legacyPackages.${system};
        in
        {
            default = pkgs.mkShell {
              SOPS_AGE_KEY_CMD="pass-cli item view --vault-name 'Homelab' --item-title 'SOPS' --field 'Private key'";
              packages = [
                pkgs.age
                pkgs.cosign
                pkgs.fluxcd
                pkgs.fluxcd-operator
                pkgs.fluxcd-operator-mcp
                pkgs.k9s
                pkgs.kind
                pkgs.kubectl
                pkgs.kubernetes-helm
                pkgs.oras
                pkgs.sops
                pkgs.talosctl

                self.packages.${system}.topf
              ];
          };
        }
      );
  };
}
