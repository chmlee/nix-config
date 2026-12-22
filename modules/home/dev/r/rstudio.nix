{ pkgs, rPkgs, inputs, ... }:
let
  rstudioWithPackages = unstable.rstudioWrapper.override {
    packages = rPkgs;
  };
  unstable = inputs.nixpkgs-unstable.legacyPackages.${pkgs.system};
in
pkgs.symlinkJoin {
  name = "rstudio-wayland";
  paths = [ rstudioWithPackages ];
  buildInputs = [ pkgs.makeWrapper ];

  postBuild = ''
    mv $out/bin/rstudio $out/bin/rstudio-wayland

    wrapProgram $out/bin/rstudio-wayland \
      --add-flags "--ozone-platform=wayland" \
      --add-flags "--enable-features=WaylandWindowDecorations"
  '';
}
