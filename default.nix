# This file describes your repository contents.
# It should return a set of nix derivations
# and optionally the special attributes `lib`, `modules` and `overlays`.
# It should NOT import <nixpkgs>. Instead, you should take pkgs as an argument.
# Having pkgs default to <nixpkgs> is fine though, and it lets you use short
# commands such as:
#     nix-build -A mypackage

{
  pkgs ? import <nixpkgs> { },
}:
let
  sources = pkgs.callPackage ./_sources/generated.nix { };
  nodeEnv = import ./node2nix/node-env.nix {
    inherit (pkgs)
      stdenv
      lib
      python2
      runCommand
      writeTextFile
      writeShellScript
      srcOnly
      ;
    nodejs = pkgs.nodejs;
    inherit pkgs;
    libtool = if pkgs.stdenv.hostPlatform.isDarwin then pkgs.cctools or pkgs.darwin.cctools else null;
  };
in

{
  # The `lib`, `modules`, and `overlays` names are special
  lib = import ./lib { inherit pkgs; }; # functions
  modules = import ./modules; # NixOS modules
  overlays = import ./overlays; # nixpkgs overlays

  # keep-sorted start block=yes
  cc-sdd = pkgs.callPackage ./pkgs/cc-sdd/default.nix {
    inherit nodeEnv;
    source = sources.cc-sdd;
  };
  disable-checkout-persist-credentials =
    pkgs.callPackage ./pkgs/disable-checkout-persist-credentials/default.nix
      { source = sources.disable-checkout-persist-credentials; };
  dockerfile-pin = pkgs.callPackage ./pkgs/dockerfile-pin/default.nix {
    source = sources.dockerfile-pin;
  };
  duckgo = pkgs.callPackage ./pkgs/duckgo/default.nix { source = sources.duckgo; };
  firge = pkgs.callPackage ./pkgs/data/fonts/firge/default.nix { source = sources.firge; };
  firge-nerd = pkgs.callPackage ./pkgs/data/fonts/firge-nerd/default.nix {
    source = sources.firge-nerd;
  };
  gh-dep = pkgs.callPackage ./pkgs/gh-dep/default.nix { source = sources.gh-dep; };
  gh-grep = pkgs.callPackage ./pkgs/gh-grep/default.nix { source = sources.gh-grep; };
  gh-infra = pkgs.callPackage ./pkgs/gh-infra/default.nix { source = sources.gh-infra; };
  gh-triage = pkgs.callPackage ./pkgs/gh-triage/default.nix { source = sources.gh-triage; };
  ghalint = pkgs.callPackage ./pkgs/ghalint/default.nix { source = sources.ghalint; };
  ghatm = pkgs.callPackage ./pkgs/ghatm/default.nix { source = sources.ghatm; };
  ghq = pkgs.callPackage ./pkgs/ghq/default.nix {
    source = sources.ghq;
    original = pkgs.ghq;
  };
  git-wt = pkgs.callPackage ./pkgs/git-wt/default.nix { source = sources.git-wt; };
  gitlab-ci-ls = pkgs.callPackage ./pkgs/gitlab-ci-ls/default.nix { source = sources.gitlab-ci-ls; };
  gitlab-ci-verify = pkgs.callPackage ./pkgs/gitlab-ci-verify/default.nix {
    source = sources.gitlab-ci-verify;
  };
  glci = pkgs.callPackage ./pkgs/glci/default.nix { source = sources.glci; };
  go-covimerage = pkgs.callPackage ./pkgs/go-covimerage/default.nix {
    source = sources.go-covimerage;
  };
  godoclint = pkgs.callPackage ./pkgs/godoclint/default.nix { source = sources.godoclint; };
  ibm-plex-sans-jp = pkgs.callPackage ./pkgs/data/fonts/ibm-plex-sans-jp/default.nix {
    source = sources.ibm-plex-sans-jp;
  };
  lazygit = pkgs.callPackage ./pkgs/lazygit/default.nix { source = sources.lazygit; };
  modern-web-guidance = pkgs.callPackage ./pkgs/modern-web-guidance/default.nix {
    source = sources.modern-web-guidance;
  };
  nyctereutes = pkgs.callPackage ./pkgs/nyctereutes/default.nix { source = sources.nyctereutes; };
  octocov = pkgs.callPackage ./pkgs/octocov/default.nix { source = sources.octocov; };
  oh-my-mermaid = pkgs.callPackage ./pkgs/oh-my-mermaid/default.nix {
    source = sources.oh-my-mermaid;
  };
  openpencil = pkgs.callPackage ./pkgs/openpencil/default.nix { source = sources.openpencil; };
  pinact = pkgs.callPackage ./pkgs/pinact/default.nix { source = sources.pinact; };
  roots = pkgs.callPackage ./pkgs/roots/default.nix { source = sources.roots; };
  salesforce-cli = pkgs.callPackage ./pkgs/salesforce-cli/default.nix {
    source = sources.salesforce-cli;
  };
  secretlint = pkgs.callPackage ./pkgs/secretlint/default.nix { source = sources.secretlint; };
  slack-reminder = pkgs.callPackage ./pkgs/slack-reminder/default.nix {
    source = sources.slack-reminder;
  };
  sort-package-json = pkgs.callPackage ./pkgs/sort-package-json/default.nix {
    source = sources.sort-package-json;
  };
  turtles = pkgs.callPackage ./pkgs/turtles/default.nix {
    sources = {
      aarch64-darwin = sources.turtles-darwin-aarch64;
      aarch64-linux = sources.turtles-linux-aarch64;
      x86_64-linux = sources.turtles-linux-x86_64;
    };
  };
  upm = pkgs.callPackage ./pkgs/upm/default.nix {
    inherit nodeEnv;
    source = sources.upm;
  };
  veridex = pkgs.callPackage ./pkgs/veridex/default.nix { source = sources.veridex; };
  vim-startuptime = pkgs.callPackage ./pkgs/vim-startuptime/default.nix {
    source = sources.vim-startuptime;
  };
  zsp = pkgs.callPackage ./pkgs/zsp/default.nix { source = sources.zsp; };
  # keep-sorted end
}
