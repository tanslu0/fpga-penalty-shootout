# ModelSim Intel FPGA Edition: do run_puckpossession_edge.do
catch {quit -sim}
if {![file isdirectory work]} {vlib work}
vmap work work
vlog puckpossession.v tb_puckpossession_edge.v
vsim -voptargs=+acc work.tb_puckpossession_edge
view wave
add wave sim:/tb_puckpossession_edge/CLOCK_50
add wave sim:/tb_puckpossession_edge/resetn
add wave -radix unsigned sim:/tb_puckpossession_edge/player_x
add wave -radix unsigned sim:/tb_puckpossession_edge/player_y
add wave sim:/tb_puckpossession_edge/shoot
add wave -radix unsigned sim:/tb_puckpossession_edge/vx
add wave -radix unsigned sim:/tb_puckpossession_edge/vy
add wave sim:/tb_puckpossession_edge/stop_puck
add wave sim:/tb_puckpossession_edge/puck_active
add wave -radix unsigned sim:/tb_puckpossession_edge/puck_x
add wave -radix unsigned sim:/tb_puckpossession_edge/puck_y
add wave -radix unsigned sim:/tb_puckpossession_edge/dut/dx
add wave -radix unsigned sim:/tb_puckpossession_edge/dut/dy
run -all
wave zoom full
