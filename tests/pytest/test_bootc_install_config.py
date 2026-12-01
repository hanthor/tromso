"""Tromso owns its bootc install config.

``elements/tromso/image-overlay.bst`` copies ublue-os/aurora's
``system_files/shared/usr`` into the image and tracks Aurora's main branch.
Aurora ships ``usr/lib/bootc/install/20-aurora.toml`` with
``enforce-container-sigpolicy = true``. The bootc that Tromso builds does not
know that key, so every ``bootc install`` from the image failed with a TOML
parse error (tunaOS run 46584398102). The overlay must drop Aurora's file;
``elements/oci/integration/bootc-config.bst`` writes Tromso's own.

Pure source inspection: stdlib only.
"""

from pathlib import Path

REPO = Path(__file__).resolve().parents[2]
OVERLAY = REPO / "elements" / "tromso" / "image-overlay.bst"


def test_overlay_drops_aurora_bootc_install_config():
    text = OVERLAY.read_text()
    copy = text.index("cp -r system_files/shared/usr/./")
    drop = text.index('rm -f "%{install-root}%{prefix}/lib/bootc/install/20-aurora.toml"')
    assert drop > copy, "remove 20-aurora.toml after the overlay copy, not before"
