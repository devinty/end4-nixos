
#!/usr/bin/env python3

import json
import re
import subprocess
import sys
import tempfile
from pathlib import Path


def replace_once(text, pattern, replacement):
    result, count = re.subn(
        pattern,
        replacement if callable(replacement) else lambda _: replacement,
        text,
        flags=re.MULTILINE,
    )

    if count != 1:
        raise RuntimeError(
            f"Expected one match, found {count}: {pattern}"
        )

    return result


def make_patch(root, changes, output):
    with tempfile.TemporaryDirectory() as directory:
        temp = Path(directory)

        subprocess.run(
            ["git", "init", "-q", str(temp)],
            check=True,
        )

        for relative, transform in changes:
            before = (root / relative).read_text()
            after = transform(before)

            if before == after:
                raise RuntimeError(f"No changes: {relative}")

            destination = temp / relative
            destination.parent.mkdir(parents=True, exist_ok=True)
            destination.write_text(before)

            subprocess.run(
                ["git", "-C", str(temp), "add", "-f", relative],
                check=True,
            )

            destination.write_text(after)
            print(f"[OK] {relative}")

        patch = subprocess.check_output([
            "git", "-C", str(temp),
            "diff", "--no-ext-diff", "--binary",
        ])

        Path(output).write_bytes(patch)
        print(f"[CREATED] {output}")


def fix_wallpaper(text):
    text = replace_once(
        text,
        r"(?s)^ {20}action2=\$\(notify-send.*?^ {20}fi\n",
        """                    notify-send \\
                        -a "Wallpaper switcher" \\
                        "Upscayl is not installed" \\
                        "Add Upscayl to your NixOS configuration."
""",
    )

    text = replace_once(
        text,
        r"(?s)^ {12}if \[ \$\{#missing_deps\[@\]\} -gt 0 \]; then.*?^ {12}fi\n",
        """            if [ ${#missing_deps[@]} -gt 0 ]; then
                notify-send \\
                    -a "Wallpaper switcher" \\
                    "Missing video wallpaper dependencies" \\
                    "Add these packages to your NixOS configuration: ${missing_deps[*]}"
                exit 1
            fi
""",
    )

    return text.replace(
        "#!/bin/bash", "#!/usr/bin/env bash"
    )


def fix_preset_sharing(text):
    return replace_once(
        text,
        r"(?s)^install_gh\(\) \{.*?^\}",
        """install_gh() {
    say "GitHub CLI is missing."
    note "Add pkgs.gh to your NixOS or Home Manager configuration."
    finish 1
}""",
    )


def fix_package_count(text):
    command = (
        'set -o pipefail; '
        'if count=$(nix-store --query --requisites '
        '/run/current-system 2>/dev/null | wc -l); then '
        'echo "$count system store paths"; '
        'else echo "N/A"; fi'
    )

    return replace_once(
        text,
        r'^([ \t]*)command: \["bash", "-c", "pacman_count=.*$',
        lambda match: match.group(1) + "command: "
        + json.dumps(["bash", "-c", command]),
    )


def fix_updates(text):
    return """pragma Singleton

import QtQuick
import Quickshell

Singleton {
    id: root

    // Flake-based update counting is not implemented.
    readonly property bool available: false
    readonly property bool checking: false
    readonly property int count: 0

    readonly property bool updateAdvised: false
    readonly property bool updateStronglyAdvised: false

    function load() {}
    function refresh() {}
}
"""


def fix_update_widget(text):
    text = replace_once(
        text,
        r"(?s)^    onClicked: \(mouse\) => \{.*?^    \}",
        """    onClicked: (mouse) => {
        if (mouse.button === Qt.LeftButton) {
            updateProc.running = true
        } else if (mouse.button === Qt.RightButton) {
            Quickshell.execDetached([
                "notify-send",
                "NixOS updates",
                "Automatic update counting is unavailable."
            ])
        }
    }""",
    )

    text = replace_once(
        text,
        r"(?s)^    Process \{\s+id: updateProc.*?^    \}",
        """    Process {
        id: updateProc
        command: ["kitty", "--hold", "end4-update"]
    }""",
    )

    text = replace_once(
        text,
        r"(?s)^    Timer \{\s+id: notifyTimer.*?^    \}\n",
        "",
    )

    return replace_once(
        text,
        r"text: Updates\.count",
        'text: Updates.available ? String(Updates.count) : "—"',
    )


def fix_session_warnings(text):
    command = (
        "pgrep -x 'nixos-rebuild|nix-build|nix-env|nix' "
        ">/dev/null"
    )

    return replace_once(
        text,
        r'^([ \t]*)command: \["bash", "-c", "pidof yay.*$',
        lambda match: match.group(1) + "command: "
        + json.dumps(["bash", "-c", command]),
    )


def fix_original_updater(text):
    return replace_once(
        text,
        r'property string update: "end4-update"',
        'property string update: "kitty --hold end4-update"',
    )


original = Path(sys.argv[1])
pc = Path(sys.argv[2])

make_patch(
    original,
    [
        (
            "dots/.config/hypr/custom/scripts/"
            "__restore_video_wallpaper.sh",
            lambda text: replace_once(
                text,
                r"^#!/bin/bash$",
                "#!/usr/bin/env bash",
            ),
        ),
        (
            "dots/.config/quickshell/ii/modules/common/Config.qml",
            fix_original_updater,
        ),
    ],
    "patches/end4-runtime.patch",
)

make_patch(
    pc,
    [
        ("scripts/colors/switchwall.sh", fix_wallpaper),
        ("scripts/preset_share_setup.sh", fix_preset_sharing),
        ("services/SystemInfo.qml", fix_package_count),
        ("services/Updates.qml", fix_updates),
        ("modules/ii/bar/UpdatesCount.qml", fix_update_widget),
        ("services/SessionWarnings.qml", fix_session_warnings),
    ],
    "patches/end4-pc-runtime.patch",
)
