# ============================================================
# testa.tcl - comando "testa A B" para o Questa
# Uso (no console do Questa):   testa 200 13
# Faz: coloca A no dividendo, B no divisor, da um pulso em comece,
# espera a divisao terminar e mostra o resultado e o esperado.
# ============================================================
proc testa {a b} {

    force -freeze /tb_interativo/dividendo 10#$a 0
    force -freeze /tb_interativo/divisor   10#$b 0

    force -freeze /tb_interativo/comece 1 0
    run 20 ns
    force -freeze /tb_interativo/comece 0 0

    if {$b == 0} {
        set ciclos 6
    } else {
        set ciclos [expr {2 * ($a / $b) + 8}]
    }
    run [expr {$ciclos * 10}] ns

    set qh [string map {"\"" "" "'" ""} [examine -hex /tb_interativo/quociente]]
    set rh [string map {"\"" "" "'" ""} [examine -hex /tb_interativo/resto]]
    set er [string map {"\"" "" "'" ""} [examine /tb_interativo/erro_div0]]
    
    regsub {^[0-9]+h} $qh {} qh
    regsub {^[0-9]+h} $rh {} rh
    scan $qh %x q
    scan $rh %x r

    puts "Teste: $a / $b -> quociente = $q (hex $qh), resto = $r, erro_div0 = $er"
}