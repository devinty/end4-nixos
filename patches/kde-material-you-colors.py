
from pathlib import Path
import sysconfig

path = (
    Path(sysconfig.get_path("purelib"))
    / "kde_material_you_colors"
    / "apply_themes.py"
)

original = """    if needs_kwin_reload is True:
        kwin_utils.reload()
"""

patched = """    if needs_kwin_reload is True:
        import dbus

        if dbus.SessionBus().name_has_owner("org.kde.KWin"):
            kwin_utils.reload()
"""

text = path.read_text()

if patched in text:
    print("[OK] KWin compatibility patch already applied")
elif text.count(original) == 1:
    updated = text.replace(original, patched)
    compile(updated, str(path), "exec")
    path.write_text(updated)
    print("[OK] KWin compatibility patch applied")
else:
    raise SystemExit(
        "[ERROR] Unexpected upstream source. Review patch."
    )

# Fix terminal width detection in non-interactive sessions.
path = (
    Path(sysconfig.get_path("purelib"))
    / "kde_material_you_colors"
    / "utils"
    / "utils.py"
)

original = 'columns = int(os.popen("stty size", "r").read().split()[1])'

patched = (
    'columns = __import__("shutil").get_terminal_size'
    '(fallback=(80, 24)).columns'
)

text = path.read_text()

if patched in text:
    print("[OK] Terminal width patch already applied")
elif text.count(original) == 1:
    updated = text.replace(original, patched)
    compile(updated, str(path), "exec")
    path.write_text(updated)
    print("[OK] Terminal width patch applied")
else:
    raise SystemExit("[ERROR] Unexpected terminal width code")
