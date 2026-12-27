{
  source,
  lib,
  buildGoLatestModule,
}:

buildGoLatestModule rec {
  inherit (source) pname src version;
  # keep-sorted start block=yes
  env.CGO_ENABLED = 0;
  ldflags = [
    "-s"
    "-w"
  ];
  meta.changelog = "https://github.com/Omochice/go-covimerage/releases/tag/${version}";
  meta.description = "Generate code coverage information for Vim scripts.";
  meta.homepage = "https://github.com/Omochice/go-covimerage";
  meta.license = lib.licenses.zlib;
  meta.mainProgram = "go-covimerage";
  vendorHash = null;
  # keep-sorted end
}
