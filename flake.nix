{
  description = "Discord Phoenix (patched by DiscordPhoenixPatcher)";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs =
    { self, nixpkgs }:
    let
      supportedSystems = [
        "x86_64-linux"
        "aarch64-linux"
        "aarch64-darwin"
      ];

      forEachSupportedSystem =
        f:
        nixpkgs.lib.genAttrs supportedSystems (
          system:
          f {
            pkgs = import nixpkgs {
              inherit system;
              config.allowUnfreePredicate =
                pkg: nixpkgs.lib.hasPrefix "discord-phoenix" (nixpkgs.lib.getName pkg);
            };
          }
        );
    in
    {
      packages = forEachSupportedSystem (
        { pkgs }:
        let
          src = self;
          unwrapped = pkgs.callPackage ./unwrapped.nix { inherit src; };
          default =
            if pkgs.stdenv.hostPlatform.isLinux then
              pkgs.callPackage ./default.nix { inherit unwrapped; }
            else
              unwrapped;
        in
        {
          inherit default;
          discord-phoenix = default;
          discord-phoenix-unwrapped = unwrapped;
        }
      );
    };
}
