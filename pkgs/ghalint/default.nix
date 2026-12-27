{
  source,
  lib,
  buildGoLatestModule,
}:

lib.warn
  "ghalint: this package is deprecated and will be removed; use ghalint from nixpkgs instead."
  (buildGoLatestModule rec {
    inherit (source) pname src version;
    # keep-sorted start block=yes
    doCheck = false;
    env.CGO_ENABLED = 0;
    ldflags = [
      "-X main.date=unknown"
      "-X main.commit=unknown"
      "-X main.version=${version}"
    ];
    meta.changelog = "https://github.com/suzuki-shunsuke/ghalint/releases/tag/v${version}";
    meta.description = "GitHub Actions linter";
    meta.homepage = "https://github.com/suzuki-shunsuke/ghalint";
    meta.license = lib.licenses.mit;
    meta.mainProgram = "ghalint";
    subPackages = [ "./cmd/ghalint" ];
    vendorHash = "sha256-RB8Ke1f+TxJaXmeUZfRxs9QiIvxEOh2DdeUckXlNdxM=";
    # keep-sorted end
  })
