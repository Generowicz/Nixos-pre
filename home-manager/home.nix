{ config, pkgs, ... }:

let
  # Common extension IDs for Chromium-based browsers (Brave, Vivaldi)
  walletExtensions = [
    { id = "nkbihfbeogaeaoehlefnkodbefgpgknn"; } # MetaMask
    { id = "acmacodlbocakomhpldnhiandclebmge"; } # Rabby Wallet
  ];
in
{
  # Home Manager needs a bit of information about you and the paths it should manage.
  home.username = "marek";
  home.homeDirectory = "/home/marek";

  # Do not change this value.
  home.stateVersion = "25.11";

  # 1. Packages
  home.packages = with pkgs; [
    ## 🌐 Browsers
    # Firefox is managed via programs.firefox below
    brave
    (vivaldi.overrideAttrs (oldAttrs: {
        dontWrapQtApps = false;
        dontPatchELF = true;
        nativeBuildInputs = oldAttrs.nativeBuildInputs ++ [pkgs.kdePackages.wrapQtAppsHook];
    }))

    ## 💻 Development & Editors
    git
    # vscodium is managed via programs.vscode below
    rlwrap

    ## 🖥️ System & CLI Tools
    kitty
    direnv
    btop
    htop
    pay-respects
    nix-index

    ## 🔍 File and Search Utilities
    ripgrep
    ripgrep-all
    bat
    eza
    fd
    dust

    ## 📡 Networking & Downloads
    curl
    wget

    ## 💬 Communication
    signal-desktop
    discord
    slack
    element-desktop

    ## 💼 Productivity & Office
    libreoffice

    ## 🔐 Finance & Security
    ledger-live-desktop

    ## 🛠️ Misc Utilities
    quickemu
    tldr

    ## 3D Print
    orca-slicer
  ];

  # --- Browser Managed Configurations ---

  # Brave Configuration
  programs.brave = {
    enable = true;
    extensions = walletExtensions;
  };

  # Firefox Configuration (Handles installation and extensions)
  programs.firefox = {
    enable = true;
    policies = {
      ExtensionSettings = {
        # MetaMask
        "webextension@metamask.io" = {
          installation_mode = "force_installed";
          install_url = "https://addons.mozilla.org/firefox/downloads/latest/ether-metamask/latest.xpi";
        };
        # Rabby Wallet
        "rabby@rabby.io" = {
          installation_mode = "force_installed";
          install_url = "https://addons.mozilla.org/firefox/downloads/latest/rabby-wallet/latest.xpi";
        };
      };
    };
  };

  # 2. VSCodium Managed Configuration
  programs.vscode = {
    enable = true;
    package = pkgs.vscodium;
    profiles.default = {
      extensions = with pkgs.vscode-extensions; [
        bbenoist.nix
        jnoortheen.nix-ide
        catppuccin.catppuccin-vsc
        pkief.material-icon-theme
        mkhl.direnv
      ];
      userSettings = {
        "workbench.colorTheme" = "Catppuccin Macchiato";
        "workbench.iconTheme" = "material-icon-theme";
        "editor.fontFamily" = "'JetBrainsMono Nerd Font', 'monospace'";
        "editor.fontSize" = 14;
        "editor.fontLigatures" = true;
        "window.titleBarStyle" = "custom";
        "files.autoSave" = "onFocusChange";
        "explorer.confirmDelete" = false;
        "nix.enableLanguageServer" = true;
        "nix.serverPath" = "nil";
      };
    };
  };

  # 3. Shell Configuration (Bash)
  programs.bash = {
    enable = true;
    shellAliases = {
      # Modern replacements
      ls = "eza --icons --git";
      ll = "eza -lh --icons --git";
      la = "eza -a --icons --git";
      cat = "bat";
      # Workflow Shortcuts
      nconf = "cd ~/nixos-config && codium home-manager/home.nix";
      sconf = "cd ~/nixos-config && sudo nano configuration.nix";
      rebuild = "sudo nixos-rebuild switch --flake ~/nixos-config#nixos";
    };
    initExtra = ''
      # Initialize pay-respects (provides 'f' alias)
      eval "$(pay-respects bash)"
    '';
  };

  # 4. Git Configuration
  programs.git = {
    enable = true;
    settings = {
      user = {
        name = "Marek Generowicz";
        email = "Marek.Generowicz+nixos-git@protonmail.com";
      };
      init.defaultBranch = "master";
      pull.rebase = true;
    };
  };

  # 5. Kitty Terminal Configuration
  programs.kitty = {
    enable = true;
    font.name = "JetBrainsMono Nerd Font";
    font.size = 11;
    settings = {
      scrollback_lines = 10000;
      enable_audio_bell = false;
      update_check_interval = 0;
    };
  };

  # 6. Direnv
  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
  };

  # 7. Environment Variables
  home.sessionVariables = {
    EDITOR = "nano";
  };

  # Let Home Manager install and manage itself.
  programs.home-manager.enable = true;
}
