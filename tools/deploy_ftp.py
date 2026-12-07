import ftplib
import posixpath
import unicodedata
from pathlib import Path
from urllib.parse import urlparse


PROJECT_ROOT = Path(__file__).parents[1]
CREDENTIALS_PATH = PROJECT_ROOT / "ftp.txt"
LOCAL_BUILD_DIR = PROJECT_ROOT / "build" / "web"
APACHE_CONFIG_PATH = PROJECT_ROOT / "web" / ".htaccess"
REMOTE_DIR = "/public_html/hinos"


def normalize_key(value: str) -> str:
    decomposed = unicodedata.normalize("NFD", value.strip().lower())
    return "".join(char for char in decomposed if not unicodedata.combining(char))


def load_credentials() -> tuple[str, str, str]:
    values: dict[str, str] = {}
    for raw_line in CREDENTIALS_PATH.read_text(encoding="utf-8-sig").splitlines():
        line = raw_line.strip()
        if not line or line.startswith("#"):
            continue
        separator = "=" if "=" in line else ":"
        key, value = line.split(separator, 1)
        values[normalize_key(key)] = value.strip()

    raw_host = values.get("host", "")
    parsed = urlparse(raw_host if "://" in raw_host else f"//{raw_host}")
    host = parsed.hostname or parsed.path.split("/", 1)[0]
    username = values.get("usuario", "")
    password = values.get("senha", "")
    if not host or not username or not password:
        raise ValueError("ftp.txt precisa conter host, usuário e senha.")
    return host, username, password


def list_entries(ftp: ftplib.FTP) -> list[tuple[str, str]]:
    try:
        return [
            (name, facts.get("type", ""))
            for name, facts in ftp.mlsd(facts=["type"])
            if name not in {".", ".."}
        ]
    except ftplib.error_perm:
        entries = []
        for name in ftp.nlst():
            leaf = posixpath.basename(name.rstrip("/"))
            if leaf not in {"", ".", ".."}:
                entries.append((leaf, ""))
        return entries


def remove_contents(ftp: ftplib.FTP) -> int:
    removed = 0
    for name, entry_type in list_entries(ftp):
        if entry_type == "dir":
            ftp.cwd(name)
            removed += remove_contents(ftp)
            ftp.cwd("..")
            ftp.rmd(name)
            removed += 1
            continue

        try:
            ftp.delete(name)
            removed += 1
        except ftplib.error_perm:
            ftp.cwd(name)
            removed += remove_contents(ftp)
            ftp.cwd("..")
            ftp.rmd(name)
            removed += 1
    return removed


def upload_directory(ftp: ftplib.FTP, local_dir: Path, progress: list[int]) -> None:
    for item in sorted(local_dir.iterdir(), key=lambda path: (path.is_file(), path.name)):
        if item.is_dir():
            ftp.mkd(item.name)
            ftp.cwd(item.name)
            upload_directory(ftp, item, progress)
            ftp.cwd("..")
            continue

        with item.open("rb") as source:
            ftp.storbinary(f"STOR {item.name}", source, blocksize=256 * 1024)
        progress[0] += 1
        if progress[0] % 100 == 0:
            print(f"UPLOAD_PROGRESS files={progress[0]}", flush=True)


def count_remote_files(ftp: ftplib.FTP) -> int:
    count = 0
    for name, entry_type in list_entries(ftp):
        if entry_type == "dir":
            ftp.cwd(name)
            count += count_remote_files(ftp)
            ftp.cwd("..")
        elif entry_type == "file":
            count += 1
        else:
            try:
                ftp.size(name)
                count += 1
            except ftplib.all_errors:
                ftp.cwd(name)
                count += count_remote_files(ftp)
                ftp.cwd("..")
    return count


def main() -> None:
    if REMOTE_DIR != "/public_html/hinos":
        raise RuntimeError("Destino remoto inesperado; publicação cancelada.")
    index_path = LOCAL_BUILD_DIR / "index.html"
    if not index_path.is_file():
        raise FileNotFoundError("Pacote Web não encontrado em build/web.")
    if '<base href="/">' not in index_path.read_text(encoding="utf-8"):
        raise RuntimeError("O pacote Web não foi gerado para a raiz do subdomínio.")

    (LOCAL_BUILD_DIR / ".htaccess").write_bytes(APACHE_CONFIG_PATH.read_bytes())

    local_files = [path for path in LOCAL_BUILD_DIR.rglob("*") if path.is_file()]
    local_bytes = sum(path.stat().st_size for path in local_files)
    host, username, password = load_credentials()

    print(
        f"LOCAL_READY files={len(local_files)} bytes={local_bytes} target={REMOTE_DIR}",
        flush=True,
    )
    with ftplib.FTP(host, timeout=60) as ftp:
        ftp.login(username, password)
        ftp.set_pasv(True)
        ftp.cwd(REMOTE_DIR)
        if ftp.pwd().rstrip("/") != REMOTE_DIR:
            raise RuntimeError(f"Diretório remoto inesperado: {ftp.pwd()}")

        removed = remove_contents(ftp)
        print(f"REMOTE_CLEARED entries={removed}", flush=True)

        progress = [0]
        upload_directory(ftp, LOCAL_BUILD_DIR, progress)
        ftp.cwd(REMOTE_DIR)
        remote_files = count_remote_files(ftp)
        if remote_files != len(local_files):
            raise RuntimeError(
                f"Quantidade remota divergente: local={len(local_files)} remoto={remote_files}"
            )
        print(f"DEPLOY_OK files={remote_files}", flush=True)


if __name__ == "__main__":
    main()
