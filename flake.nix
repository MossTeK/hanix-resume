{
  description = "Jacob Moss resume website as a HaNix application";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-24.11";

  outputs = { self, nixpkgs, ... }:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs { inherit system; };
      package = pkgs.writeShellApplication {
        name = "resume";
        runtimeInputs = [ pkgs.python3 ];
        text = ''exec python3 ${./server.py} --site ${./site} "$@"'';
      };
      iconPackage = pkgs.runCommand "hanix-resume-icon" { } ''
        install -Dm444 ${./assets/hanix-app.svg} "$out/share/hanix/icon.svg"
      '';
      lightIconPackage = pkgs.runCommand "hanix-resume-light-icon" { } ''
        install -Dm444 ${./assets/hanix-app-light.svg} "$out/share/hanix/icon.svg"
      '';
    in {
      packages.${system} = { default = package; hanixIcon = iconPackage; hanixIconLight = lightIconPackage; };
      nixosModules.default = ./module.nix;
      hanixApps.resume = {
        schemaVersion = 1;
        appId = "hanix.resume";
        instanceId = "resume";
        title = "Resume";
        description = "Public resume and professional profile.";
        icon = "/assets/apps/resume.svg";
        lightIcon = "/assets/apps/light/resume.svg";
        iconAsset = iconPackage;
        lightIconAsset = lightIconPackage;
        sourceRevision = if self ? rev then self.rev else if self ? dirtyRev then self.dirtyRev else "uncommitted";
        version = "0.1.1";
        systems = [ system ];
        capabilities = { web = true; sso = false; storage = false; vip = true; };
        module = self.nixosModules.default;
        inherit package;
        units = [ "resume.service" ];
        mainUnit = "resume.service";
        port = 8092;
        readiness = "http";
        readinessPath = "/health";
        startupTimeout = 20;
        shutdownTimeout = 10;
        resources = { cpuShares = 50; memoryBytes = 67108864; };
        dependencies = [ ];
        storage = [ ];
      };
      checks.${system}.application = pkgs.runCommand "hanix-resume-application" {
        nativeBuildInputs = [ pkgs.python3 ];
      } ''
        test -s ${./site}/index.html
        test -s ${iconPackage}/share/hanix/icon.svg
        test -s ${lightIconPackage}/share/hanix/icon.svg
        test -s ${./site}/favicon.svg
        test -s ${./site}/Jacob-Moss-Resume.html
        python3 -m py_compile ${./server.py}
        test -x ${package}/bin/resume
        touch $out
      '';
    };
}
