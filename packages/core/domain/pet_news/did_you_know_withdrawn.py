"""«Lo sapevi?» cards taken back after they went out with the app.

The cards are inside the app (``apps/mobile_app/assets/did_you_know/cards.json``): a line
here and a deploy of the server take one off every phone, without a new version. The app
reads the two lists once a day at most.

A site that asks to stop: its host in ``WITHDRAWN_HOSTS``, within 24 hours
(docs/compliance/20 §23.13, condition 9). The phones already out must be able to read what
is added: identifiers as in the file, hosts as in the address of the source.
"""

WITHDRAWN_CARD_IDS: tuple[str, ...] = ()
WITHDRAWN_HOSTS: tuple[str, ...] = ()
