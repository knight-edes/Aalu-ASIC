# Aalu ASIC

Aalu is a programmable protocol emulator with two independent 16-bit instruction
engines, shared instruction storage, GPIO window mapping and programmable timing.
A dedicated SPI host interface loads firmware and accesses configuration and FIFOs.

## How to test

Provide a 60 MHz target system clock and hold reset low before selecting the
project. Keep host CS high, SCLK low, then release reset and wait at least 300 ns.
Read the 16-bit chip ID using SPI mode 0, transmitting `02 00 00 00 00` and expecting
`00 00 AA 10 00`. Use a dedicated MISO connection (not shared). Load firmware and
configure the engines before enabling them. See `tt_wrapper.md`, `spi_interface.md`,
`register_map.md` and `pin_configuration.md` for details. Clock speed is a design
target pending physical sign-off.

## External hardware

Host SPI controller, appropriate pull-ups for open-drain protocols, and any
protocol-specific transceivers or level shifting. Use the board's documented
voltage limits. The dedicated outputs cannot be released to high impedance.
