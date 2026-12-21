{ config, lib, pkgs, ... }:

{
  # Aceleración de hardware y soporte 32-bit (Wine/Steam)
  hardware.graphics = {
    enable = true;
    enable32Bit = true;
    extraPackages = with pkgs; [
      intel-media-driver
      intel-vaapi-driver
      libva-vdpau-driver
      libvdpau-va-gl
      nvidia-vaapi-driver
    ];
  };

  # Driver de video X11/Wayland
  services.xserver.videoDrivers = [ "nvidia" ];

  hardware.nvidia = {
    modesetting.enable = true;
    open = false;
    nvidiaSettings = true;
    package = config.boot.kernelPackages.nvidiaPackages.production;

    # Gestión de energía adaptada para uso con monitor externo
    powerManagement = {
      enable = true;
      finegrained = false; # Desactivado: garantiza detección inmediata y estabilidad en monitor externo (HDMI)
    };

    # Configuración PRIME Offload (Intel iGPU + NVIDIA dGPU)
    prime = {
      offload = {
        enable = true;
        enableOffloadCmd = true;
      };
      intelBusId = "PCI:0@0:2:0";
      nvidiaBusId = "PCI:1@0:0:0";
    };
  };

  # Script prime-run para ejecutar aplicaciones con la gráfica dedicada
  environment.systemPackages = [
    (pkgs.writeShellScriptBin "prime-run" ''
      export __NV_PRIME_RENDER_OFFLOAD=1
      export __NV_PRIME_RENDER_OFFLOAD_PROVIDER=NVIDIA-G0
      export __GLX_VENDOR_LIBRARY_NAME=nvidia
      export __VK_LAYER_NV_optimus=NVIDIA_only
      exec "$@"
    '')
  ];

  # Workaround: nvidia-sleep.sh en 620.85.02 trae #!/bin/bash sin parchar y /bin/bash no existe en NixOS
  systemd.services =
    let
      nvidiaSleep = "${pkgs.bash}/bin/bash ${config.hardware.nvidia.package}/bin/nvidia-sleep.sh";
    in
    {
      nvidia-suspend.serviceConfig.ExecStart = lib.mkForce "${nvidiaSleep} suspend";
      nvidia-resume.serviceConfig.ExecStart = lib.mkForce "${nvidiaSleep} resume";
      nvidia-hibernate.serviceConfig.ExecStart = lib.mkForce "${nvidiaSleep} hibernate";
    };
}
