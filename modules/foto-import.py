"""Copy new photos and videos from a memory card to
Afbeeldingen/YEAR/YEAR-MONTH. Afterwards it can remove them from the card,
but only if asked, and only photos with an identical copy on the computer."""

import filecmp
import os
import shutil
import subprocess
import sys
from datetime import datetime
from pathlib import Path

TITLE = "Foto's importeren"
EXTENSIONS = set(
    ".jpg .jpeg .heic .heif .png .gif .webp .dng .cr2 .cr3 .nef .arw .orf "
    ".rw2 .raf .mp4 .mov .m4v .avi .3gp .mts".split()
)


def dialog(kind, text, *options):
    """Returns "ok", the label of an extra button, or None."""
    command = ["zenity", kind, "--title", TITLE, "--width=400", "--text", text]
    result = subprocess.run([*command, *options], stdout=subprocess.PIPE, text=True)
    return result.stdout.strip() or ("ok" if result.returncode == 0 else None)


class Progress:
    def __init__(self):
        self.window = subprocess.Popen(
            ["zenity", "--progress", "--auto-close", "--title", TITLE, "--width=400"],
            stdin=subprocess.PIPE,
            text=True,
        )

    def show(self, percent, text):
        """Fails with BrokenPipeError once the window is closed."""
        print(f"{percent}\n# {text}", file=self.window.stdin, flush=True)

    def each(self, items, text):
        for i, item in enumerate(items):
            self.show(i * 99 // len(items), f"{text} {i + 1} van {len(items)}")
            yield item

    def done(self):
        self.show(100, "Klaar")
        self.window.stdin.close()
        self.window.wait()


def find_photos(roots):
    """All photos in DCIM folders, or None if there is no such folder."""
    photos = None
    for root in roots:
        for folder, subfolders, names in os.walk(root):
            subfolders[:] = [d for d in subfolders if not d.startswith(".")]
            parts = Path(folder).relative_to(root).parts
            if "DCIM" not in map(str.upper, parts):
                if len(parts) >= 5:
                    subfolders.clear()  # don't search a whole USB disk
                continue
            photos = photos or []
            photos += [
                Path(folder, name)
                for name in names
                if not name.startswith(".")
                and Path(name).suffix.lower() in EXTENSIONS
            ]
    return photos


def copy_photo(source, pictures):
    """Returns the copy on the computer, and whether it is new."""
    info = source.stat()
    taken = datetime.fromtimestamp(info.st_mtime)
    # Some cameras store no date, which shows up as 1970.
    folder = pictures / (f"{taken:%Y/%Y-%m}" if taken.year >= 1990 else "Onbekend")
    folder.mkdir(parents=True, exist_ok=True)

    # Same name and size: already imported. Same name only: another photo.
    target = folder / source.name
    number = 1
    while target.exists():
        if target.stat().st_size == info.st_size:
            return target, False
        target = folder / f"{source.stem}-{number}{source.suffix}"
        number += 1

    # Copy under a temporary name, so that a half photo is never kept.
    partial = folder / ".foto-import.part"
    try:
        shutil.copyfile(source, partial)
        if partial.stat().st_size != info.st_size:
            raise OSError(f"incomplete copy of {source}")
        os.utime(partial, (info.st_mtime, info.st_mtime))
        partial.rename(target)
    finally:
        partial.unlink(missing_ok=True)
    return target, True


def remove_photos(imported):
    """Removes photos from the card, if the copy is really identical."""
    if not dialog(
        "--question",
        "Weet je het zeker?\n\nDe foto's en video's die op de computer staan, "
        "worden van de kaart verwijderd.",
        "--ok-label=Verwijderen",
        "--cancel-label=Niet verwijderen",
        "--default-cancel",
    ):
        return

    os.sync()  # make sure the copies are really on the disk
    removed = 0
    progress = Progress()
    for source, copy in progress.each(imported, "Verwijderen: foto"):
        try:
            if filecmp.cmp(source, copy, shallow=False):
                source.unlink()
                removed += 1
        except OSError as error:
            print(error, file=sys.stderr)
    progress.done()

    text = f"Van de kaart verwijderd: {removed}"
    if removed < len(imported):
        text += f"\nBlijven staan: {len(imported) - removed}"
    dialog("--info", text)


def main():
    pictures = Path(
        subprocess.check_output(["xdg-user-dir", "PICTURES"], text=True).strip()
    )
    progress = Progress()
    progress.show(0, "Geheugenkaart zoeken...")
    # Folders to search can be given as arguments, for testing.
    roots = sys.argv[1:] or [f"/run/media/{os.environ['USER']}"]
    photos = find_photos(roots)

    imported = []
    new = failed = 0
    for photo in progress.each(photos or [], "Foto"):
        try:
            copy, is_new = copy_photo(photo, pictures)
            imported.append((photo, copy))
            new += is_new
        except OSError as error:
            print(error, file=sys.stderr)
            failed += 1
    progress.done()

    if photos is None:
        dialog(
            "--warning",
            "Geen geheugenkaart met foto's gevonden.\n\nDoe de kaart in de computer, "
            "wacht even en probeer het opnieuw.",
        )
        return
    if failed:
        dialog(
            "--warning",
            f"Nieuwe foto's en video's: {new}\nNiet gelukt: {failed}\n\n"
            "Laat de foto's op de kaart staan en probeer het opnieuw.",
        )
        return

    remove = "Van kaart verwijderen..."
    choice = dialog(
        "--question",
        f"Klaar! Nieuwe foto's en video's: {new}"
        if new
        else "Er waren geen nieuwe foto's.",
        "--ok-label=Foto's bekijken",
        "--cancel-label=Sluiten",
        *([f"--extra-button={remove}"] if imported else []),
    )
    if choice == remove:
        remove_photos(imported)
    elif choice:
        subprocess.run(["xdg-open", pictures])


try:
    main()
except BrokenPipeError:
    dialog("--info", "Gestopt. Je kunt het altijd opnieuw proberen.")
