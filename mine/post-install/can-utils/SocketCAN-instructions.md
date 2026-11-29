# 2014 Jeep Compass: Forcing the Fob "x2" Remote Start Button with an Aftermarket Kit

## Goal

Use the factory 4-button fob's remote start button (x2) to trigger an aftermarket remote start, instead of Lock x3.

## Short Answer

Only works if pressing x2 puts a frame on the CAN bus. If it does, a small listener can trigger the kit. If it doesn't, no tool can force it.

## Background

- An aftermarket kit cannot receive the fob's radio signal. It only sees what the car's modules broadcast.
- The fob uses an encrypted rolling code, so it can't be cloned or replayed.
- On a Compass built without remote start, the wireless module may drop the x2 press internally and never put it on the bus.
- The key/remote functions may be handled by the WCM (Wireless Control Module), SKIM, or TIPM rather than a separate "RF hub". Confirm by VIN.

## Step 1: Log the CAN Bus

Who can do it:
- Remote start installer with a CAN analyzer (Fortin / iDatalink installers do this routinely)
- Auto electrician or locksmith shop with a CAN-capable scan tool
- You, with a cheap adapter

DIY hardware:
- CANable, Macchina M2, PEAK PCAN-USB, Kvaser, or a Panda
- ESP32 or Arduino with an MCP2515 (cheapest)
- A basic ELM327 dongle is poor for sniffing (it drops frames)

Where to connect:
- OBD-II port, pins 6 (CAN-H) and 14 (CAN-L): usually the 500 kbps CAN-C bus.
- Body and key messages may be on a slower body bus (CAN-IHS, 125 kbps) that is not on the OBD port. Not confirmed for the 2014 Compass. An installer would tap the harness at the WCM/TIPM.

Software (Linux/SocketCAN):

```
sudo ip link set can0 type can bitrate 500000
sudo ip link set up can0
candump -L can0 | tee compass.log
```

Procedure:
1. Ignition on.
2. Press x2 a few times.
3. Press lock and unlock as a control.
4. Diff the logs for frames that appear only on x2.

SavvyCAN also works for this.

Note: the dealer's wiTECH reads module data and configuration, but does not show raw bus traffic.

## Step 2: If an x2-Only Frame Appears

1. Record its ID and data bytes.
2. Build a small listener: ESP32/Arduino + MCP2515 (or CANable + a Pi) on the same bus.
3. When it sees that frame, it pulses a relay or transistor wired to the kit's trigger input.
4. Use a kit with a hardwired start trigger (most Compustar/Viper/Fortin units have a ground or positive pulse input for this).

Example Linux trigger sketch (SocketCAN, GPIO pulse). Replace `123` with the logged ID:

```
candump can0,123:7FF | while read -r _; do
  gpioset gpiochip0 17=1; sleep 0.5; gpioset gpiochip0 17=0
done
```

## Caveats

- The x2 frame may only exist on the body bus (not OBD pins 6/14), so you'd tap at the WCM/TIPM.
- Add debouncing so repeated frames don't re-trigger.
- Gate it on the kit's own safety logic. Don't bypass it.
- A car without remote start may never emit the frame.

## If No Frame Appears

Stop. Use one of:
- **Lock x3** (standard factory-fob trigger on Fortin, iDatalink, Compustar kits)
- **Kit's own remote or phone app** (DroneMobile, Fortin Smart Start, etc.)

## Related: Factory Enable Route

- Remote start is a module configuration. A dealer with wiTECH/StarSCAN can sometimes enable it, but it is not guaranteed.
- Needs automatic transmission, hood-ajar switch, and module support (WCM/PCM/TIPM).
- Ask the dealer to check on your VIN and get a price before they touch anything.
- Quick test: program the fob, press x2. No response means the module isn't set up for it.

## Fob Details

- 4-button Chrysler/Jeep head key (remote start x2, lock, unlock, panic).
- Likely FCC ID OHT692427AA, 315 MHz. Verify on the back of the fob.
- Must be programmed to the car (SKIM immobilizer) before it will start the engine.
