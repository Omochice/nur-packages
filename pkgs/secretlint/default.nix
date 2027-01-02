{
  source,
  lib,
  stdenv,
  bun,
  fetchPnpmDeps,
  nodejs,
  openssl,
  pnpm_10,
  pnpmConfigHook,
  versionCheckHook,
}:

stdenv.mkDerivation (finalAttrs: {
  inherit (source) pname src;
  version = lib.removePrefix "v" source.version;
  # keep-sorted start block=yes
  doInstallCheck = true;
  # Stripping would discard the bundle that Bun appends to its own executable.
  dontStrip = true;
  meta = {
    description = "Pluggable linting tool to prevent committing credentials";
    homepage = "https://github.com/secretlint/secretlint";
    changelog = "https://github.com/secretlint/secretlint/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    mainProgram = "secretlint";
    inherit (bun.meta) platforms;
  };
  nativeBuildInputs = [
    bun
    nodejs
    pnpmConfigHook
    pnpm_10
  ];
  nativeInstallCheckInputs = [
    openssl
    versionCheckHook
  ];
  pnpmDeps = fetchPnpmDeps {
    inherit (finalAttrs)
      pname
      version
      src
      pnpmWorkspaces
      ;
    pnpm = pnpm_10;
    fetcherVersion = 3;
    hash = finalAttrs.pnpmDepsHash;
  };
  pnpmDepsHash = "sha256-8C+3/wk++s1zdrbYJCH2wrx9FQg/ewu351gNyy/f0hM=";
  pnpmWorkspaces = [ "binary-compiler..." ];
  # keep-sorted end

  # Upstream's build-binary.sh is not used because it compiles ahead of time, which needs a newer Bun than nixpkgs provides, and its JIT mode needs every workspace package to be built with tsc first.
  # The `aot` condition resolves those packages to their TypeScript sources instead.
  buildPhase = ''
    runHook preBuild
    pushd publish/binary-compiler
    SECRETLINT_VERSION=${finalAttrs.version} bun build \
      --compile \
      --conditions=aot \
      --compile-autoload-package-json \
      --no-compile-autoload-dotenv \
      --no-compile-autoload-bunfig \
      --env=inline \
      --outfile secretlint \
      src/entry.ts src/keyword-scan-worker.ts
    popd
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    install -Dm755 publish/binary-compiler/secretlint $out/bin/secretlint
    runHook postInstall
  '';

  # Printing the version does not load the bundled rules, so a real key is linted as well.
  postInstallCheck = ''
    pushd "$(mktemp -d)"
    openssl genrsa -out key.pem 2048
    status=0
    $out/bin/secretlint key.pem >report || status=$?
    cat report
    test "$status" -eq 1
    grep -F '[PrivateKey]' report
    popd
  '';
})
