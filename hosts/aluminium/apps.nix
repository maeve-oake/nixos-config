{
  config,
  pkgs,
  ...
}:
{
  programs.teams-for-linux = {
    enable = true;
    settings.disablePinch = true;
    watchcat.enable = true;
  };

  programs.framework-privacy-bar.enable = true;

  age.secrets.exo365-upn = {
    owner = config.me.username;
  };

  environment.systemPackages = [
    (pkgs.writeShellApplication {
      name = "exo365";
      runtimeInputs = [
        pkgs.powershell
        (pkgs.writeShellScriptBin "xdg-open" ''
          exec microsoft-edge --profile-directory="Profile 3" "$@"
        '')
      ];
      text = ''
        upn=$(<"${config.age.secrets.exo365-upn.path}")
        # shellcheck disable=SC2016
        EXO365_UPN="$upn" exec pwsh -NoExit -Command '
          if (-not (Get-Module -ListAvailable ExchangeOnlineManagement)) {
            Install-Module ExchangeOnlineManagement -Scope CurrentUser -ErrorAction Stop
          }
          Connect-ExchangeOnline -UserPrincipalName $env:EXO365_UPN
        '
      '';
    })
  ];
}
