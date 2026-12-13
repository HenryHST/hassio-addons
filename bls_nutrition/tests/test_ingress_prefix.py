"""Ingress path header selection for Home Assistant 2026.12."""

from app.main import ingress_base_href


def test_prefers_forwarded_prefix_over_legacy_header() -> None:
    href = ingress_base_href(
        {
            "x-forwarded-prefix": "/api/hassio_ingress/token",
            "x-ingress-path": "/api/hassio_ingress/other",
        }
    )
    assert href == "/api/hassio_ingress/token/"


def test_falls_back_to_ingress_path() -> None:
    href = ingress_base_href({"x-ingress-path": "/api/hassio_ingress/token"})
    assert href == "/api/hassio_ingress/token/"


def test_keeps_trailing_slash() -> None:
    href = ingress_base_href({"x-forwarded-prefix": "/api/hassio_ingress/token/"})
    assert href == "/api/hassio_ingress/token/"


def test_empty_without_headers() -> None:
    assert ingress_base_href({}) == ""
