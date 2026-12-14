"""Testes de integracao do transporte HTTP com o resolvedor Modrinth."""

from urllib.parse import urlparse

from domain.entities.mod_entry import ModEntry
from infrastructure.adapters.http_client import RequestsHttpClient
from infrastructure.adapters.modrinth_resolver import ModrinthResolver


SHA_API = "abc123" + "0" * 58


class RecordingTransport:
    """Transporte HTTP falso que registra URLs consultadas pelo cliente."""

    def __init__(self) -> None:
        """Inicializa a lista de URLs registradas."""
        self.urls: list[str] = []

    def __call__(self, url: str, **_kwargs: object) -> object:
        """Registra a URL chamada e devolve uma resposta Modrinth simulada."""
        self.urls.append(url)

        class Response:
            def raise_for_status(self) -> None:
                return None

            def json(self) -> object:
                return [
                    {
                        "version_number": "1.0.0+26.3",
                        "files": [
                            {
                                "url": "https://cdn.modrinth.com/data/example/example-mod.jar",
                                "hashes": {"sha256": SHA_API},
                            }
                        ],
                    }
                ]

            def iter_content(self, chunk_size: int) -> object:
                return iter(())

        return Response()


def test_modrinth_http_mock_transport() -> None:
    """Valida integracao entre RequestsHttpClient e ModrinthResolver via transporte falso."""
    transport = RecordingTransport()
    resolver = ModrinthResolver(RequestsHttpClient("minecraft-server-sync/1.0", transport=transport))
    entry = ModEntry.from_mapping(
        {
            "id": "example-mod",
            "version": "1.0.0+26.3",
            "source": "modrinth",
            "project_slug": "example-mod",
        }
    )
    artifact = resolver.resolve(entry, "26.3", "forge")
    assert artifact.url.endswith("example-mod.jar")
    assert artifact.sha256.value == SHA_API
    assert transport.urls
    parsed_url = urlparse(transport.urls[0])
    assert parsed_url.scheme == "https"
    assert parsed_url.hostname == "api.modrinth.com"
