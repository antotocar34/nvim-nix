{
  lib,
  buildNpmPackage,
  fetchFromGitHub,
  nodejs_22,
  vimUtils,
}:

# strudel.nvim needs its node_modules (puppeteer) next to js/launch.js,
# so build the npm deps first and then wrap the result as a vim plugin.
let
  version = "unstable-2026-04-10";

  withNodeModules = buildNpmPackage {
    pname = "strudel-nvim-npm";
    inherit version;

    src = fetchFromGitHub {
      owner = "gruvw";
      repo = "strudel.nvim";
      rev = "3a7e62c9048a318281328ad08d6269e50b884cd3";
      hash = "sha256-qMcZYfQQiFWc+4gie4HncyL5+WJl3ojy+zB1dXlCrgA=";
    };

    nodejs = nodejs_22;

    # The plugin runs whatever `node` is first on PATH; newer Node (e.g. Homebrew's v26)
    # breaks puppeteer's yargs dependency, so pin the Node it was installed with.
    postPatch = ''
      substituteInPlace lua/strudel/init.lua \
        --replace-fail 'local cmd = "node "' 'local cmd = "${lib.getExe nodejs_22} "'
    '';

    npmDepsHash = "sha256-HF8mZImw3Q5m6x5sw3fMDpw3uC7LViyDvPNyCY4Vt4U=";

    # Don't let puppeteer download its own Chrome; we point it at a system browser.
    env.PUPPETEER_SKIP_DOWNLOAD = "1";
    dontNpmBuild = true;

    installPhase = ''
      runHook preInstall
      mkdir -p $out
      cp -r lua js node_modules package.json $out/
      runHook postInstall
    '';
  };
in
vimUtils.buildVimPlugin {
  pname = "strudel.nvim";
  inherit version;
  src = withNodeModules;
  doCheck = false;
}
