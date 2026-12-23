final: prev: {
  kdePackages = prev.kdePackages.overrideScope (
    kfinal: kprev:
    let
      version = kprev.plasma-workspace.version;
      gtk3 = prev.gtk3;

      plasmaWorkspaceMenu = prev.stdenv.mkDerivation {
        name = "plasma-workspace-applications-menu";
        inherit version;

        src = prev.fetchFromGitLab {
          domain = "invent.kde.org";
          owner = "plasma";
          repo = "plasma-workspace";
          tag = "v${version}";
          sparseCheckout = [ "/menu/desktop/plasma-applications.menu" ];
          nonConeMode = true;
          hash = "sha256-YhulrbYBVrhh3rYeeLAVfrJfZ86pjibVQgfo6vKaH5k=";
        };

        installPhase = ''
          mkdir -p $out/etc/xdg/menus
          cp ./menu/desktop/plasma-applications.menu $out/etc/xdg/menus/applications.menu
        '';
      };
    in
    {
      dolphin = prev.symlinkJoin {
        name = "dolphin-wrapped";
        paths = [ kprev.dolphin ];
        nativeBuildInputs = [ prev.makeWrapper ];
        postBuild = ''
          rm $out/bin/dolphin
          makeWrapper ${kprev.dolphin}/bin/dolphin $out/bin/dolphin \
            --set-default XDG_CONFIG_DIRS /etc/xdg \
            --prefix XDG_CONFIG_DIRS : "${plasmaWorkspaceMenu}/etc/xdg" \
            --set-default XDG_DATA_DIRS /usr/local/share/:/usr/share/ \
            --prefix XDG_DATA_DIRS : "${gtk3}/share/gsettings-schemas/${gtk3.name}" \
            --run "${kprev.kservice}/bin/kbuildsycoca6 --noincremental ${plasmaWorkspaceMenu}/etc/xdg/menus/applications.menu"
        '';
      };
    }
  );
}
