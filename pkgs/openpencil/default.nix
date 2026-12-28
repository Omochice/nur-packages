{
  source,
  lib,
  stdenv,
  bun,
  cacert,
  cargo,
  lld,
  nodejs,
  python3,
  rustPlatform,
  rustc,
  versionCheckHook,
  writableTmpDirAsHomeHook,
  zstd,
}:

stdenv.mkDerivation (finalAttrs: {
  inherit (source) pname src;
  version = lib.removePrefix "v" source.version;
  # keep-sorted start block=yes
  cargoDeps = rustPlatform.fetchCargoVendor {
    inherit (finalAttrs) pname version src;
    hash = finalAttrs.cargoHash;
  };
  cargoHash = "sha256-ig7LMmAcQzkYgHhnFnhnXE5ZLa6peXjZDB46gYpeY3Y=";
  doInstallCheck = true;
  # Stripping would discard the bundle that Bun appends to its own executable.
  dontStrip = true;
  meta = {
    description = "Command line tool to inspect, edit and export OpenPencil and Figma design files";
    homepage = "https://github.com/open-pencil/open-pencil";
    changelog = "https://github.com/open-pencil/open-pencil/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    mainProgram = "openpencil";
    inherit (bun.meta) platforms;
  };
  nativeBuildInputs = [
    bun
    cargo
    lld
    nodejs
    python3
    rustPlatform.cargoSetupHook
    rustc
    writableTmpDirAsHomeHook
    zstd
  ];
  nativeInstallCheckInputs = [
    versionCheckHook
    writableTmpDirAsHomeHook
  ];
  # nix-update refreshes the hash only under a name it knows, which rules out calling this bunDeps.
  npmDeps = stdenv.mkDerivation {
    pname = "${finalAttrs.pname}-npm-deps";
    inherit (finalAttrs) version src;
    impureEnvVars = lib.fetchers.proxyImpureEnvVars;
    nativeBuildInputs = [
      bun
      cacert
      writableTmpDirAsHomeHook
      zstd
    ];
    dontConfigure = true;
    # Every supported platform is fetched so that one hash holds on all of them.
    # `bun pm fetch` is not used because it cannot be limited to a workspace, and the whole repository needs several gigabytes.
    # Bun hard-links files on Linux by default, which is not used because marking a program executable would then change the cache too.
    buildPhase = ''
      runHook preBuild
      export BUN_INSTALL_CACHE_DIR=$TMPDIR/deps/bun-cache
      bun install \
        --filter @open-pencil/cli \
        --frozen-lockfile \
        --ignore-scripts \
        --os darwin --os linux \
        --cpu arm64 --cpu x64 \
        --libc "*" \
        --backend copyfile
      # Bun links versions by absolute path, and an offline install does not need the links.
      find "$BUN_INSTALL_CACHE_DIR" -mindepth 2 -maxdepth 3 -type l -delete
      find "$BUN_INSTALL_CACHE_DIR" -mindepth 1 -maxdepth 2 -type d -empty -delete

      bun tools/release/fork-releases/src/cli.ts fetch
      for release in packages/*/release.json; do
        package=$(dirname "$release")
        mkdir -p "$TMPDIR/deps/$package"
        cp -r "$package/dist" "$TMPDIR/deps/$package/"
      done
      runHook postBuild
    '';
    installPhase = ''
      runHook preInstall
      mkdir -p $out
      LC_ALL=C tar \
        --sort=name \
        --mtime="@$SOURCE_DATE_EPOCH" \
        --owner=0 --group=0 --numeric-owner \
        --mode=u+rw,go+r,go-w \
        --format=gnu \
        --zstd -cf $out/deps.tar.zst \
        -C "$TMPDIR/deps" .
      runHook postInstall
    '';
    dontFixup = true;
    outputHash = finalAttrs.npmDepsHash;
    outputHashMode = "recursive";
  };
  npmDepsHash = "sha256-sYFCZ7hN7KTpbR5gvZ5boYUklApQ1Fm4NoPbs/w53nw=";
  # keep-sorted end

  configurePhase = ''
    runHook preConfigure
    mkdir "$TMPDIR/deps"
    tar --zstd --no-same-owner -xf "$npmDeps/deps.tar.zst" -C "$TMPDIR/deps"
    cp -r "$TMPDIR/deps/packages" .
    export BUN_INSTALL_CACHE_DIR=$TMPDIR/deps/bun-cache
    bun install --filter @open-pencil/cli --frozen-lockfile --ignore-scripts --offline
    # The core package runs tsdown without declaring it, and the filter leaves out the root package that provides it.
    ln -sr node_modules/.bun/tsdown@*/node_modules/tsdown node_modules/tsdown
    patchShebangs node_modules packages/*/node_modules tools/release/*/{node_modules,src}
    runHook postConfigure
  '';

  # Upstream's compile-cli command is not used because it also loads the publishing tools, whose dependencies are not installed.
  buildPhase = ''
    runHook preBuild
    bun tools/release/package-artifacts/src/build.ts @open-pencil/cli
    bun --eval '
      import { compileCLI } from "./tools/release/release-packages/src/cli-binary/compile"
      await compileCLI({ root: process.cwd(), outfile: "openpencil" })
    '
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    install -Dm755 openpencil $out/bin/openpencil
    runHook postInstall
  '';

  # Printing the version loads none of the embedded engines, so upstream's smoke test runs as well.
  postInstallCheck = ''
    bun --eval '
      import { smokeCLI } from "./tools/release/release-packages/src/cli-binary/smoke"
      await smokeCLI({ program: process.env.out + "/bin/openpencil" })
    '
  '';
})
