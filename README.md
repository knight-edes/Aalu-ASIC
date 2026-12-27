# AALU — Protocol Emulator ASIC

AALU is a programmable protocol emulator ASIC, which aims to provide a flexible hardware architecture capable of implementing communication protocols through programmable execution rather than dedicated, protocol-specific hardware.

## Environment Setup

A Python virtual environment is recommended to maintain consistent dependencies and isolate the development environment.

The `.venv/` directory is intended for local development and should not be committed to the repository.

### Create a Virtual Environment

```bash
python -m venv .venv
```

### Activate the Virtual Environment

**Windows (Git Bash):**

```bash
source .venv/Scripts/activate
```

**Linux/macOS:**

```bash
source .venv/bin/activate
```

### Upgrade pip

```bash
python -m pip install --upgrade pip
```

### Install Verification Dependencies

Install cocotb and pytest for RTL simulation and regression testing:

```bash
python -m pip install "cocotb>=2,<3" pytest
```

Install PyYAML for YAML configuration parsing:

```bash
python -m pip install "PyYAML>=6,<7"
```

## Verification

The verification infrastructure uses cocotb and pytest to support functional verification and regression testing of the hardware design. The core and SPI block have been successfully integrated and verified.

## Physical Design

The physical design documentation covers the implementation flow, design iterations, configuration changes and optimization history.

- [Physical Implementation Flow](docs/physical_flow.md)
- [Physical Design Branch History](docs/physical_branch_history.md)

## License

This project is licensed under the [Apache License 2.0](LICENSE), in accordance with Tiny Tapeout's licensing requirements for submitted designs.
