"""Python client for the MaRCoS MRI control system.

Provides:

- :class:`marcos_client.experiment.Experiment` — the top-level API for
  compiling and running pulse sequences on a MaRCoS server.
- :class:`marcos_client.marcos_config.MarcosConfig` and
  :class:`~marcos_client.marcos_config.GradBoard` — explicit configuration
  for the server connection and gradient hardware.
- :mod:`marcos_client.server_comms` and :mod:`marcos_client.server_ops` —
  lower-level primitives for communicating with the MaRCoS server.
"""

from importlib.metadata import version

__version__ = version("marcos-client")
