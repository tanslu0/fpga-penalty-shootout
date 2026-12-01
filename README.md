# ECE241 FPGA Hockey Penalty Shootout

A single-player hockey shootout game developed in Verilog for the DE1-SoC FPGA board as an ECE241 final project. The game uses a PS/2 keyboard for controls and a VGA monitor to display the rink, players, and scoreboard.

## Gameplay

Score **3 goals within 5 attempts** to win.

1. Move the player into position using WASD.
2. Adjust the shooting direction using J and L.
3. Hold K to charge the shot, then release it to shoot.
4. Try to beat the goalie before running out of attempts.

The next round begins automatically after each result. Goalie saves, missed shots, rink-boundary hits, and shot timeouts count as unsuccessful attempts. Press R to restart the match.

## Controls

| Action | Keyboard | FPGA Board |
| --- | --- | --- |
| Move up | W | SW[0] |
| Move left | A | SW[1] |
| Move down | S | SW[2] |
| Move right | D | SW[3] |
| Increase aim angle | J | KEY[2] |
| Decrease aim angle | L | KEY[3] |
| Charge and shoot | Hold and release K | Hold and release KEY[1] |
| Reset match | R | KEY[0] |

## Features

- Player movement with rink boundaries.
- Adjustable shooting angle and charge-based shot power.
- Puck trajectory calculated using a sine lookup table.
- Goalie tracking with a reaction delay and pseudorandom speed.
- Goal detection and goalie collision detection.
- Automatic round resets and win/loss tracking.
- VGA graphics with an aiming indicator and scoreboard.
- LED charge indicators and seven-segment shot-power display.

## Design Overview

The system runs on the board's 50 MHz clock, with movement and aiming updated at approximately 60 Hz.

Before shooting, the puck follows the player. When a shot is released, the puck captures its velocity and direction. The `stop_puck` signal holds the puck in place after a result or when the round ends.

The goalie tracks the player before the shot. Once the puck is released, the goalie waits six movement updates before tracking the puck. A 16-bit linear feedback shift register (LFSR) generates a pseudorandom speed, which remains fixed during the shot.

Gameplay uses a 640 × 480 coordinate space. The renderer scales these positions to a 160 × 120 framebuffer with 9-bit RGB colour.

## Main Modules

| File | Function |
| --- | --- |
| `top.v` | Connects the modules and contains the VGA renderer. |
| `keyboardinput.v` | Decodes keyboard presses and releases. |
| `playermovement.v` | Controls player movement and boundaries. |
| `shooting.v` | Handles aiming, charging, and shot release. |
| `trajectory.v` | Converts shooting angle and power into velocity components. |
| `puckpossession.v` | Controls puck possession, movement, and stopping. |
| `goalieSpeed.v` | Generates pseudorandom goalie speeds. |
| `goaliemovement.v` | Controls goalie tracking and reaction delay. |
| `goaliesavedetection.v` | Detects overlap between the puck and goalie. |
| `goal_detection.v` | Detects goals and misses at the goal line. |
| `scoreboard.v` | Tracks goals, attempts, round transitions, and match results. |
| `scoreboard_mif.v` | Displays scoreboard graphics and messages. |
| `background_rom.v` | Stores the rink background graphics. |

## Hardware and Software

- DE1-SoC FPGA board
- VGA monitor and cable
- PS/2 keyboard
- Quartus Prime with Cyclone V support
- ModelSim or Questa for simulation

The project also requires the VGA adapter and PS/2 controller support modules, the board pin assignments, and the following graphics files:

- `rink.mif`
- `scoreboard_art.mif`

## Running the Game

1. Open the project in Quartus.
2. Set `top` as the top-level entity.
3. Ensure all Verilog sources, support modules, and pin assignments are included.
4. Check that the ROM initialization paths point to the correct MIF files.
5. Compile the project and program the DE1-SoC with the generated `.sof` file.
6. Connect the VGA monitor and PS/2 keyboard.
7. Press KEY[0] to reset and begin playing.

## Simulation

The testbenches cover player movement, shooting, trajectory calculations, puck movement, goalie behaviour, keyboard decoding, and goal detection.

Edge cases include:

- Movement at rink boundaries.
- Opposing movement keys.
- Aim-angle wraparound.
- Shot-power thresholds.
- Puck and goalie overlap boundaries.
- Partial and complete goal-line crossings.
- Reset behaviour.

Some testbenches print PASS/FAIL results, while others are intended for waveform inspection. Several accelerate simulation by forcing the movement enable high.

Example ModelSim commands for the trajectory test:

    vlib work
    vlog trajectory.v tb_trajectory_edge.v
    vsim work.tb_trajectory_edge
    add wave sim:/tb_trajectory_edge/*
    run -all

Adjust file paths to match the repository layout. Older testbenches may need their port connections and expected values updated to match the current modules.
