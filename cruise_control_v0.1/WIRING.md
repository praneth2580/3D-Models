# Wiring: the hold-to-run magnet

The magnet is what keeps the lever at ON. Its power runs through a **chain of safety switches**, one after another. **Every** fault you can think of opens that chain, and an open chain means OFF. The force spring then pushes the lever back by itself (the CAD checks that it always can).

There is no circuit board, no transistor and no software: just a fuse, switches, the magnet and an LED.

## The chain

```
 Ignition-switched +12 V ──[F1 1 A]──[S1 front brake]──[S2 rear brake]──[S3 clutch]──[S4 OFF button]──┬── MAGNET (+)
                                                                                                         │     P20/15
                                                                                                         │   MAGNET (−) ── GND
                                                                                                         │
                                                                                                         └── R1 1k ── LED1 READY ── GND
```

| | Part | Closed (power flows) when | Opens when |
|---|---|---|---|
| F1 | 1 A fuse | always | a short |
| S1 | micro-switch on the **front brake** lever | the lever is at rest, holding its button **pressed** | you pull the lever |
| S2 | micro-switch on the **rear brake** pedal | the pedal is at rest, holding its button pressed | you press the pedal |
| S3 | micro-switch on the **clutch** lever | the lever is at rest, holding its button pressed | you pull the lever |
| S4 | OFF push button, **normally closed** (optional) | not pressed | you press it |

S1–S3 are ordinary micro-switches (roller-lever type), wired to their **COM and NO** terminals. NO closes only while the button is pressed. Each one is mounted so its own lever or pedal, **at rest**, holds the switch's button pressed. That is how the bike's own brake-light switch works, used the other way round: the bike's switch *closes* the brake light when you brake; ours *opens* the magnet's power.

**LED1 (READY)** lights whenever the chain is closed and the magnet has power. Pull any lever and it must go out.

## Why every fault switches it off

| Fault | Result |
|---|---|
| Ignition off, battery flat, fuse blown | No power: **OFF** |
| Any wire or connector broken or pulled out, anywhere in the chain | Chain open: **OFF** |
| A switch's bracket slips, or the lever no longer reaches the switch | Switch released, contact open: **OFF** |
| A switch fails open (worn contact) | **OFF** (it just won't engage) |
| Magnet coil burnt out | **OFF** |
| A wire chafes through to the frame (a short) | Fuse blows: **OFF** |
| A switch's contacts weld shut, or its button jams pressed | That control alone no longer releases it. The other two still do, and you can always roll the throttle closed. **The pre-ride test catches this** |

The only failure that can keep it ON is a switch stuck closed. Micro-switches rarely fail that way, and the 10-second test below finds it before you ride.

**Stray magnetism:** a holding magnet can stay very slightly magnetised after its power goes. Put one layer of **Kapton tape (0.06–0.1 mm)** on the magnet's face. The small gap kills that leftover hold, so the plate always lets go. It costs almost nothing in holding force (the design has about 4× margin).

## Parts

| Ref | Part | Note |
|---|---|---|
| MAGNET | 12 V DC holding electromagnet, Ø20 × 15 mm ("KK-P20/15", 2.5–3 kg), M3 thread in its back | Screws into the lug's holder from behind. Current about 0.1–0.25 A (est., check the listing) |
| Armature | 20 × 20 × 3 mm mild steel plate (a slice of 20 × 3 flat bar; not stainless), corners cut off 5.5 mm at 45° | Glued into the paddle with epoxy, flat face outward |
| Tape | Kapton (polyimide) tape, one layer on the magnet's face | Stops leftover magnetism holding the plate |
| F1 | 1 A fuse, inline holder | |
| S1, S2, S3 | Micro-switch with roller lever (KW11-3Z type, 5 A), wired COM + NO | Splash-proof types are better: or seal the terminals with heat-shrink and silicone |
| S4 | Momentary push button, **normally closed**, waterproof | Optional OFF button |
| R1, LED1 | 1 kΩ, 3 mm green LED | READY light |
| Wire | 2-core 0.5 mm² (magnet), single 0.5 mm² for the chain | |

## Fitting the switches

- **Front brake (S1):** mount the switch with a small bracket (cable-tied to the brake perch, or stuck on with VHB) so that the **lever at rest presses its roller**, and the roller is released after 1–2 mm of lever travel, before the brake bites. Test: the READY LED goes out the moment you start to pull the lever.
- **Clutch (S3):** the same, on the clutch perch.
- **Rear brake (S2):** on the frame, where the brake pedal's arm rests at its stop. Pressing the pedal moves the arm away from the switch.
- **Brackets:** keep them rigid; a bracket that flexes could keep the switch pressed. If the bracket slips, though, the switch is released and the system turns OFF, which is the safe direction.
- **Wiring:** run the chain wire along the existing harness, with a fuse right at the +12 V tap. Take +12 V from a wire that's live only with the ignition on (the brake light switch's feed, or the horn's), so the system is always OFF when the bike is off.
- **To the ring:** the magnet's lead runs from the holder on the ring to the bar, with a loose loop of about 40 mm, because the ring turns with the throttle (about 100°). Tie it to the bar with a cable tie so it can't catch on anything at full lock.

## Bring-up

1. **Without the magnet:** ignition on, and measure the chain's end with a multimeter. It should read 12 V. Then try the front brake, rear brake, clutch and S4 one at a time: each must drop it to 0 V.
2. **Connect the magnet:** LED1 lights. Press the steel plate onto the magnet's face (with its Kapton tape): it holds firmly. Pull any lever: it drops at once.
3. **On the bike, engine off:** press the button in to ON; it stays. Then try each release in turn, re-engaging between them:
   - front brake;
   - rear brake;
   - clutch;
   - S4;
   - ignition off.

   Each time, the lever must snap back to OFF by itself.

## Pre-ride test (every ride, takes 10 seconds)

Ignition on, engine off:
1. Press the button in to ON.
2. Pull the front brake: the lever must snap back, and the button pops out.
3. Press the button again, and press the rear brake: it must snap back.
4. Press the button again, and pull the clutch: it must snap back.

If any of them fails, don't use it on that ride.
