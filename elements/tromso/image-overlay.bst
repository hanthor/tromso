kind: manual
description: Image overlay payload vendored from ublue-os/aurora system_files/shared (functional files only)

sources:
- kind: git_repo
  url: github:ublue-os/aurora.git
  track: main
  ref: stable-20261117.1-59-g3d0e06619fe3a37f50a4adfd737455a2496f12b7

depends:
- freedesktop-sdk.bst:public-stacks/runtime-minimal.bst

# The artwork guard below uses `find`, but `manual` elements build in a
# minimal sandbox without findutils (nightly multi-runner red since
# 2026-09-26: `sh: find: command not found`, exit 127). Same pattern as
# elements/kde-linux-deps/microcode.bst.
build-depends:
- freedesktop-sdk.bst:public-stacks/runtime-gnu.bst
- freedesktop-sdk.bst:components/findutils.bst

variables:
  strip-binaries: ""

config:
  install-commands:
  # Artwork guard. This element tracks ublue-os/aurora's main branch and
  # track-bst-sources.yml automerges ref bumps, so an upstream commit could
  # otherwise re-introduce Aurora artwork into the image without review
  # (tuna-os/tromso#300). Drop any image assets before staging; only functional
  # files are wanted from this payload.
  - |
    find system_files -type f \( \
        -iname '*.png' -o -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.jxl' \
        -o -iname '*.svg' -o -iname '*.svgz' -o -iname '*.webp' -o -iname '*.gif' \
      \) -print -delete
  - |
    if [ -d system_files/shared/usr ]; then
      cp -r system_files/shared/usr/./ "%{install-root}%{prefix}/"
    fi
    if [ -d system_files/shared/etc ]; then
      mkdir -p "%{install-root}%{sysconfdir}"
      cp -r system_files/shared/etc/./ "%{install-root}%{sysconfdir}/"
    fi
  # Aurora's bootc install config is not Tromso's: elements/oci/integration/
  # bootc-config.bst owns /usr/lib/bootc/install. Aurora's 20-aurora.toml sets
  # `enforce-container-sigpolicy`, which the bootc that Tromso ships (v1.15.1)
  # rejects, so every `bootc install` from the image fails to parse its config
  # (tunaOS run 46584398102).
  - rm -f "%{install-root}%{prefix}/lib/bootc/install/20-aurora.toml"
  - "%{install-extra}"
