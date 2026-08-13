import os
import shutil
from importlib import metadata
from pathlib import Path
from platform import platform, python_version

DISTRIBUTIONS = {
    "robotframework": "Robot_Framework",
    "robotframework-requests": "RequestsLibrary",
    "robotframework-appiumlibrary": "AppiumLibrary",
    "allure-robotframework": "allure-robotframework",
}
ENV_KEYS = {
    "TEST_ENVIRONMENT": "Ambiente",
    "BASE_URL": "API.Base.URL",
    "TIMEOUT": "API.Timeout",
    "PLATFORM": "Mobile.Plataforma",
    "APP_FILE": "Mobile.App",
    "APPIUM_SERVER": "Mobile.Appium.Server",
}


def _versoes():
    coletadas = {}
    for distribuicao, rotulo in DISTRIBUTIONS.items():
        try:
            coletadas["Versao.%s" % rotulo] = metadata.version(distribuicao)
        except metadata.PackageNotFoundError:
            continue
    return coletadas


def _ambiente():
    coletadas = {}
    for variavel, propriedade in ENV_KEYS.items():
        valor = os.environ.get(variavel)
        if valor:
            coletadas[propriedade] = valor
    return coletadas


def _fixos():
    return {"Python": python_version(), "Sistema.Operacional": platform()}


def _mesclar(destino, novos):
    existentes = {}
    if destino.exists():
        for linha in destino.read_text(encoding="utf-8").splitlines():
            if "=" in linha:
                chave, valor = linha.split("=", 1)
                existentes[chave.strip()] = valor.strip()
    existentes.update(novos)
    return existentes


def _escrever(destino, dados):
    conteudo = "".join("%s=%s\n" % (chave, dados[chave]) for chave in sorted(dados))
    destino.write_text(conteudo, encoding="utf-8")


def main():
    resultados = Path(os.environ.get("ALLURE_RESULTS_DIR", "allure-results"))
    resultados.mkdir(parents=True, exist_ok=True)
    propriedades = {}
    propriedades.update(_fixos())
    propriedades.update(_versoes())
    propriedades.update(_ambiente())
    destino = resultados / "environment.properties"
    _escrever(destino, _mesclar(destino, propriedades))
    categorias = Path(__file__).with_name("categories.json")
    if categorias.exists():
        shutil.copyfile(categorias, resultados / "categories.json")


if __name__ == "__main__":
    main()