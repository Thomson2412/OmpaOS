{
  # Run `sudo tailscale up` once after installing.
  services.tailscale = {
    enable = true;
    openFirewall = true;
  };

  # Keys only, so the desktop password can't be used over the network.
  services.openssh = {
    enable = true;
    settings = {
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;
      PermitRootLogin = "prohibit-password"; # keys only
    };
  };
}
