import json
import os
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / "libs"))

from AllureRequestsMasking import mask_value


def _sanitizar_arquivo(caminho):
    try:
        conteudo = json.loads(caminho.read_text(encoding="utf-8"))
    except (ValueError, OSError):
        return False
    mascarado = mask_value(conteudo)
    if mascarado != conteudo:
        caminho.write_text(
            json.dumps(mascarado, ensure_ascii=False), encoding="utf-8"
        )
        return True
    return False


def main():
    resultados = Path(os.environ.get("ALLURE_RESULTS_DIR", "allure-results"))
    if not resultados.exists():
        return
    for caminho in resultados.glob("*.json"):
        _sanitizar_arquivo(caminho)


if __name__ == "__main__":
    main()
