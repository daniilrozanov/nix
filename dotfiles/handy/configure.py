"""Apply Nix-managed preferences, restarting Handy only when settings change."""

import copy
import json
import os
from pathlib import Path
import select
import shutil
import signal
import subprocess
import sys
import tempfile


def merge(document, patch):
    document = copy.deepcopy(document)
    settings = document.setdefault("settings", {})
    for key, value in patch.items():
        if isinstance(value, dict):
            settings.setdefault(key, {}).update(value)
        elif isinstance(value, list):
            existing = settings.setdefault(key, [])
            for entry in value:
                match = next((item for item in existing if item["id"] == entry["id"]), None)
                if match is None:
                    existing.append(entry)
                else:
                    match.update(entry)
        else:
            settings[key] = value
    return document


def load(store):
    return json.loads(store.read_text()) if store.exists() else {"settings": {}}


def stop_handy():
    running = subprocess.run(
        ["pgrep", "-u", str(os.getuid()), "-x", r"handy|\.handy-wrapped"],
        capture_output=True,
        text=True,
    )
    if running.returncode not in (0, 1):
        sys.exit("Could not check whether Handy is running; settings were not changed.")
    for value in running.stdout.split():
        pid = int(value)
        try:
            fd = os.pidfd_open(pid)
        except ProcessLookupError:
            continue
        try:
            try:
                os.kill(pid, signal.SIGTERM)
            except ProcessLookupError:
                continue
            ready, _, _ = select.select([fd], [], [], 15)
            if not ready:
                sys.exit("Handy did not exit; settings were not changed.")
        finally:
            os.close(fd)
    return bool(running.stdout.strip())


def configure(store, patch):
    # Read again after Handy exits, in case it saved preferences on shutdown.
    document = merge(load(store), patch)
    store.parent.mkdir(parents=True, exist_ok=True)

    # Keep the first pre-translation backup; include neither it nor API keys in Nix.
    backup = store.with_suffix(".json.before-translation")
    if store.exists() and not backup.exists():
        shutil.copy2(store, backup)
        backup.chmod(0o600)
    temporary = None
    try:
        with tempfile.NamedTemporaryFile(mode="w", dir=store.parent, delete=False) as output:
            temporary = Path(output.name)
            json.dump(document, output, ensure_ascii=False, indent=2)
            output.write("\n")
        temporary.replace(store)
    finally:
        if temporary is not None:
            temporary.unlink(missing_ok=True)
    print("Applied Nix-managed Handy translation settings.")


def main():
    data_home = Path(os.environ.get("XDG_DATA_HOME", Path.home() / ".local/share"))
    store = data_home / "com.pais.handy/settings_store.json"
    patch = json.loads(Path(sys.argv[1]).read_text())
    document = load(store)
    if merge(document, patch) == document:
        print("Handy translation settings are already up to date.")
        return
    restart = stop_handy()
    try:
        configure(store, patch)
    finally:
        if restart:
            subprocess.Popen(
                ["handy", "--start-hidden"],
                stdin=subprocess.DEVNULL,
                stdout=subprocess.DEVNULL,
                stderr=subprocess.DEVNULL,
                start_new_session=True,
            )


if __name__ == "__main__":
    main()
