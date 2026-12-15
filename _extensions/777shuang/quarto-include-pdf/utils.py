import hashlib
from pathlib import Path

def fast_hash_str(text: str) -> str:
    return hashlib.blake2b(text.encode("utf-8"), digest_size=4).hexdigest()

def check_file_update(old_path: Path, new_path: Path) -> bool:
    return new_path.is_file() and old_path.stat().st_mtime <= new_path.stat().st_mtime