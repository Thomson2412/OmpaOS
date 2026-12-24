let
  # Who may log in remotely over SSH.
  sshKeys = [
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIFNd1w2pyKWhM98tDYlCqyh5FoJ8TKlQ1L8PafULjaV0"
  ];
in
{
  users.users.oma = {
    isNormalUser = true;
    description = "Oma";
    extraGroups = [
      "networkmanager"
      "wheel" # sudo
    ];
    # Only used when the account is first created. Change it after installing.
    initialPassword = "changeme";
    openssh.authorizedKeys.keys = sshKeys;
  };

  # For `nixos-rebuild --target-host`, see README.
  users.users.root.openssh.authorizedKeys.keys = sshKeys;
}
