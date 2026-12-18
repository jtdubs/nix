{
  config,
  pkgs,
  theme,
  username,
  ...
}:
let
  ezaParams = "--header --octal-permissions --group-directories-first";
in
{
  home = {
    inherit username;
    homeDirectory = "/home/${username}";
    stateVersion = "26.11";
    sessionPath = [
      "$HOME/.local/bin"
      "$HOME/bin"
    ];
    sessionVariables = {
      EDITOR = "nvim";
    };
  };

  programs.home-manager.enable = true;

  # Zsh
  programs.zsh = {
    enable = true;
    dotDir = "${config.xdg.configHome}/zsh";
    enableCompletion = false; # Handled by Prezto's completion module
    history = {
      save = 10000;
      size = 10000;
      path = "${config.xdg.configHome}/zsh/.zsh_history";
    };
    prezto = {
      enable = true;
      caseSensitive = false;
      editor.keymap = "emacs";
      pmodules = [
        "environment"
        "terminal"
        "editor"
        "history"
        "directory"
        "completion"
        "syntax-highlighting"
        "history-substring-search"
        "autosuggestions"
      ];
    };
    shellAliases = {
      x = "exit";
      vi = "nvim";
      t = "tmux new-session -A -s";
      df = "duf";
      ps = "procs";
      ls = "eza ${ezaParams}";
      l = "eza --git-ignore ${ezaParams}";
      ll = "eza --all --header --long ${ezaParams}";
      llm = "eza --all --header --long --sort=modified ${ezaParams}";
      la = "eza -lbhHigUmuSa";
      lx = "eza -lbhHigUmuSa@";
      lt = "eza --tree ${ezaParams}";
      tree = "eza --tree ${ezaParams}";
    };
  };

  # Prompt & navigation
  programs.starship.enable = true;
  xdg.configFile."starship.toml".text = theme.render ../../config/starship.toml;

  programs.zoxide = {
    enable = true;
    enableZshIntegration = true;
  };

  programs.eza = {
    enable = true;
    enableZshIntegration = false;
  };

  programs.fzf = {
    enable = true;
    enableZshIntegration = true;
    tmux.enableShellIntegration = true;
  };

  # Per-project Nix dev environments
  programs.direnv = {
    enable = true;
    enableZshIntegration = true;
    nix-direnv.enable = true;
  };

  # Git
  programs.git = {
    enable = true;
    settings = {
      user = {
        name = "Justin Dubs";
        email = "jtdubs@gmail.com";
      };
      init.defaultBranch = "main";
      http.cookiefile = "~/.gitcookies";
      credential."https://github.com".helper = [
        ""
        "!${pkgs.gh}/bin/gh auth git-credential"
      ];
      credential."https://gist.github.com".helper = [
        ""
        "!${pkgs.gh}/bin/gh auth git-credential"
      ];
    };
  };

  # Jujutsu (jj)
  programs.jujutsu = {
    enable = true;
    settings = {
      user = {
        name = "Justin Dubs";
        email = "jtdubs@gmail.com";
      };
      ui.merge-editor = "meld";
      aliases = {
        # Fetch and start a fresh change on the default branch
        pull = [
          "util"
          "exec"
          "--"
          "sh"
          "-c"
          "jj git fetch && jj new 'trunk()'"
        ];
        # Fetch and rebase current work onto the default branch
        sync = [
          "util"
          "exec"
          "--"
          "sh"
          "-c"
          "jj git fetch && jj rebase -d 'trunk()'"
        ];
      };
    };
  };

  # Tmux
  programs.tmux = {
    enable = true;
    plugins = with pkgs.tmuxPlugins; [
      better-mouse-mode
      nord
      prefix-highlight
    ];
    extraConfig = theme.render ../../config/tmux/tmux.conf;
  };

  # Neovim
  programs.neovim = {
    enable = true;
    defaultEditor = true;
    viAlias = true;
    vimAlias = true;
  };
  xdg.configFile = {
    "nvim/init.lua".text = theme.render ../../config/nvim/init.lua;
    "nvim/vimrc.vim".text = theme.render ../../config/nvim/vimrc.vim;
    "nvim/lua/theme.lua".text = theme.render ../../config/nvim/lua/theme.lua;
    "nvim/colors/nord.vim".text = theme.render ../../config/nvim/colors/nord.vim;
    "nvim/lazy-lock.json".source = ../../config/nvim/lazy-lock.json;

    # btop
    "btop/btop.conf".text = theme.render ../../config/btop/btop.conf;
    "btop/themes/nord.theme".text = theme.render ../../config/btop/themes/nord.theme;
  };

  home.packages = with pkgs; [
    btop
    duf
    fd
    jq
    meld
    nixfmt
    p7zip
    procs
    rclone
    ripgrep
    units
    xxd
  ];
}
