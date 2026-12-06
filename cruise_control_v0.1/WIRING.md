# Wiring: the hold-to-run magnet

The magnet is what keeps the lever at ON. It is powered only while **all** of these are true:
- the ignition is on;
- neither brake is pressed;
- the clutch lever is not pulled;
- (optional) the OFF button is not pressed.

Take any of them away and the magnet lets go. The force spring then pushes the lever back to OFF by itself; the CAD checks that it can always beat the friction. No microcontroller and no software: one MOSFET does the switching.

## How it fails

| Fault | What happens |
|---|---|
| Battery flat, fuse blown, ignition off, a power or magnet wire broken, the magnet's coil burnt out | **Releases** (safe) |
| Q1 (the power switch) fails open, or a gate resistor goes open | **Releases** (safe) |
| The brake-light tap wire breaks, or Q2 fails open | Braking no longer releases it. You can still roll the throttle closed, and the clutch and OFF button still work. **The pre-ride test below catches this.** |
| Q1 fails shorted | The magnet stays on whatever you do. Roll the throttle closed, or pull the paddle off the magnet by hand (about 18 N). **The pre-ride test catches this.** |

So it is fail-safe for losing power, but not for every fault. **Test it before every ride** (see the end).

## Circuit

```
 Ignition-switched +12 V ──[F1 1 A]──┬──────────────┬──────────────┬──────────┐
 (the brake switch's feed wire)      │              │              │          │
                                     │            R1 10k        MAGNET (+)   LED1 READY (green, 3 mm)
                                     │              │           P20/15        │
                                     │   gate ──────┤               │        R5 1k
                                     │   node       │      D1 1N4148 + Z1 12 V │
                                     │              │      (fast release,      │
                                     │            R2 22k     across the magnet)│
                                     │              │           MAGNET (−) ────┤
                                     │             GND             │           │
                                     │                          Q1 drain       │
                                     │       gate node ───────── Q1 gate       │
                                     │                          Q1 source ── GND (and LED/R5 return)
                                     │
 Brake-light wire ──[R3 10k]──┬── Q2 gate        Q2 drain ── gate node
 (12 V when either brake      │                  Q2 source ── GND
  is pressed)               R4 22k
                              │
                             GND

 Clutch (pick the one that matches your bike, see below):
   a) switch to GND:        gate node ──|>|── clutch switch wire      (D2 = BAT54 / 1N5817 Schottky)
   b) switch to +12 V:      clutch switch wire ──|>|── Q2 gate       (D3 = 1N4148; the brake wire then also needs its own 1N4148, D4, into Q2 gate)
   c) no clutch switch:     an add-on NC micro-switch on the clutch lever, in series with F1 (it opens when you pull)

 Optional OFF button:       gate node ── S1 (momentary push button, NO) ── GND
```

**How it works:**
- **Q1 switches the magnet.** R1/R2 hold Q1's gate at about 8–10 V, so the magnet is on. The divider keeps the gate under the AO3400A's 12 V limit, even at 14.5 V while charging.
- **Brakes:** pressing either brake puts 12 V on the brake-light wire. That turns Q2 on, which pulls Q1's gate to ground, and the magnet lets go.
- **Clutch and OFF button:** these pull Q1's gate down the same way.
- **D1 + Z1 (fast release):** they let the magnet's current die quickly when Q1 switches off, so the lever is released in milliseconds, not tens of milliseconds. A plain diode alone would make it slow.
- **LED1 READY:** lit whenever the magnet is powered. Pull a brake: it must go out.

## Parts

| Ref | Part | Note |
|---|---|---|
| MAGNET | 12 V DC holding electromagnet, Ø20 × 15 mm ("P20/15", 2.5 kg), M3 thread in its back | It screws into the lug's holder from behind. Current about 0.1–0.25 A (est., check the listing) |
| Armature | 20 × 20 × 3 mm mild steel plate (a slice of 20 × 3 flat bar; not stainless), corners cut off 5.5 mm at 45° | Glued into the paddle with epoxy, flat face outward |
| F1 | 1 A fuse, inline holder (blade or glass) | |
| Q1 | AO3400A N-MOSFET (SOT-23), or IRLZ44N (TO-220, easier on perfboard) | |
| Q2 | 2N7002 (SOT-23), or BS170 (TO-92) | |
| D1 | 1N4148 | |
| Z1 | 12 V zener, 0.5 W (BZX55C12) | With the AO3400A (30 V). With an IRLZ44N, a 24 V zener releases faster still |
| D2 | BAT54 or 1N5817 Schottky | Clutch option a only |
| D3, D4 | 1N4148 | Clutch option b only |
| R1, R3 | 10 kΩ | |
| R2, R4 | 22 kΩ | |
| R5 | 1 kΩ | |
| LED1 | 3 mm green | |
| S1 | Momentary push button, NO, waterproof (12 mm) | Optional OFF button |
| Wire | 2-core 0.5 mm² for the magnet; 0.5 mm² for the taps | |
| Taps | Posi-Tap / T-tap connectors, or solder and heat-shrink | |

## Where to connect

- **+12 V and the brake signal:** both are at the **front brake switch**, under the right lever perch, right next to the throttle:
  - one of its two wires is ignition-switched +12 V (the feed);
  - the other is the brake-light wire (12 V only while you pull the lever).
  - Find which is which with a multimeter, ignition on.
  - The rear brake switch feeds the same brake-light wire, so this one tap catches both brakes. Check it: press the pedal and the brake-light wire must go to 12 V.
- **GND:** the bike's frame ground or the battery's negative lead.
- **Clutch:** under the left lever perch.
  - Many bikes have a clutch switch for the starter interlock. Find out with a multimeter what it does when you pull the lever: connect to ground (option a) or to +12 V (option b).
  - If there is none, fit a micro-switch (option c).
- **The magnet's lead:** runs from the holder on the ring to the bar, with a loose loop of about 40 mm, because the ring turns with the throttle (about 100°). Tie it to the bar with a cable tie so it can't catch on anything at full lock.
- **The board:** build it on a small piece of perfboard (about 25 × 20 mm), cover it in heat-shrink or pot it, and tie it to the bar or the brake perch.

## Bring-up

1. **Before connecting the magnet:** ignition on. Check that the gate node is 8–10 V and drops below 0.5 V when you pull the front brake, press the rear brake, pull the clutch, and press S1.
2. **Connect the magnet:** LED1 lights. Press a steel plate onto the magnet's face: it holds firmly. Pull the brake: it drops at once.
3. **On the bike, engine off:** press the button in to ON; it stays. Then try each release in turn, re-engaging between them:
   - front brake;
   - rear brake;
   - clutch;
   - S1;
   - ignition off.
   
   Each time, the lever must snap back to OFF by itself.

## Pre-ride test (every ride, takes 10 seconds)

Ignition on, engine off:
1. Press the button in to ON.
2. Pull the front brake: the lever must snap back, and the button pops out.
3. Press the button again, and press the rear brake: it must snap back.
4. Press the button again, and pull the clutch: it must snap back.

If any of them fails, don't use it on that ride.
