"""Validate project image paths for review in the current Codex session."""

import argparse
import stat
import sys
from pathlib import Path, PureWindowsPath


PROJECT_ROOT = Path(__file__).resolve().parent


def resolve_image_path(image_path):
    relative = PureWindowsPath(image_path)
    if relative.anchor or ".." in relative.parts or ":" in str(relative):
        raise ValueError("Use a project-relative image path without parent traversal")

    # Reject links before following any directory, including Windows junctions.
    candidate = PROJECT_ROOT
    for part in relative.parts:
        if part.endswith((" ", ".")):
            raise ValueError("Invalid Windows path component")
        candidate = candidate / part
        info = candidate.lstat()
        attributes = getattr(info, "st_file_attributes", 0)
        if stat.S_ISLNK(info.st_mode) or attributes & stat.FILE_ATTRIBUTE_REPARSE_POINT:
            raise ValueError("Linked image paths are not allowed")

    resolved = candidate.resolve(strict=True)
    if PROJECT_ROOT not in resolved.parents or not resolved.is_file():
        raise ValueError("Expected a regular file inside the project")
    if info.st_nlink != 1:
        raise ValueError("Hard-linked image paths are not allowed")
    return resolved


def see(image_path):
    """Old callers must not treat a path or status message as an observation."""
    resolve_image_path(image_path)
    raise RuntimeError("Open the image in Codex with view_image for native visual review.")


def list_paths(image_paths):
    """Print verified paths for the session tool, reporting missing files separately."""
    status = 0
    for image_path in image_paths:
        try:
            print(resolve_image_path(image_path))
        except (OSError, RuntimeError, TypeError, ValueError) as error:
            print(f"{image_path}: {error}", file=sys.stderr)
            status = 1
    return status


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("command", choices=("paths", "see"))
    parser.add_argument("images", nargs="+", help="Project-relative image paths")
    args = parser.parse_args()
    if args.command == "see":
        parser.error("Use paths to validate the file, then open it in Codex with view_image.")
    return list_paths(args.images)


if __name__ == "__main__":
    sys.exit(main())
