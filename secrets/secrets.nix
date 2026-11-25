let
  # Users
  soph-main = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIBjPFvYoD2YSwNJguumb6DJm4pLmQob257gSxgsrChaQ sophia@sophiah.gay";
  soph-work = "ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAACAQC3kL6zYFM19TI987keNBlY8TLyPeRezGlT0ONrcl4ZmsRxQ/UCYyzJryo0mBTcTjTHoLT1W4h2zJ4fhBesJhaHvLp0+KmspTNLr72Bzn3csYNvtW8hjyXnv7DxreZxSrgsthwmzR56oykvlT13MKXCgzitcOxY0+bMykWaAH1ob8/z29MX/U1u3zMAG7IAH8qagJAwAX8n2AhHVFe5zmTAbIlv0s/P/OWHBBPTwASWX1MHJpXu2X9M3F6eJbIvYbzrkfW7c1EnwSDyixyrD4Ih4u+AJ4sHh3OLCW5CyD6vIiqHsEwe1AWZtpFAG/1JoRaNeJ8vNGJrr5evY3JrIeZse7TRDNvqwrKbgLyZWiQfMvoNsqhU0qQOMw0affPzbSFZUk4Grh5p9shbnXbGxY55ZdusEeyeuEGBA5TpOcabnqX5tYJeFoA2zRIEfJzQpjhknl9Wdnehkn/4BsXstGdOu5D2eYPU6OCLPNbT0gFL45brnLbtTmI7GgwmOXPKb0wQ32tuK5G6DCyJgnJK3UVJPsIGBRQ4XsvHMSbag/6jaYrB1K1WCEs38j2cGj9LfEiKBPAAhM60f9+uObwDYELkiejFuFYJaYEvxa9z9jD6sxkvOYt7ZS7x8xMbXvcFDXwWbpe0ZGCNJW3tbCGLjTzLoVsUfnygkfoo9cnPtjdnew==";
  haizakura = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIP9w0D3XABhwPAIfMYTjdMM1v3ZmoyUjspObDOQo2Ymw Haizakura";

  deviceKeys = import ./deviceKeys.nix;

  mococo-pocket-id = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIOfAtVhjXx8EeX/s4pHPGf5K87rSJ404g+fBhYrzVHAh pocket-id.mococo.dev.sophiah.gay";
  mococo-dn42 = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIN2lfZhC1IsCjw2nlSUM7Q1z9L6MP1rEDg4gMgI3UXQb dn42.mococo.dev.sophiah.gay";
  mococo-prometheus = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIDVzNJFEV3vPHvYJqb2lOh4TWKvxsqT6K5skZFxQ5hBy prometheus.mococo.dev.sophiah.gay";

  # Groups
  developers = [
    deviceKeys.rikka
    soph-main
    deviceKeys.ayumu
  ];
  ex-machina = with deviceKeys; [
    emir-zwei
    emir-drei
    emir-vier
  ];
  servers = [ deviceKeys.mococo ] ++ ex-machina;
  users = [
    soph-main
    soph-work
  ];
  personal-devices = with deviceKeys; [
    rikka
    alice
    ayumu
  ];
  devices =
    servers
    ++ personal-devices
    ++ [
      deviceKeys.yuuna
      deviceKeys.kiara
    ];
  everyone = users ++ devices;
in
with deviceKeys;
{
  "secret1.age".publicKeys = everyone;
  "atuin-key.age".publicKeys = personal-devices ++ [
    soph-main
    soph-work
  ];

  "renovate-haizakura.id_ed25519.age".publicKeys = [
    microvm-xn--55q89qy6p
  ];
  "renovate-token.age".publicKeys = [
    microvm-xn--55q89qy6p
  ];
  "renovate-gh-token.age".publicKeys = [
    microvm-xn--55q89qy6p
  ];

  "skeb-scraper.env.age".publicKeys = developers ++ [ kiara ];

  # Pocket id
  "pocketid-encryptionkey.age".publicKeys = [ mococo-pocket-id ];
  "pocketid-maxmind.age".publicKeys = [ mococo-pocket-id ];
  "pocketid-smtppassword.age".publicKeys = [ mococo-pocket-id ];
  # Dn42
  "dn42-wgpriv.age".publicKeys = [ mococo-dn42 ];
  # Prometheus
  "prometheus-oath2keyfile.age".publicKeys = [ mococo-prometheus ];

  "borg-meow.age".publicKeys = [
    deviceKeys.mococo
    soph-main
  ];

  "system-email-msmtprc.age".publicKeys = [
    ayumu
    mococo
  ];

  # Desktop things
  ## Pfp
  "face.png.age".publicKeys = devices;

  ## Wallpapers
  "immich-auth.yml.age".publicKeys = devices;
  "wallpaper-fallback.png.age".publicKeys = devices;
  "wallpaper-rikka.png.age".publicKeys = developers ++ [ rikka ];
  "wallpaper-rikka-dark.png.age".publicKeys = developers ++ [ rikka ];
  "wallpaper-alice.png.age".publicKeys = developers ++ [ alice ];
  "wallpaper-alice-dark.png.age".publicKeys = developers ++ [ alice ];
  "wallpaper-ayumu.png.age".publicKeys = developers ++ [ ayumu ];
  "wallpaper-ayumu-dark.png.age".publicKeys = developers ++ [ ayumu ];

  # Isla
  "isla-alice-wgpriv.age".publicKeys = [ alice ];
  "isla-rikka-wgpriv.age".publicKeys = [ rikka ];
  "isla-kiara-wgpriv.age".publicKeys = [ kiara ];
  "isla-mococo-wgpriv.age".publicKeys = [ mococo ];
  "isla-ayumu-wgpriv.age".publicKeys = [ ayumu ];
  "isla-schwi-wgpriv.age".publicKeys = [ schwi ];
  "isla-emir-eins-wgpriv.age".publicKeys = [ emir-eins ];
  "isla-stats-wgpriv.age".publicKeys = [ microvm-stats-soph-zip ];
  "isla-mail-wgpriv.age".publicKeys = [ microvm-mail-soph-zip ];
  # Yuri
  "yuri-rikka-wgpriv.age".publicKeys = [ rikka ];

  # Microvm
  "microvm-77b20d53-938b-4de2-99df-2bd2bd63d751-oauth2keyfile.age".publicKeys = [ microvm-roboco ];
  "microvm-77b20d53-938b-4de2-99df-2bd2bd63d751-cookiesecret.age".publicKeys = [ microvm-roboco ];
  "microvm-49755caf-2105-4e02-b4b3-73208447522f-oauth2keyfile.age".publicKeys = [
    microvm-stats-soph-zip
  ];
  "microvm-49755caf-2105-4e02-b4b3-73208447522f-cookiesecret.age".publicKeys = [
    microvm-stats-soph-zip
  ];
  "microvm-2a5f8e55-f6f6-4583-bfd5-6d077eabbe42-oauth2keyfile.age".publicKeys = [
    microvm-stats-soph-zip
  ];
  "stats-grafana-secret-key.age".publicKeys = [ microvm-stats-soph-zip ];

  # ex-machina
  "ex-machina-garage-rpc-secret.age".publicKeys = ex-machina ++ developers;
  "ex-machina-s3-fullchain.pem.age".publicKeys = ex-machina;
  "ex-machina-s3-privkey.pem.age".publicKeys = ex-machina;
  "ex-machina-k2v-fullchain.pem.age".publicKeys = ex-machina;
  "ex-machina-k2v-privkey.pem.age".publicKeys = ex-machina;

  "mail-soph-zip-users.toml.age".publicKeys = [ microvm-mail-soph-zip ] ++ developers;

  "s3-ex-machina-access-key-fallback.age".publicKeys = everyone;
  "s3-ex-machina-key-id-fallback.age".publicKeys = everyone;
  "microvm-satou-hina-attic.env.age".publicKeys = [
    microvm-satou-hina
  ]
  ++ developers;

  # ./atticadm make-token --sub soph-developer --validity "5y" --pull "soph-*" --push "soph-*" --delete "soph-*" --create-cache "soph-*" --configure-cache "soph-*" --configure-cache-retention "soph-*" --destroy-cache "soph-*" -f /nix/store/ns6aal6l59z6a5zzlv7wrjj4mm5cv9x6-checked-attic-server.toml
  "attic-soph-rw.age".publicKeys = developers;
  # ./atticadm make-token --sub soph-ro --validity "5y" --pull "soph-*" -f /nix/store/ns6aal6l59z6a5zzlv7wrjj4mm5cv9x6-checked-attic-server.toml
  "attic-soph-ro.age".publicKeys = developers;
}
