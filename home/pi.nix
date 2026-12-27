{ lib, pkgs, ... }:
let
  skills = pkgs.fetchFromGitHub {
    owner = "anthropics";
    repo = "skills";
    rev = "719bc4d770751e89b8937629f83a2f87bcdef070";
    hash = "sha256-xpSuQcB2C81rJ4PZmTVooP7ZImtxVAbYtRzOsiNC2/I=";
  };
in
{
  # Pi writes its own settings. Seed missing files without replacing local edits.
  home.activation.seedPi = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    agent="$HOME/.pi/agent"
    run mkdir -p "$agent/skills" "$agent/extensions"
    predictions="$agent/extensions/composer-predictions"
    if [[ ! -e "$predictions" && ! -L "$predictions" ]]; then
      run ln -s "${./config/pi/extensions/composer-predictions}" "$predictions"
    fi
    for file in AGENTS.md settings.json mcp.json pi-fff.json; do
      if [[ ! -e "$agent/$file" && ! -L "$agent/$file" ]]; then
        run install -m 600 "${./config/pi}/$file" "$agent/$file"
      fi
    done
    if [[ ! -e "$agent/skills/anthropic" && ! -L "$agent/skills/anthropic" ]]; then
      run ln -s "${skills}" "$agent/skills/anthropic"
    fi
  '';

  home.packages = [
    pkgs.wl-clipboard
  ];
}
