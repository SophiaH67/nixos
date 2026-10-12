{ config, ... }: {
  services.keepalived = {
    enable = true;
    enableScriptSecurity = true;
    vrrpInstances.gateway = {
      interface = config.soph.ex-machina.primaryInterface;
      virtualIps = [
        {
          addr = "2a02:810d:6f87:5980::6:7/64";
        }
      ];
      virtualRouterId = 67;
    };
  };
}
