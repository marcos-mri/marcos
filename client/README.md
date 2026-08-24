# marcos_client

Python client for the [MaRCoS](https://github.com/marcos-mri/marcos) MRI control
system. It provides the sequence compiler, server communication primitives,
gradient-board support, and the high-level `Experiment` API used to control a
MaRCoS system.

See the [MaRCoS wiki](https://github.com/vnegnev/marcos_extras/wiki),
specifically the [Using MaRCoS](https://github.com/vnegnev/marcos_extras/wiki/using_marcos)
and [MaRCoS internals](https://github.com/vnegnev/marcos_extras/wiki/marcos_internals)
pages, for background.

## Installation

The package supports Python 3.12 through 3.14. Install it and its runtime
dependencies from PyPI:

```sh
python -m pip install marcos-client
```

For development from this repository, install the Pixi environment. The client
is included as an editable dependency, so local source changes are immediately
available:

```sh
pixi install
```

## Basic usage

Construct a `MarcosConfig` with the server address and gradient board, then
pass it to `Experiment`:

```python
from marcos_client.experiment import Experiment
from marcos_client.marcos_config import GradBoard, MarcosConfig

config = MarcosConfig(
    ip_address="192.168.1.189",  # Use "localhost" for the simulator.
    grad_board=GradBoard.OCRA1,  # Or GradBoard.GPA_FHDO.
)

experiment = Experiment(config=config, lo_freq=2.0)
```

The configuration dataclass does not read files or environment variables.
Applications can construct it from TOML, command-line arguments, environment
variables, or another configuration source.

Creating an `Experiment` opens a connection to the configured MaRCoS server.
See `examples/examples.py` and the MaRCoS wiki for sequence construction and
execution examples.

## Tests

From the repository root, run the client test suite against the Marga
simulator:

```sh
just test-marga-sim
```

Set `MARCOS_RP_HOST` to run the server tests against a Red Pitaya:

```sh
MARCOS_RP_HOST=192.168.1.189 just test-marcos-server
```

The tests use the shared `TEST_CONFIG` in `tests/test_base.py`. Its default
configuration targets the localhost simulator with `GradBoard.OCRA1`.

## File description

- `src/marcos_client/experiment.py` — high-level API for compiling and running
  sequences.
- `src/marcos_client/marcos_config.py` — explicit server and gradient-board
  configuration.
- `src/marcos_client/server_comms.py` — low-level communication with a MaRCoS
  server.
- `src/marcos_client/server_ops.py` — typed server operation definitions.
- `src/marcos_client/marcompile.py` — sequence compiler.
- `src/marcos_client/grad_board.py` — gradient-board interfaces.
- `examples/` — example pulse sequences and CSV plotting tools.
- `tests/` — simulator and hardware integration tests with their fixtures.
