library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity bloco_operacional is
    port (
        clk         : in  std_logic;
        rst         : in  std_logic;                      

        dividendo   : in  std_logic_vector(7 downto 0);
        divisor     : in  std_logic_vector(7 downto 0);

        sel_r       : in  std_logic;  -- '0' resto <= dividendo ; '1' resto <= resto - divisor
        ld_r        : in  std_logic;  -- carga do resto
        clr_q       : in  std_logic;  -- zera o quociente
        inc_q       : in  std_logic;  -- incrementa quociente 
        ld_erro     : in  std_logic;  -- carga do registrador de erro
        d_erro      : in  std_logic;  -- valor a carregar no regErro

        div_zero    : out std_logic;  -- '1' quando divisor = 0
        maior_igual : out std_logic;  -- '1' quando resto >= divisor

        quociente   : out std_logic_vector(7 downto 0);
        resto       : out std_logic_vector(7 downto 0);
        erro_div0   : out std_logic
    );
end entity bloco_operacional;

architecture comportamento of bloco_operacional is
    signal reg_resto     : unsigned(7 downto 0);   -- regResto
    signal reg_quociente : unsigned(7 downto 0);   -- regQuociente
    signal reg_erro      : std_logic;              -- regErro

    signal resultado_sub : unsigned(7 downto 0);   -- resto - divisor
    signal entrada_resto : unsigned(7 downto 0);   -- saida do mux
begin

    -- Subtrator
    resultado_sub <= reg_resto - unsigned(divisor);

    -- Mux: sel_r 
    entrada_resto <= unsigned(dividendo) when sel_r = '0' else resultado_sub;

    -- Comparador: divisor = 0 ?
    div_zero <= '1' when unsigned(divisor) = 0 else '0';

    -- Comparador: resto >= divisor ?
    maior_igual <= '1' when reg_resto >= unsigned(divisor) else '0';

    -- RegResto
    process (clk, rst)
    begin
        if rst = '1' then
            reg_resto <= (others => '0');
        elsif rising_edge(clk) then
            if ld_r = '1' then
                reg_resto <= entrada_resto;
            end if;
        end if;
    end process;

    -- RegQuociente (zera ou incrementa)
    process (clk, rst)
    begin
        if rst = '1' then
            reg_quociente <= (others => '0');
        elsif rising_edge(clk) then
            if clr_q = '1' then
                reg_quociente <= (others => '0');
            elsif inc_q = '1' then
                reg_quociente <= reg_quociente + 1;
            end if;
        end if;
    end process;

    --regErro
    process (clk, rst)
    begin
        if rst = '1' then
            reg_erro <= '0';
        elsif rising_edge(clk) then
            if ld_erro = '1' then
                reg_erro <= d_erro;
            end if;
        end if;
    end process;

    -- Ligacao saidas
    quociente <= std_logic_vector(reg_quociente);
    resto     <= std_logic_vector(reg_resto);
    erro_div0 <= reg_erro;

end architecture comportamento;