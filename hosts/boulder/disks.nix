{
  disko.devices = {
    disk = {
      # Phase 2: OS + Nix store on 1TB Sabrent Rocket 4.0
      # Leaves the 4TB WD_BLACK SN850X (old Ubuntu) completely untouched during initial install.
      primary = {
        device = "/dev/disk/by-id/nvme-Sabrent_Rocket_4.0_1TB_0385079C1C5D01174210";
        type = "disk";
        content = {
          type = "gpt";
          partitions = {
            ESP = {
              type = "EF00";
              size = "1G";
              content = {
                type = "filesystem";
                format = "vfat";
                mountpoint = "/boot";
                mountOptions = [ "umask=0077" ];
              };
            };
            root = {
              size = "100%";
              content = {
                type = "btrfs";
                extraArgs = [ "-f" ];
                subvolumes = {
                  "/root" = {
                    mountpoint = "/";
                    mountOptions = [
                      "compress=zstd"
                      "noatime"
                    ];
                  };
                  "/home" = {
                    mountpoint = "/home";
                    mountOptions = [
                      "compress=zstd"
                      "noatime"
                    ];
                  };
                  "/nix" = {
                    mountpoint = "/nix";
                    mountOptions = [
                      "compress=zstd"
                      "noatime"
                    ];
                  };
                };
              };
            };
          };
        };
      };

      # Phase 3 (uncomment after migrating data off Ubuntu and moving /home off primary):
      # home = {
      #   device = "/dev/disk/by-id/nvme-WD_BLACK_SN850X_4000GB_252269800837";
      #   type = "disk";
      #   content = {
      #     type = "gpt";
      #     partitions = {
      #       home = {
      #         size = "100%";
      #         content = {
      #           type = "btrfs";
      #           extraArgs = [ "-f" ];
      #           subvolumes = {
      #             "/home" = {
      #               mountpoint = "/home";
      #               mountOptions = [ "compress=zstd" "noatime" ];
      #             };
      #           };
      #         };
      #       };
      #     };
      #   };
      # };
    };
  };
}
