# Canonical register map v1.0

Global addresses (hex):

| Address | Name | Access | Reset / meaning |
|---|---|---|---|
| 00 | CHIP_ID | RO | AA10 |
| 01 | VERSION | RO | 0100 |
| 02 | CAPABILITIES | RO | 2B20 + NUM_ENGINES |
| 03 | ENGINE_EN | RW | 0 |
| 04 | ENGINE_RESTART | WO | pulse mask |
| 05 | DIV_RESTART | WO | pulse mask |
| 06 | FIFO_FLUSH | WO | pulse mask |
| 07 | IRQ_FLAGS | RO | live |
| 08 | IRQ_SET | WO | low 8 bits |
| 09 | IRQ_CLR | WO | low 8 bits |
| 0A | GPIO_IN_LO | RO | live |
| 0B | GPIO_IN_HI | RO | live |
| 0C | GPIO_OUT_LO | RO | live |
| 0D | GPIO_OUT_HI | RO | live |
| 0E | GPIO_OE_LO | RO | live |
| 0F | GPIO_OE_HI | RO | live |
| 10 | CONTENTION_LO | RO | live |
| 11 | CONTENTION_HI | RO | live |

CAPABILITIES: [2:0] engine count, [6:3] FIFO depth, [10:7] log2 IMEM depth, [13:11] log2 GPIO count, [15:14] reserved. Engine bank base 0x20*(engine+1). All unlisted addresses reserved except C0–FF IMEM write-only.

| Offset | Name | Access | Reset | Fields |
|---|---|---|---|---|
| 00 | CLKDIV_INT | RW | 0001 | clkdiv_int[15:0] |
| 01 | CLKDIV_FRAC | RW | 0000 | clkdiv_frac[7:0] |
| 02 | EXECCTRL | RW | 03E0 | wrap_bottom[4:0], wrap_top[9:5], jmp_sel[12:10] |
| 03 | SHIFTCTRL | RW | 0000 | autopush[0:0], autopull[1:1], in_shiftdir[2:2], out_shiftdir[3:3], push_thresh[7:4], pull_thresh[11:8] |
| 04 | OUTCTRL | RW | 0040 | out_base[2:0], out_count[6:3] |
| 05 | SETCTRL | RW | 0028 | set_base[2:0], set_count[5:3] |
| 06 | SIDECTRL | RW | 0000 | sideset_base[2:0], sideset_count[5:3], side_en[6:6], side_pindir[7:7] |
| 07 | INCTRL | RW | 0000 | in_base[2:0], jmp_pin[5:3] |
| 08 | PROGBASE | RW | 0000 | progbase[5:0] |
| 09 | WIN_BASE | RW | 0000 | win_base[4:0] |
| 0A | CRCCTRL | RW | 000F | crc_len_m1[3:0], crc_align[4:4] |
| 0B | CRC_POLY | RW | 0000 | crc_poly[15:0] |
| 0C | CRC_INIT | RW | 0000 | crc_init[15:0] |
| 0D | LINECTRL | RW | 0000 | line_mode[1:0] |
| 0E | STUFFCTRL | RW | 0000 | stuff_limit[2:0], stuff_mode[3:3], stuff_pol[4:4] |
| 0F | EDGECTRL | RW | 0000 | edge_pin[2:0], edge_mode[4:3], edge_period[5:5] |
| 10 | MATCH_VAL | RW | 0000 | match_val[15:0] |
| 11 | MATCH_MASK | RW | 0000 | match_mask[15:0] |
| 12 | STATUSCTRL | RW | 0000 | status_n[2:0], status_sel[3:3] |
| 13 | TXFIFO | WO | live / command | 16-bit push |
| 14 | RXFIFO | RO | live / command | 16-bit pop |
| 15 | FORCE_INSTR | WO | live / command | 16-bit instruction |
| 16 | PC | RO | live / command | [4:0] PC |
| 17 | FIFOSTAT | RO | live / command | [2:0] TX level, [5:3] RX level, [6] TX empty, [7] TX full, [8] RX empty, [9] RX full |
| 18 | TSTAT | RO | live / command | [0] match, [1] stuff_slot, [2] stuff_err, [3] edge_flag, [4] crc_zero, [5] crc_en, [6] stuff_en, [7] line_en |
