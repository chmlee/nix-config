{
  lib,
  pkgs,
  config,
  ...
}:
let
  cfg = config.my.os.virt;
in
{
  options.my.os.virt = {
    enable = lib.mkEnableOption "Virtualization stack for VMs (libvirt/qemu + virt-manager), suitable for Windows";

    users = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [ ];
      example = [
        "alice"
        "bob"
      ];
      description = "Users to add to the 'kvm' and 'libvirtd' groups.";
    };

    tpm = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Enable swtpm integration for libvirt/QEMU (useful for Windows 11).";
    };

    trustVirbr0 = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Add 'virbr0' to networking.firewall.trustedInterfaces.";
    };

    persistence = {
      enable = lib.mkEnableOption "libvirt state persistence through impermanence";

      path = lib.mkOption {
        type = lib.types.str;
        default = "/persist";
        description = "Persistent storage root used for libvirt state.";
      };
    };
  };

  config = lib.mkIf cfg.enable (
    lib.mkMerge [
      {
        virtualisation.libvirtd = {
          enable = true;
          qemu = {
            package = pkgs.qemu_kvm;
            runAsRoot = false;
            swtpm.enable = cfg.tpm;
          };
        };

        programs.virt-manager.enable = true;

        environment.systemPackages =
          with pkgs;
          [
            virt-viewer
            spice
            spice-gtk
            spice-protocol
            virtio-win
          ]
          ++ lib.optionals cfg.tpm [ pkgs.swtpm ];

        virtualisation.spiceUSBRedirection.enable = true;

        users.users = lib.genAttrs cfg.users (u: {
          extraGroups = [
            "kvm"
            "libvirtd"
          ];
        });

        networking.firewall.trustedInterfaces = lib.mkIf cfg.trustVirbr0 [ "virbr0" ];
      }

      (lib.mkIf cfg.persistence.enable {
        environment.persistence.${cfg.persistence.path} = {
          directories = [
            "/var/lib/libvirt"
            "/etc/libvirt"
          ];
        };
      })
    ]
  );
}
