Protocol Emulator ASIC

Ignore the .venv folder- I created them while setting up the environment for regression testing. You can run these commands instead:
python -m venv .venv
source .venv/Scripts/activate
python -m pip install --upgrade pip
##Install cocotb using
python -m pip install "cocotb>=2,<3" pytest
##Install PyYAML package
python -m pip install "PyYAML>=6,<7"

The core has been integrated and verified alongwith the SPI block.

I have also created the license file for Tiny Tapeout, according to which the submitted designs must use Apache 2.0 or compatible licensing terms. 

## Physical Design
- [Physical Implementation Flow](docs/physical_flow.md)
- [Physical Design Branch History](docs/physical_branch_history.md)