{
  description = "MCP server for the UniFi Network application.";

  inputs = {
    flake-lib = {
      inputs.nixpkgs.follows = "nixpkgs";
      url = "github:jgus-org/flake-lib/v1";
    };
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs =
    {
      self,
      flake-lib,
      nixpkgs,
    }:
    let
      pin = import ./pin.nix;
      memberVersionFields = [
        "unifiCoreVersion"
        "unifiMcpSharedVersion"
      ];
    in
    flake-lib.lib.mkPythonFlake {
      inherit nixpkgs self;
      payload.packages =
        {
          buildApplication,
          pkgs,
          python,
          src,
          version,
          ...
        }:
        {
          unifi-network-mcp = buildApplication {
            build-system = [
              python.hatchling
              python."hatch-vcs"
            ];
            dependencies =
              let
                unifiCore = python.buildPythonPackage {
                  inherit src;
                  build-system = [
                    python.hatchling
                    python."hatch-vcs"
                  ];
                  dependencies = with python; [
                    aiohttp
                    aiounifi
                    multidict
                    pydantic
                    pyyaml
                  ];
                  env.SETUPTOOLS_SCM_PRETEND_VERSION = pin.unifiCoreVersion;
                  meta = {
                    description = "UniFi controller connectivity: auth, detection, retry, exceptions";
                    homepage = "https://github.com/sirkirby/unifi-mcp";
                    license = pkgs.lib.licenses.mit;
                  };
                  nativeBuildInputs = [ python.pythonRelaxDepsHook ];
                  pname = "unifi-core";
                  postUnpack = ''sourceRoot="$sourceRoot/packages/unifi-core"'';
                  pyproject = true;
                  pythonImportsCheck = [ "unifi_core" ];
                  pythonRelaxDeps = [
                    "aiohttp"
                    "multidict"
                    "pydantic"
                  ];
                  version = pin.unifiCoreVersion;
                };
              in
              [
                unifiCore
                (python.buildPythonPackage {
                  inherit src;
                  build-system = [
                    python.hatchling
                    python."hatch-vcs"
                  ];
                  dependencies = [
                    unifiCore
                  ]
                  ++ (with python; [
                    anyio
                    click
                    cryptography
                    jsonschema
                    mcp
                    multidict
                    omegaconf
                    pydantic-settings
                    pyjwt
                    python-dotenv
                    python-multipart
                    pyyaml
                    starlette
                  ]);
                  env.SETUPTOOLS_SCM_PRETEND_VERSION = pin.unifiMcpSharedVersion;
                  meta = {
                    description = "Shared MCP server patterns for the UniFi servers";
                    homepage = "https://github.com/sirkirby/unifi-mcp";
                    license = pkgs.lib.licenses.mit;
                  };
                  nativeBuildInputs = [ python.pythonRelaxDepsHook ];
                  pname = "unifi-mcp-shared";
                  postUnpack = ''sourceRoot="$sourceRoot/packages/unifi-mcp-shared"'';
                  pyproject = true;
                  pythonImportsCheck = [ "unifi_mcp_shared.server" ];
                  pythonRelaxDeps = [ "multidict" ];
                  version = pin.unifiMcpSharedVersion;
                })
              ]
              ++ (with python; [
                aiohttp
                aiounifi
                anyio
                click
                cryptography
                jsonschema
                mcp
                multidict
                omegaconf
                pydantic-settings
                pyjwt
                python-dotenv
                python-multipart
                pyyaml
                starlette
                typing-extensions
              ]);
            env.SETUPTOOLS_SCM_PRETEND_VERSION = version;
            meta = {
              changelog = "https://github.com/sirkirby/unifi-mcp/releases/tag/network/v${version}";
              description = "MCP server for the UniFi Network application";
              homepage = "https://github.com/sirkirby/unifi-mcp";
              license = pkgs.lib.licenses.mit;
              mainProgram = "unifi-network-mcp";
            };
            nativeBuildInputs = [ python.pythonRelaxDepsHook ];
            pname = "unifi-network-mcp";
            postUnpack = ''sourceRoot="$sourceRoot/apps/network"'';
            pyproject = true;
            pythonImportsCheck = [ "unifi_network_mcp.main" ];
            pythonRelaxDeps = [
              "aiohttp"
              "aiounifi"
              "multidict"
            ];
          };
        };
      updateBranches = {
        extraHashes = memberVersionFields;
        minimumTrackingVersion = "0.45.1";
      };
      updateVersion = {
        artifactHook = ./member-versions-hook.sh;
        extraHashes = memberVersionFields;
      };
      upstream = {
        inherit pin;
        owner = "sirkirby";
        repo = "unifi-mcp";
        tagPrefix = "network/v";
        type = "github";
      };
    };
}
