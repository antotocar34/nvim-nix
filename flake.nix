{
  description = "Antoine's neovim config";

  nixConfig.extra-substituters = [ "https://antoinecarnec.cachix.org/" ];
  nixConfig.extra-trusted-public-keys = [
    "antoinecarnec.cachix.org-1:wQ75D1HEpoDPkzyOIIXJQk3nQRVMwE0NaQi/lPVlE7E="
  ];


  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    nixCats.url = "github:BirdeeHub/nixCats-nvim"; 

    plugins-nord = {
      url = "github:antotocar34/nord.nvim";
      flake = false;
    };

    plugins-bqls = {
      url = "github:kitagry/bqls.nvim";
      flake = false;
    };

    plugins-snacks = {
      url = "github:folke/snacks.nvim";
      flake = false;
    };

    # neovim-nightly-overlay = {
    #   url = "github:nix-community/neovim-nightly-overlay";
    # };

  };

  # see :help nixCats.flake.outputs
  outputs = { self, nixpkgs, ... }@inputs: let
    inherit (inputs.nixCats) utils;
    luaPath = ./config;
    # this is flake-utils eachSystem
    forEachSystem = utils.eachSystem [ "aarch64-darwin" "aarch64-linux" "x86_64-linux" "aarch64-linux"];
    extra_pkg_config = {
      allowUnfree = true;
    };
    # this allows you to use ${pkgs.system} whenever you want in those sections
    # without fear.

    # see :help nixCats.flake.outputs.overlays
    dependencyOverlays = /* (import ./overlays inputs) ++ */ [
      # This overlay grabs all the inputs named in the format
      # `plugins-<pluginName>`
      (utils.standardPluginOverlay inputs)
      # add any other flake overlays here.

    ];


    # see :help nixCats.flake.outputs.categories
    # and
    # :help nixCats.flake.outputs.categoryDefinitions.scheme
    categoryDefinitions = { pkgs, settings, categories, extra, name, mkPlugin, ... }@packageDef: {

      lspsAndRuntimeDeps = {
        # some categories of stuff.
        general = with pkgs; [
          universal-ctags
          ripgrep
          fd
        ];
        # these names are arbitrary.
        lint = with pkgs; [
          ruff
        ];
        # but you can choose which ones you want
        # per nvim package you export
        debug = with pkgs; {
          go = [ delve ];
        };
        bquery = [
          (pkgs.callPackage ./derivations/bqls.nix {})
        ];
        go = with pkgs; [
          gopls
          gotools
          go-tools
          gccgo
        ];
        python = with pkgs; [
          ruff
          pyright
        ];
        rust = with pkgs; [
          # Only the LSP: rustc/cargo/clippy/rustfmt add ~1.5 GB; projects bring their own toolchain.
          rust-analyzer
        ];
        # and easily check if they are included in lua
        # format = with pkgs; [
        # ];
        neonixdev = {
          # also you can do this.
          inherit (pkgs) nix-doc lua-language-server nixd;
          # and each will be its own sub category
        };
      };

      # This is for plugins that will load at startup without using packadd:
      startupPlugins = {
        debug = with pkgs.vimPlugins; [
          nvim-nio
        ];
        # not lazy-loaded: strudel.nvim's filetype autocmd breaks when lazy-loaded
        strudel = [
          (pkgs.callPackage ./derivations/strudel-nvim.nix {})
        ];
        general = with pkgs.vimPlugins; {
          always = [
            lze
            lzextras
            vim-repeat
            plenary-nvim
            (nvim-notify.overrideAttrs { doCheck = false; }) # TODO: remove overrideAttrs after check is fixed
          ];
          extra = [
            lexima-vim
            nvim-web-devicons

            # Colorschemes
            pkgs.neovimPlugins.nord
            melange-nvim
            onedark-nvim
            catppuccin-nvim
            catppuccin-nvim
            tokyonight-nvim
            tokyonight-nvim

          ];


        };
        # You can retreive information from the
        # packageDefinitions of the package this was packaged with.
        # :help nixCats.flake.outputs.categoryDefinitions.scheme
        themer = with pkgs.vimPlugins;
          (builtins.getAttr (categories.colorscheme or "onedark") {
              # Theme switcher without creating a new category
              "nord" = pkgs.neovimPlugins.nord;
              "melange" = melange-nvim;
              "onedark" = onedark-nvim;
              "catppuccin" = catppuccin-nvim;
              "catppuccin-mocha" = catppuccin-nvim;
              "tokyonight" = tokyonight-nvim;
              "tokyonight-day" = tokyonight-nvim;
            }
          );
          # This is obviously a fairly basic usecase for this, but still nice.
      };

      # not loaded automatically at startup.
      # Use lze!
      # To get the name packadd expects, use the
      # `:NixCats pawsible` command to see them all
      optionalPlugins = {
        debug = with pkgs.vimPlugins; {
          default = [
            nvim-dap
            nvim-dap-ui
            nvim-dap-virtual-text
          ];
          go = [ nvim-dap-go ];
        };
        lint = with pkgs.vimPlugins; [
          nvim-lint
        ];
        format = with pkgs.vimPlugins; [
          conform-nvim
        ];
        # markdown = with pkgs.vimPlugins; [
        #   markdown-preview-nvim
        # ];

        neonixdev = with pkgs.vimPlugins; [
          lazydev-nvim
        ];

        bquery = [
          pkgs.neovimPlugins.bqls
        ];
        general = {
          blink = with pkgs.vimPlugins; [
            luasnip
            cmp-cmdline
            blink-cmp
            blink-compat
            colorful-menu-nvim
          ];
          treesitter = with pkgs.vimPlugins; [
            nvim-treesitter-textobjects
            # nvim-treesitter.withAllGrammars
            # This is for if you only want some of the grammars
            (nvim-treesitter.withPlugins (
              plugins: with plugins; [
                nix
                lua
                python
                javascript
              ]
            ))
          ];
          telescope = with pkgs.vimPlugins; [
            telescope-fzf-native-nvim
            telescope-ui-select-nvim
            telescope-nvim
          ];
          always = with pkgs.vimPlugins; [
            nvim-lspconfig
            lualine-nvim
            gitsigns-nvim
            vim-sleuth
            vim-fugitive
            vim-rhubarb
            nvim-surround
            pkgs.neovimPlugins.snacks
          ];
          extra = with pkgs.vimPlugins; [
            vim-slime
            fidget-nvim
            # lualine-lsp-progress
            which-key-nvim
            comment-nvim
            nvim-tree-lua
            leap-nvim
            undotree
            vim-floaterm
            indent-blankline-nvim
            vim-startuptime
            # If it was included in your flake inputs as plugins-hlargs: pkgs.neovimPlugins.hlargs
          ];
        };
      };

      # shared libraries to be added to LD_LIBRARY_PATH
      # variable available to nvim runtime
      sharedLibraries = {
        general = [ # <- this would be included if any of the subcategories of general are
          # pkgs.libgit2
        ];
      };

      # get the path to this python environment
      # in your lua config via
      # vim.g.python3_host_prog
      # or run from nvim terminal via :!<packagename>-python3
      python3.libraries = {
        test = (_:[]);
      };

      # populates $LUA_PATH and $LUA_CPATH
      # $LUA_PATH exports paths so require() can find them
      # 
      extraLuaPackages = {
        general = [ (_:[]) ];
      };

      # see :help nixCats.flake.outputs.categoryDefinitions.default_values
      # this will enable test.default and debug.default
      # if any subcategory of test or debug is enabled
      extraCats = { };
    };


    # see :help nixCats.flake.outputs.packageDefinitions
    packageDefinitions = {
      # the name here is the name of the package
      # and also the default command name for it.
      nvim = { pkgs, name, ... }@misc: {
        # these also recieve our pkgs variable
        # see :help nixCats.flake.outputs.packageDefinitions
        settings = {
          suffix-path = true;
          suffix-LD = true;
          aliases = [ "vim" ];

          # :help nixCats.flake.outputs.settings for all of the settings available
          wrapRc = true;
          # wrapRc = "WRAPNEOVIM";
          # configDirName = "nixCats-nvim";
          # unwrappedCfgPath = "/Users/antoine.carnec/non-work/nvim-nix/config";
          # neovim-unwrapped = inputs.neovim-nightly-overlay.packages.${pkgs.system}.neovim;
          hosts.python3.enable = true;
          hosts.node.enable = true;
        };
        # enable the categories you want from categoryDefinitions
        categories = {
          # markdown = true;
          general = true;
          lint = true;
          format = true;
          neonixdev = true;
          python = true;
          rust = true;
          bquery = true;
          strudel = true;
          debug = true;
          lspDebugMode = false;

          themer = true;
          colorscheme = "melange";
        };
        extra = {
          nixdExtras = {
            nixpkgs = ''import ${nixpkgs.outPath} {}'';
            # or inherit nixpkgs;
          };
        };
      };
    };

    defaultPackageName = "nvim";
  in
  forEachSystem (system: let
    nixCatsBuilder = utils.baseBuilder luaPath {
      inherit nixpkgs system dependencyOverlays extra_pkg_config;
    } categoryDefinitions packageDefinitions;
    defaultPackage = nixCatsBuilder defaultPackageName;
    pkgs = import nixpkgs { inherit system; };
  in {

    packages = (utils.mkAllWithDefault defaultPackage) // { derivations = (import ./derivations/default.nix { inherit pkgs; });};
    devShells = {
      default = pkgs.mkShell {
        name = defaultPackageName;
        packages = [ defaultPackage ];
        inputsFrom = [ ];
        shellHook = ''
        '';
      };
    };

  });
}
