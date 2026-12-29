{
  outputs,
  inputs,
}: let
  addPatches = pkg: patches:
    pkg.overrideAttrs (oldAttrs: {
      patches = (oldAttrs.patches or []) ++ patches;
    });
in {
  # For every flake input, aliases 'pkgs.inputs.${flake}' to
  # 'inputs.${flake}.packages.${pkgs.system}' or
  # 'inputs.${flake}.legacyPackages.${pkgs.system}'
  flake-inputs = final: _: {
    inputs =
      builtins.mapAttrs
      (
        _: flake: let
          legacyPackages = (flake.legacyPackages or {}).${final.system} or {};
          packages = (flake.packages or {}).${final.system} or {};
        in
          if legacyPackages != {}
          then legacyPackages
          else packages
      )
      inputs;
  };

  nur = inputs.nur.overlays.default;
  # Adds my custom packages
  additions = final: prev:
    import ../pkgs {pkgs = final;};

  # // {
  #   formats = prev.formats // import ../pkgs/formats {pkgs = final;};
  #   vimPlugins = prev.vimPlugins // final.callPackage ../pkgs/vim-plugins {};
  # };

  # hyprpaper = inputs.hyprpaper.overlays.hyprpaper;

  # Modifies existing packages
  # modifications = final: prev: let
  modifications = final: prev: let
    disableMetadataCheck = pkg:
      pkg.overrideAttrs (old: {
        pythonMetadataCheckPhase = "";
        nativeBuildInputs = builtins.filter (
          drv: !(drv ? pname && drv.pname == "pythonMetadataCheckHook")
        ) (old.nativeBuildInputs or []);
      });

    # List affected attribute names under python3Packages
    brokenPythonPkgs = [
      "cmake-format"
      # "some-other-python-pkg"
    ];
  in {
    # Top-level package (if referenced directly as pkgs.cmake-format)
    cmake-format = disableMetadataCheck prev.cmake-format;

    # Override multiple packages under python3Packages at once
    python3Packages = prev.python3Packages.overrideScope (
      pyFinal: pyPrev:
        builtins.listToAttrs (map (name: {
            inherit name;
            value = disableMetadataCheck pyPrev.${name};
          })
          brokenPythonPkgs)
    );

    # viddy = prev.viddy.overrideAttrs (old: {
    #   buildInputs = (old.buildInputs or [ ]) ++ [ prev.sqlite ];
    # });
    # cmake-format = prev.cmake-format.overridePythonAttrs (old: {
    #   nativeBuildInputs = - [prev.pythonMetadataCheckHook];
    #   # Alternatively, you can clear or bypass it if you clear out the hook from nativeBuildInputs
    # });
  };
}
