# Run from the extracted testbench folder in ModelSim Transcript:
# do run_keyboard_test.do

if {![file isdirectory work]} { vlib work }
vmap work work

# Compile the latest uploaded modules and the movement testbench.
vlog PS2_Controller.v Altera_UP_PS2_Data_In.v Altera_UP_PS2_Command_Out.v
vlog keyboardinput.v playermovement.v shooting.v trajectory.v puckpossession.v goal_detection.v
vlog keyboard_test.v tb_keyboard_test.v

# Keep internal signals visible so testbench force and Wave work.
vsim -voptargs=+acc work.tb_keyboard_test
view wave

add wave sim:/tb_keyboard_test/CLOCK_50
add wave sim:/tb_keyboard_test/KEY
add wave sim:/tb_keyboard_test/dut/w_down
add wave sim:/tb_keyboard_test/dut/a_down
add wave sim:/tb_keyboard_test/dut/s_down
add wave sim:/tb_keyboard_test/dut/d_down
add wave sim:/tb_keyboard_test/dut/u_move/enable60
add wave -radix unsigned sim:/tb_keyboard_test/dut/player_x
add wave -radix unsigned sim:/tb_keyboard_test/dut/player_y
add wave -radix unsigned sim:/tb_keyboard_test/dut/puck_x
add wave -radix unsigned sim:/tb_keyboard_test/dut/puck_y
add wave -radix unsigned sim:/tb_keyboard_test/dut/aim
add wave sim:/tb_keyboard_test/dut/shoot
add wave -radix unsigned sim:/tb_keyboard_test/dut/shot_power

# The supplied testbench uses $stop at the end of its WASD sequence.
run -all
wave zoom full
