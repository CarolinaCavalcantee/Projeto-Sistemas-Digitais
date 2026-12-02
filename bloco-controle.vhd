library ieee;
use ieee.std_logic_1164.all;

entity bloco_controle is
    port (
        clk         : in  std_logic;
        rst         : in  std_logic;
        comece      : in  std_logic;
        div_zero    : in  std_logic;   -- status do operacional
        maior_igual : in  std_logic;   -- status do operacional

        sel_r       : out std_logic;
        ld_r        : out std_logic;
        clr_q       : out std_logic;
        inc_q       : out std_logic;
        ld_erro     : out std_logic;
        d_erro      : out std_logic
    );
end entity bloco_controle;

architecture comportamento of bloco_controle is
    type tipo_estado is (q0, q1, q2, q3, q4, q5);
    signal estado_atual   : tipo_estado;
    signal proximo_estado : tipo_estado;
begin

    -- Registrador de estado
    process (clk, rst)
    begin
        if rst = '1' then
            estado_atual <= q0;
        elsif rising_edge(clk) then
            estado_atual <= proximo_estado;
        end if;
    end process;

    -- proximo estado
    process (estado_atual, comece, div_zero, maior_igual)
    begin
        case estado_atual is
            when q0 =>
                if comece = '1' then proximo_estado <= q1;
                else                 proximo_estado <= q0;
                end if;

            when q1 =>
                if div_zero = '1' then proximo_estado <= q2;   -- divisor = 0
                else                   proximo_estado <= q3;   -- divisor /= 0
                end if;

            when q2 => proximo_estado <= q0;                   -- fim com erro

            when q3 => proximo_estado <= q4;

            when q4 =>
                if maior_igual = '1' then proximo_estado <= q5; -- ainda subtrai
                else                      proximo_estado <= q0; -- fim da divisao
                end if;

            when q5 => proximo_estado <= q4;
        end case;
    end process;

    -- Logica de saida, so depende do estado: Moore
    process (estado_atual)
    begin
        -- tudo desligado
        sel_r   <= '0';
        ld_r    <= '0';
        clr_q   <= '0';
        inc_q   <= '0';
        ld_erro <= '0';
        d_erro  <= '0';

        case estado_atual is
            when q2 =>                      -- Erro_Div0 <= 1
                ld_erro <= '1';
                d_erro  <= '1';

            when q3 =>                      -- Erro_Div0 <= 0, q <= 0, resto <= dividendo
                ld_erro <= '1';
                d_erro  <= '0';
                clr_q   <= '1';
                sel_r   <= '0';
                ld_r    <= '1';

            when q5 =>                      -- resto <= resto - divisor ; q <= q + 1
                sel_r   <= '1';
                ld_r    <= '1';
                inc_q   <= '1';

            when others =>                  -- q0, q1, q4: nada a comandar
                null;
        end case;
    end process;

end architecture comportamento;