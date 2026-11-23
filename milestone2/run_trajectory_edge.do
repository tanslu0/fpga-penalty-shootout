# ModelSim Intel FPGA Edition: do run_trajectory_edge.do
catch {quit -sim}
if {![file isdirectory work]} {vlib work}
vmap work work
vlog trajectory.v tb_trajectory_edge.v
vsim -voptargs=+acc work.tb_trajectory_edge
view wave
add wave -radix unsigned sim:/tb_trajectory_edge/angle
add wave -radix unsigned sim:/tb_trajectory_edge/power
add wave -radix unsigned sim:/tb_trajectory_edge/vx
add wave -radix unsigned sim:/tb_trajectory_edge/vy
add wave sim:/tb_trajectory_edge/x_negative
add wave sim:/tb_trajectory_edge/y_negative
run -all
wave zoom full
