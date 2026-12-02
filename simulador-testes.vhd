library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_divisor_inteiro is
end entity tb_divisor_inteiro;

architecture teste of tb_divisor_inteiro is
    constant PERIODO : time := 10 ns;

    signal clk, rst, comece : std_logic := '0';
    signal dividendo, divisor : std_logic_vector(7 downto 0) := (others => '0');
    signal quociente, resto   : std_logic_vector(7 downto 0);
    signal erro_div0          : std_logic;
    signal hex0, hex1         : std_logic_vector(6 downto 0);

    signal fim_simulacao : boolean := false;
    signal erros         : integer := 0;
begin

    uut : entity work.divisor_inteiro
        port map (clk => clk, rst => rst, comece => comece,
                  dividendo => dividendo, divisor => divisor,
                  quociente => quociente, resto => resto,
                  erro_div0 => erro_div0, hex0 => hex0, hex1 => hex1);

    clk <= not clk after PERIODO/2 when not fim_simulacao else clk;

    process
        -- aplica uma divisao e confere o resultado
        procedure testa (a, b : integer) is
            variable q_esp, r_esp : integer;
        begin
            dividendo <= std_logic_vector(to_unsigned(a, 8));
            divisor   <= std_logic_vector(to_unsigned(b, 8));

            comece <= '1';
            wait for 2 * PERIODO;
            comece <= '0';

            if b = 0 then
                wait for 6 * PERIODO;
                if erro_div0 /= '1' then
                    report "ERRO: " & integer'image(a) & "/0 deveria ativar Erro_Div0"
                        severity error;
                    erros <= erros + 1;
                end if;
            else
                q_esp := a / b;
                r_esp := a mod b;
                wait for (2 * q_esp + 8) * PERIODO;
                if erro_div0 /= '0' or
                   to_integer(unsigned(quociente)) /= q_esp or
                   to_integer(unsigned(resto)) /= r_esp then
                    report "ERRO: " & integer'image(a) & "/" & integer'image(b)
                        severity error;
                    erros <= erros + 1;
                end if;
            end if;
        end procedure;
    begin
        rst <= '1';
        wait for 2 * PERIODO;
        rst <= '0';
        wait for PERIODO;

        testa(100, 7);     -- q=14 r=2
        testa(50, 0);      -- divisao por zero
        testa(10, 25);     -- dividendo < divisor
        testa(255, 1);     -- pior caso
        testa(0, 5);
        testa(64, 8);
        testa(255, 255);
        testa(77, 0);
        testa(9, 3); 
		  testa(200, 13);  -- erro volta a 0

        if erros = 0 then
            report "TODOS OS TESTES PASSARAM" severity note;
        else
            report "FALHAS: " & integer'image(erros) severity error;
        end if;

        fim_simulacao <= true;
        wait;
    end process;
end architecture teste;