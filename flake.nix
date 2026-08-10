{
  description = "Custom status line for Claude Code";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs = { self, nixpkgs, flake-utils }:
    flake-utils.lib.eachDefaultSystem (system:
      let
        pkgs = import nixpkgs { inherit system; };

        claude-statusline = pkgs.writeShellApplication {
          name = "claude-statusline";
          runtimeInputs = [ pkgs.jq pkgs.git ];
          text = pkgs.lib.removePrefix "#!/usr/bin/env bash\n"
            (builtins.readFile ./statusline-command.sh);
        };
      in
      {
        packages = {
          default = claude-statusline;
          claude-statusline = claude-statusline;
        };

        apps = {
          default = {
            type = "app";
            program = "${claude-statusline}/bin/claude-statusline";
          };
        };
      }
    );
}
