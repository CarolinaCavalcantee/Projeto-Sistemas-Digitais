# Divisão inteira por subtrações sucessivas em VHDL
Circuito digital que calcula a divisão inteira entre dois números de 8 bits sem sinal, obtendo quociente e resto por subtrações sucessivas. O projeto segue a metodologia RTL: algoritmo, FSMD, FSM de baixo nível e separação em bloco de controle (FSM de Moore) e bloco operacional (caminho de dados), tudo descrito em VHDL.

- Disciplina: Sistemas Digitais
- Professor: Bruno Costa e Silva Nogueira
- Autoras: Ana Carolina Cavalcante de Jesus e Maria Luísa Nunes Silva Nunes de Souza

## Especificação

| Tipo | Sinal | Largura | Descrição |
| --- | --- | --- | --- |
| Entrada | `clk` | 1 bit | clock |
| Entrada | `rst` | 1 bit | reset assíncrono, ativo em `'1'` |
| Entrada | `comece` | 1 bit | inicia a divisão |
| Entrada | `dividendo` | 8 bits | número a ser dividido |
| Entrada | `divisor` | 8 bits | número que divide |
| Saída | `quociente` | 8 bits | resultado, mostrado em hexadecimal nos displays de 7 segmentos |
| Saída | `resto` | 8 bits | resto da divisão |
| Saída | `erro_div0` | 1 bit | vale 1 quando o divisor é zero (LED) |
| Saída | `hex0`, `hex1` | 7 bits cada | segmentos dos dois displays (ativos em nível baixo) |

Se o divisor for zero, a divisão não é realizada e `erro_div0` é ativado.

## Algoritmo

```c
while (1) {
    while (!comece);                    // espera
    if (Divisor == 0) {
        Erro_Div0 = 1;
    } else {
        Erro_Div0 = 0; quociente = 0; resto = Dividendo;
        while (resto >= Divisor) {
            resto = resto - Divisor;
            quociente = quociente + 1;
        }
    }
}
```

Os valores satisfazem `Dividendo = Divisor * quociente + resto`, com `resto < Divisor`.

## Arquitetura

O topo (`divisor_inteiro`) liga quatro instâncias:

```text
tb_divisor_inteiro            (testbench)
  |
  +-- uut : divisor_inteiro   (topo)
        |
        +-- controle    : bloco_controle      FSM de Moore, estados q0 a q5
        +-- operacional : bloco_operacional   registradores, mux, subtrator, comparadores
        +-- disp_baixo  : decodificador_7seg  quociente[3..0] -> hex0
        +-- disp_alto   : decodificador_7seg  quociente[7..4] -> hex1
```

O controle e o operacional se comunicam por 8 sinais.

| Sinal | Sentido | Função |
| --- | --- | --- |
| `sel_r` | controle para operacional | escolhe a entrada do resto: 0 = dividendo, 1 = `resto - divisor` |
| `ld_r` | controle para operacional | grava o registrador do resto |
| `clr_q` | controle para operacional | zera o quociente |
| `inc_q` | controle para operacional | soma 1 ao quociente |
| `ld_erro` | controle para operacional | grava o registrador de erro |
| `d_erro` | controle para operacional | valor a gravar no registrador de erro |
| `div_zero` | operacional para controle | vale 1 quando `divisor = 0` |
| `maior_igual` | operacional para controle | vale 1 quando `resto >= divisor` |

### Máquina de estados (Moore)

| Estado | Significado |
| --- | --- |
| q0 | espera `comece` (estado inicial) |
| q1 | decide se o divisor é zero |
| q2 | divisor zero: ativa `erro_div0` |
| q3 | inicialização: erro = 0, quociente = 0, resto = dividendo |
| q4 | decide se `resto >= divisor` |
| q5 | `resto = resto - divisor` e `quociente = quociente + 1` |

| Estado atual | Condição | Próximo estado |
| --- | --- | --- |
| q0 | `comece = 0` | q0 |
| q0 | `comece = 1` | q1 |
| q1 | `div_zero = 1` | q2 |
| q1 | `div_zero = 0` | q3 |
| q2 | sempre | q0 |
| q3 | sempre | q4 |
| q4 | `maior_igual = 1` | q5 |
| q4 | `maior_igual = 0` | q0 |
| q5 | sempre | q4 |

Comandos ativos em cada estado:

| Estado | `sel_r` | `ld_r` | `clr_q` | `inc_q` | `ld_erro` | `d_erro` |
| --- | --- | --- | --- | --- | --- | --- |
| q0 | 0 | 0 | 0 | 0 | 0 | 0 |
| q1 | 0 | 0 | 0 | 0 | 0 | 0 |
| q2 | 0 | 0 | 0 | 0 | 1 | 1 |
| q3 | 0 | 1 | 1 | 0 | 1 | 0 |
| q4 | 0 | 0 | 0 | 0 | 0 | 0 |
| q5 | 1 | 1 | 0 | 1 | 0 | 0 |

Uma divisão válida leva `2q + 4` ciclos de clock, em que `q` é o quociente. A divisão por zero leva 3 ciclos.

## Arquivos

Os nomes dos arquivos usam hífen, e os das entidades usam sublinhado. O Quartus pede o nome da **entidade** como topo.

| Arquivo | Entidade | Papel |
| --- | --- | --- |
| `div-inteiro.vhd` | `divisor_inteiro` | topo: liga todas as peças |
| `bloco-controle.vhd` | `bloco_controle` | FSM de Moore (q0 a q5) |
| `bloco-operacional.vhd` | `bloco_operacional` | registradores, multiplexador, subtrator e comparadores |
| `decodificador.vhd` | `decodificador_7seg` | converte um dígito hexadecimal em segmentos de 7 segmentos |
| `simulador-testes.vhd` | `tb_divisor_inteiro` | testbench, usado somente em simulação |
| `Projeto-AB2.qpf`, `Projeto-AB2.qsf` | | arquivos do projeto Quartus |

## Como executar

Ferramentas: Quartus Prime Lite 21.1 e Questa Intel FPGA Starter Edition. Família configurada no projeto: Cyclone V, dispositivo 5CGXFC7C7F23C8.

### Compilar

1. Abra `Projeto-AB2.qpf` no Quartus.
2. Confira em Assignments > Settings > General que o *Top-level entity* é `divisor_inteiro`.
3. Execute Processing > Start Compilation.

### Simular

1. Em Assignments > Settings > EDA Tool Settings > Simulation, a ferramenta deve ser Questa Intel FPGA e o formato, VHDL. O testbench configurado é `tb_divisor_inteiro`, no arquivo `simulador-testes.vhd`.
2. Execute Tools > Run Simulation Tool > RTL Simulation.
3. No Questa, adicione os sinais às ondas e rode até o fim. Ao final, o Transcript mostra `TODOS OS TESTES PASSARAM`.

Pelo console do Questa, com os arquivos na pasta atual:

```text
vlib work
vcom -93 bloco-controle.vhd bloco-operacional.vhd decodificador.vhd
vcom -93 div-inteiro.vhd simulador-testes.vhd
vsim work.tb_divisor_inteiro
add wave -r sim:/tb_divisor_inteiro/*
run -all
```

Para testar outra divisão, acrescente uma chamada `testa(dividendo, divisor);` no processo principal do testbench, antes da conferência final, e rode de novo.

## Testes

O testbench aplica nove divisões e compara quociente, resto e `erro_div0` com os valores esperados, calculados com os operadores `/` e `mod` do VHDL.

| Divisão | Quociente | Resto | `erro_div0` | Caso testado |
| --- | --- | --- | --- | --- |
| 100 / 7 | 14 (0E) | 2 | 0 | caso geral |
| 50 / 0 | inalterado | inalterado | 1 | divisor zero |
| 10 / 25 | 0 | 10 | 0 | dividendo menor que o divisor |
| 255 / 1 | 255 (FF) | 0 | 0 | pior caso |
| 0 / 5 | 0 | 0 | 0 | dividendo zero |
| 64 / 8 | 8 | 0 | 0 | divisão exata |
| 255 / 255 | 1 | 0 | 0 | dividendo igual ao divisor |
| 77 / 0 | inalterado | inalterado | 1 | divisor zero |
| 9 / 3 | 3 | 0 | 0 | o erro volta a 0 |

Resultado obtido na simulação: todos os testes passaram, e a simulação termina em 6510 ns.

## Limitações

- O quociente aparece em hexadecimal nos displays, não em decimal.
- O divisor é lido diretamente da entrada durante a divisão, sem registrador. Ele deve ficar estável até o fim.
- Com `comece` mantido em 1, a divisão se repete ao terminar.
- Em divisão por zero, `quociente` e `resto` mantêm os valores da divisão anterior.
- O circuito foi validado por simulação e não foi gravado em placa. Não há atribuição de pinos no projeto.

## Observações sobre o repositório

Alguns arquivos não fazem parte do projeto e podem ser removidos:

- `Projeto-AB2.vhd` e `bloco-controle.vhd.bak` são cópias idênticas de `bloco-operacional.vhd`, com a mesma entidade, e não estão na lista de arquivos do projeto.
- `Projeto-AB2_nativelink_simulation.rpt` e `Projeto-AB2_description.txt` são arquivos gerados pelo Quartus.
