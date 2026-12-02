# ============================================================
# iniciar.do - prepara o teste interativo no Questa
# Uso (no console do Questa, depois de abrir a simulacao pelo Quartus):
#   do {C:/Users/Home/Desktop/Carolina/P3/Sistemas digitais/Files-projeto-AB2/iniciar.do}
# Depois e so digitar:  testa 200 13
# ============================================================
quit -sim
vcom -93 {C:/Users/Home/Desktop/Carolina/P3/Sistemas digitais/Files-projeto-AB2/testes-xey.vhd}
vsim -voptargs=+acc work.tb_interativo
add wave -r /tb_interativo/*
run 50 ns
source {C:/Users/Home/Desktop/Carolina/P3/Sistemas digitais/Files-projeto-AB2/comandoxey.tcl}
