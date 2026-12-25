{ pkgs, ... }:
let
  pname = "flectar-mail";
  version = "0.1.0-beta.2";
  src = pkgs.fetchurl {
    url = "https://github.com/flectar/mail/releases/download/v${version}/${pname}-${version}-linux-x64.AppImage";
    hash = "sha256-4auDJSqvx+Nfb+Hs/GEeK4Jd2VoEDdYwtMMKlO2qHWM=";
  };
  contents = pkgs.appimageTools.extract { inherit pname version src; };
  flectar = pkgs.appimageTools.wrapType2 {
    inherit pname version src;
    extraPkgs = p: [ p.gnupg ];
    extraInstallCommands = ''
      install -Dm644 ${contents}/com.flectar.mail.desktop -t $out/share/applications
      cp -r ${contents}/usr/share/icons $out/share/
    '';
  };
in
{
  home.packages = [ flectar pkgs.gnupg ];
  services.gpg-agent = {
    enable = true;
    pinentry.package = pkgs.pinentry-qt;
  };
}
