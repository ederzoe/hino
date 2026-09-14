import json
import sqlite3
from pathlib import Path


PROJECT_ROOT = Path(__file__).parents[1]
DATABASE_PATH = PROJECT_ROOT / "assets" / "db" / "hinos.db"
OUTPUT_PATH = PROJECT_ROOT / "assets" / "db" / "hinos.json"


def export_hymns() -> None:
    with sqlite3.connect(DATABASE_PATH) as database:
        database.row_factory = sqlite3.Row
        hymns = []

        for hymn_row in database.execute(
            "SELECT Id, Titulo, Categoria, Ordem, TituloNormalizado "
            "FROM Hino ORDER BY Ordem, Id"
        ):
            hymn = dict(hymn_row)
            hymn["Versos"] = [
                dict(verse_row)
                for verse_row in database.execute(
                    "SELECT Estrofe, Coro, Ordem, Texto, TextoNormalizado "
                    "FROM Verso WHERE IdHino = ? ORDER BY Estrofe, Ordem",
                    (hymn_row["Id"],),
                )
            ]
            hymns.append(hymn)

    OUTPUT_PATH.write_text(
        json.dumps(hymns, ensure_ascii=False, separators=(",", ":")) + "\n",
        encoding="utf-8",
    )
    print(f"Exportados {len(hymns)} hinos para {OUTPUT_PATH}")


if __name__ == "__main__":
    export_hymns()
