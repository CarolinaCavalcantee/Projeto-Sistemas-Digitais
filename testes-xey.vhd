library ieee;
use ieee.std_logic_1164.all;

entity tb_interativo is
end entity tb_interativo;

architecture teste of tb_interativo is
    constant PERIODO : time := 10 ns;

    signal clk       : std_logic := '0';
    signal rst       : std_logic := '1';           -- comeca em reset
    signal comece    : std_logic := '0';
    signal dividendo : std_logic_vector(7 downto 0) := (others => '0');
    signal divisor   : std_logic_vector(7 downto 0) := (others => '0');

 
    signal quociente : std_logic_vector(7 downto 0);
    signal resto     : std_logic_vector(7 downto 0);
    signal erro_div0 : std_logic;
    signal hex0, hex1 : std_logic_vector(6 downto 0);
begin
    clk <= not clk after PERIODO / 2;

    rst <= '0' after 25 ns;
    uut : entity work.divisor_inteiro
        port map (
            clk       => clk,
            rst       => rst,
            comece    => comece,
            dividendo => dividendo,
            divisor   => divisor,
            quociente => quociente,
            resto     => resto,
            erro_div0 => erro_div0,
            hex0      => hex0,
            hex1      => hex1
        );
end architecture teste;