# Scan chain obfuscation

Chips ship with their own test infrastructure. A scan chain threads every
flip-flop in the design into one long shift register, so a manufacturer can load
internal state through a pin and read it back out. Anyone else who reaches that
pin gets the same privilege. Scan obfuscation is one answer to that: XOR gates
sitting in the shift path, driven by secret key bits, so a response only means
what it appears to mean if you hold the key.

Two 7-bit scan chains in Verilog, identical apart from the lock, with a
testbench each. Shifting the same pattern through both is the experiment.

```
                         key0           key1
                          |              |
scan_in --[0]--[1]--[2]--(+)--[3]--[4]--(+)--[5]--[6]--> scan_out
```

## What comes out

Unlocked, the chain is a plain shift register. Pattern in, same pattern out
seven clocks later.

```
scan-in   1010100
flush     0000000
scan-out  1010100   recovered
```

Locked, the same pattern under every key combination:

```
key0 key1   flush     scan-out
   0    0   0000000   1010100   recovered
   0    1   0011111   0101011   scrambled
   1    0   0000111   0101011   scrambled
   1    1   0011000   1010100   recovered
```

Two things stand out, and neither is what the lock intends.

Keys 00 and 11 return the same scan-out, and so do 01 and 10. Every bit that
enters at `scan_in` crosses both taps before it leaves, so the chain applies
`key0 ^ key1` and nothing else. Two key bits, one bit of secrecy: half the key
space unlocks the chain, and an attacker watching the payload never has to tell
`key0` from `key1`.

The `flush` column is where the key actually escapes. Reset clears the chain to
zero, and those seven zeros shift out ahead of the pattern going in. Each one
crosses a different number of taps depending on which flop it started in, so the
flush reads `0, 0, key1, key1, key0^key1, key0^key1, key0^key1`. All four keys
produce a different flush. One reset and seven clocks hands over both key bits.

Both weaknesses come from the same structure: the attacker chooses the stimulus,
sees the response, and knows the reset state is a constant. A longer chain and a
wider key raise the price of the search without changing its shape, which is
what SAT-based scan attacks exploit on real designs.

One caveat on the first finding. The functional inputs are tied off here, so
this is the scan path alone with no combinational logic between the flops. In a
real design a value can enter the chain part-way along and cross only the taps
downstream of it, which is what makes the individual key bits separable there
and not here.

## Run

Needs [Icarus Verilog](https://steveicarus.github.io/iverilog/), plus
[GTKWave](https://gtkwave.sourceforge.net/) to look at the waveforms.

```
brew install icarus-verilog gtkwave     # macOS
sudo apt install iverilog gtkwave       # Debian, Ubuntu
```

```
iverilog -o scan_chain.vvp scan_dff.v scan_chain.v tb_scan_chain.v
vvp scan_chain.vvp

iverilog -o scan_chain_locked.vvp scan_dff.v scan_chain_locked.v tb_scan_chain_locked.v
vvp scan_chain_locked.vvp
```

Each run writes a `.vcd` next to it. Open one with `gtkwave scan_chain.vcd`.

## License

MIT. See [LICENSE](LICENSE).
