import logging

from packages.shared.config.settings import Settings


def configure_logging(settings: Settings) -> None:
    logging.basicConfig(
        level=settings.log_level.upper(), format="%(levelname)s %(name)s %(message)s"
    )
    # At INFO httpx writes the address of every request, and in ours to the database the
    # address carries account ids and file keys.
    logging.getLogger("httpx").setLevel(logging.WARNING)
