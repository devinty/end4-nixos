
#!/usr/bin/env bash

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
STATE="$HOME/.local/state/quickshell"
LOCK="$ROOT/requirements/end4-python.lock.txt"
PATCH="$ROOT/patches/kde-material-you-colors.py"

if [[ -z "${UV_PYTHON:-}" ]]; then
    echo "[ERROR] Run inside the end4-python Nix development shell."
    exit 1
fi

if [[ ! -x "$UV_PYTHON" ]]; then
    echo "[ERROR] Nix Python interpreter not found."
    exit 1
fi

export UV_PYTHON_DOWNLOADS=never
export UV_LINK_MODE=copy

mkdir -p "$STATE"

# Build separately without touching the working environment.
CANDIDATE="$(mktemp -d "$STATE/.venv-build-XXXXXXXX")"

echo "[1/6] Creating Python environment"

uv venv --python "$UV_PYTHON" "$CANDIDATE"

PYTHON="$CANDIDATE/bin/python"

echo "[2/6] Installing pinned build dependencies"

uv pip install --python "$PYTHON" \
    --constraint "$LOCK" \
    build setuptools setuptools-scm wheel \
    packaging meson meson-python \
    pyproject-hooks pyproject-metadata

echo "[3/6] Installing Cairo bindings"

uv pip install --python "$PYTHON" \
    --constraint "$LOCK" \
    pycairo

echo "[4/6] Installing locked dependencies"

uv pip install --python "$PYTHON" \
    --no-deps \
    --no-build-isolation-package dbus-python \
    --no-build-isolation-package pygobject \
    --requirement "$LOCK"

echo "[5/6] Applying compatibility patches"

"$PYTHON" "$PATCH"

echo "[6/6] Validating environment"

uv pip check --python "$PYTHON"

diff -u \
    <(sort "$LOCK") \
    <(uv pip freeze --python "$PYTHON" | sort)

end4-run "$PYTHON" - <<'PY'
import importlib

modules = [
    "dbus",
    "gi",
    "cairo",
    "cv2",
    "numpy",
    "PIL",
    "psutil",
    "pywayland",
    "requests",
    "materialyoucolor",
    "material_color_utilities",
    "kde_material_you_colors",
    "sass",
    "google.auth",
    "setproctitle",
]

for module in modules:
    importlib.import_module(module)
    print(f"[OK] {module}")

print("All Python import checks passed.")
PY

if [[ ! -e "$STATE/.venv" && ! -L "$STATE/.venv" ]]; then
    ln -s "$CANDIDATE" "$STATE/.venv"
    echo "[OK] New environment activated."
else
    echo "[OK] Existing environment preserved."
fi

echo
echo "Validated environment: $CANDIDATE"
echo "Current environment:   $STATE/.venv"
