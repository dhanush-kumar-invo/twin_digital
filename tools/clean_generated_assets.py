"""Remove only regenerated Godot PNG import sidecars and imported asset cache."""

from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
DOCS = (ROOT / "docs").resolve()
CONTENT = (ROOT / "content").resolve()
IMPORT_CACHE = (ROOT / ".godot" / "imported").resolve()


def contained(path: Path, parent: Path) -> bool:
    return path == parent or parent in path.parents


def main() -> int:
    if not contained(DOCS, ROOT) or not contained(CONTENT, ROOT) or not contained(IMPORT_CACHE, ROOT):
        raise RuntimeError("Generated cleanup targets must stay inside the repository")
    sidecars = [p for parent in (DOCS, CONTENT) for p in parent.rglob("*.png.import") if p.is_file()]
    cache_files = [p for p in IMPORT_CACHE.rglob("*") if p.is_file()]
    cache_bytes = sum(p.stat().st_size for p in cache_files)
    print(f"DOC_PNG_SIDECARS_BEFORE={len(sidecars)}")
    print(f"IMPORTED_CACHE_BEFORE_FILES={len(cache_files)} BYTES={cache_bytes}")
    for path in sidecars + cache_files:
        resolved = path.resolve()
        allowed_parent = DOCS if contained(resolved, DOCS) else CONTENT if contained(resolved, CONTENT) else IMPORT_CACHE
        if not contained(resolved, allowed_parent):
            raise RuntimeError(f"Refusing path outside generated folders: {resolved}")
        resolved.unlink()
    print("REMOVED=PNG import sidecars under docs/ and content/ plus files under .godot/imported/")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
