import json
from pathlib import Path, PureWindowsPath
from typing import Any


class JsonDataLoader:
    ROBOT_LIBRARY_SCOPE = "GLOBAL"

    def carregar_json(self, caminho_relativo: str) -> Any:
        caminho = self._resolver_caminho(caminho_relativo)
        if not caminho.is_file():
            raise FileNotFoundError(
                f"Arquivo JSON não encontrado. Caminho absoluto esperado: {caminho}"
            )

        try:
            with caminho.open("r", encoding="utf-8") as arquivo:
                return json.load(arquivo)
        except json.JSONDecodeError as erro:
            raise ValueError(
                f"JSON inválido no arquivo '{caminho}': {erro.msg} "
                f"(linha {erro.lineno}, coluna {erro.colno})."
            ) from erro

    def _resolver_caminho(self, caminho_relativo: str) -> Path:
        if not isinstance(caminho_relativo, str) or not caminho_relativo.strip():
            raise ValueError("O caminho do JSON deve ser um caminho relativo a data/.")

        caminho_normalizado = caminho_relativo.replace("\\", "/")
        caminho_fornecido = Path(caminho_normalizado)
        if caminho_fornecido.is_absolute() or PureWindowsPath(caminho_normalizado).is_absolute():
            raise ValueError("O caminho do JSON deve ser relativo a data/.")

        raiz_data = Path(__file__).resolve().parent.parent / "data"
        caminho_resolvido = (raiz_data / caminho_fornecido).resolve()

        try:
            caminho_resolvido.relative_to(raiz_data.resolve())
        except ValueError as erro:
            raise ValueError("O caminho do JSON deve apontar para dentro de data/.") from erro

        return caminho_resolvido
