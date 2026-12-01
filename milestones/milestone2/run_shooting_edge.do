# ModelSim Intel FPGA Edition: do run_shooting_edge.do
catch {quit -sim}
if {![file isdirectory work]} {vlib work}
vmap work work
vlog shooting.v tb_shooting_edge.v
vsim -voptargs=+acc work.tb_shooting_edge
view wave
add wave sim:/tb_shooting_edge/CLOCK_50
add wave sim:/tb_shooting_edge/KEY
add wave sim:/tb_shooting_edge/j
add wave sim:/tb_shooting_edge/k
add wave sim:/tb_shooting_edge/l
add wave -radix unsigned sim:/tb_shooting_edge/aim
add wave -radix unsigned sim:/tb_shooting_edge/dut/count
add wave -radix unsigned sim:/tb_shooting_edge/shot_power
add wave sim:/tb_shooting_edge/shoot
run -all
wave zoom full
