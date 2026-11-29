kind: stack

depends:
# Custom versions of os-release and useradd — must come BEFORE kde/deps.bst
- oci/integration/os-release.bst
- freedesktop-sdk.bst:vm/config/useradd-ostree.bst
- freedesktop-sdk.bst:components/composefs.bst
- kde/deps.bst

# bash and coreutils: freedesktop-sdk 26.08 runtime-minimal has neither, and the
# compose integration commands (ln, rm, ...) need them in the sandbox
- freedesktop-sdk.bst:public-stacks/runtime-gnu.bst
- freedesktop-sdk.bst:components/findutils.bst
- freedesktop-sdk.bst:components/grep.bst
- freedesktop-sdk.bst:components/sed.bst

# OS-related config (reused from gnomeos, not KDE-specific)
- kde-linux-system/fwupd-efi-signed-maybe.bst
- kde-linux-system/import-deployment-pub-key.bst
- kde-linux-system/public-keys.bst
- kde-linux-system/reload-sysext.bst
- kde-linux-system/replace-signed-systemd-boot.bst
- kde-linux-system/systemd-pcrlock-workaround.bst

# Add the kernel
- freedesktop-sdk.bst:components/linux.bst
- freedesktop-sdk.bst:components/linux-firmware.bst
- freedesktop-sdk.bst:components/systemd.bst
- freedesktop-sdk.bst:bootstrap/libselinux.bst
- kde-linux-system/initramfs/signed-modules.bst
- oci/initramfs.bst

# bootc for image-based updates
- kde-linux-deps/bootc.bst
- oci/integration/bootc-config.bst
- freedesktop-sdk.bst:components/ostree.bst
- freedesktop-sdk.bst:components/composefs.bst

- oci/integration/lvm2-enable-activation.bst

public:
  bst:
    integration-commands:
    - mkdir -p /boot
    - mkdir -p /sysroot
    - mkdir -p /sysroot/ostree
    - ln -s sysroot/ostree ostree

    - rm --verbose --recursive --force /root
    - mkdir -p /var/home
    - mkdir -p /var/roothome
    - mkdir -p /var/opt
    - mkdir -p /var/mnt

    - ln -s /var/home /home
    - ln -s /var/roothome /root
    - ln -s /var/opt /opt
    - ln -s /var/mnt /mnt

    - touch /etc/machine-id
    # Remove non-module files that make depmod interpret their names as kernel versions.
    - sh -c 'for f in /lib/modules/*/*.json /lib/modules/*/*.so /lib/modules/*/*.a; do rm -f "$f"; done'
    # Restore sudo's setuid bit in the final composed image.
    - chmod u+s /usr/bin/sudo || true
    # No setcap here. Integration commands run in BuildStream's sandbox, which
    # cannot write security.capability xattrs, so `setcap` exits 1 and fails
    # every compose element that stages this stack (filesystem.bst,
    # tromso-runtime.bst). kwin_wayland's cap_sys_nice is applied instead in
    # the OCI assembly scripts (oci/kde-linux/image.bst, oci/tromso.bst), which
    # run under freedesktop-sdk's fakecap LD_PRELOAD; build-oci then writes the
    # capability into the layer tar as a SCHILY.xattr header.
