import json
import re

import allure
from allure_commons.types import AttachmentType
from RequestsLibrary import log as requests_log

SENSITIVE_KEYS = {
    "password",
    "senha",
    "token",
    "authorization",
    "secret",
    "access_token",
    "refresh_token",
    "api_key",
    "apikey",
    "client_secret",
}
MASK = "***MASKED***"
BEARER_PATTERN = re.compile(r"(?i)(bearer\s+)([^\s\"',]+)")
JWT_PATTERN = re.compile(r"eyJ[A-Za-z0-9_-]{6,}(?:\.[A-Za-z0-9_-]+){0,2}")
ASSIGNMENT_PATTERN = re.compile(
    r"(?i)(\$\{[^}]*(?:password|senha|token|authorization|secret|credenc|cabecalho)[^}]*\}\s*=\s*)(\S.*)"
)


def _mask_text(value):
    if not isinstance(value, str):
        return value
    resultado = BEARER_PATTERN.sub(lambda encontrado: encontrado.group(1) + MASK, value)
    resultado = ASSIGNMENT_PATTERN.sub(lambda encontrado: encontrado.group(1) + MASK, resultado)
    resultado = JWT_PATTERN.sub(MASK, resultado)
    return resultado


def mask_value(value):
    if isinstance(value, dict):
        return {
            chave: MASK if chave.lower() in SENSITIVE_KEYS else mask_value(valor)
            for chave, valor in value.items()
        }
    if isinstance(value, list):
        return [mask_value(item) for item in value]
    if isinstance(value, str):
        return _mask_text(value)
    return value


def _mask_structure(value):
    return mask_value(value)


def _mask_headers(headers):
    mascarados = {}
    for chave, valor in dict(headers).items():
        if chave.lower() in SENSITIVE_KEYS:
            mascarados[chave] = MASK
        else:
            mascarados[chave] = _mask_text(str(valor))
    return mascarados


def _mask_body(body):
    if body is None:
        return None
    if isinstance(body, bytes):
        body = body.decode("utf-8", errors="replace")
    try:
        estrutura = json.loads(body)
    except (TypeError, ValueError):
        return _mask_text(str(body))
    return _mask_structure(estrutura)


def _serialize(data):
    return json.dumps(data, indent=2, ensure_ascii=False)


def _attach(data, name):
    try:
        allure.attach(_serialize(data), name=name, attachment_type=AttachmentType.JSON)
    except Exception:
        pass


def _request_payload(response):
    request = response.history[0].request if response.history else response.request
    return {
        "method": request.method,
        "url": request.url,
        "headers": _mask_headers(request.headers),
        "body": _mask_body(request.body),
    }


def _response_payload(response):
    return {
        "status_code": response.status_code,
        "reason": response.reason,
        "headers": _mask_headers(response.headers),
        "body": _mask_body(response.text),
    }


def _install_patches():
    def masked_log_request(response):
        payload = _request_payload(response)
        requests_log.logger.info(
            "%s Request : url=%s \n headers=%s \n body=%s \n"
            % (payload["method"], payload["url"], payload["headers"], _serialize(payload["body"]))
        )
        _attach(payload, "API Request (masked)")

    def masked_log_response(response):
        payload = _response_payload(response)
        requests_log.logger.info(
            "%s Response : status=%s, reason=%s \n headers=%s \n body=%s \n"
            % (
                response.request.method.upper(),
                payload["status_code"],
                payload["reason"],
                payload["headers"],
                _serialize(payload["body"]),
            )
        )
        _attach(payload, "API Response (masked)")

    requests_log.log_request = masked_log_request
    requests_log.log_response = masked_log_response


class AllureRequestsMasking:
    ROBOT_LISTENER_API_VERSION = 3

    def __init__(self):
        _install_patches()

    def _mascarar_mensagem(self, mensagem):
        if mensagem.message:
            mensagem.message = _mask_text(mensagem.message)

    def log_message(self, mensagem):
        self._mascarar_mensagem(mensagem)

    def message(self, mensagem):
        self._mascarar_mensagem(mensagem)