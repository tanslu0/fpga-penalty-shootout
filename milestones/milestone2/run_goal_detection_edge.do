# ModelSim Intel FPGA Edition: do run_goal_detection_edge.do
catch {quit -sim}
if {![file isdirectory work]} {vlib work}
vmap work work
vlog goal_detection.v tb_goal_detection_edge.v
vsim -voptargs=+acc work.tb_goal_detection_edge
view wave
add wave sim:/tb_goal_detection_edge/CLOCK_50
add wave sim:/tb_goal_detection_edge/resetn
add wave -radix unsigned sim:/tb_goal_detection_edge/puck_x
add wave -radix unsigned sim:/tb_goal_detection_edge/puck_y
add wave sim:/tb_goal_detection_edge/puck_active
add wave -radix unsigned sim:/tb_goal_detection_edge/dut/state
add wave sim:/tb_goal_detection_edge/goal
add wave sim:/tb_goal_detection_edge/miss
run -all
wave zoom full
