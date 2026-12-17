{
  imports = [
    ./hardware-configuration.nix
    ../../nixos/common.nix
    ../../nixos/desktop.nix
  ];

  # Keep the machine online as a server, including when idle or the lid closes.
  services.logind.settings.Login = {
    IdleAction = "ignore";
    HandleLidSwitch = "ignore";
    HandleLidSwitchDocked = "ignore";
    HandleLidSwitchExternalPower = "ignore";
    HandleSuspendKey = "ignore";
    HandleSuspendKeyLongPress = "ignore";
    HandleHibernateKey = "ignore";
    HandleHibernateKeyLongPress = "ignore";
  };

  systemd.sleep.settings.Sleep = {
    AllowSuspend = "no";
    AllowHibernation = "no";
    AllowHybridSleep = "no";
    AllowSuspendThenHibernate = "no";
  };

  # systemd-sleep.conf configures sleep implementations but does not block a
  # desktop session from explicitly starting suspend.target. Do not install the
  # sleep units at all so requests from GNOME fail closed on this server.
  systemd.suppressedSystemUnits = [
    "hibernate.target"
    "hybrid-sleep.target"
    "sleep.target"
    "suspend-then-hibernate.target"
    "suspend.target"
    "systemd-hibernate.service"
    "systemd-hybrid-sleep.service"
    "systemd-suspend-then-hibernate.service"
    "systemd-suspend.service"
  ];
}
