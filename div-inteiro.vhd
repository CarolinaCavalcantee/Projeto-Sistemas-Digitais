library ieee;
use ieee.std_logic_1164.all;

entity divisor_inteiro is
    port (
        clk       : in  std_logic;
        rst       : in  std_logic;
        comece    : in  std_logic;
        dividendo : in  std_logic_vector(7 downto 0);
        divisor   : in  std_logic_vector(7 downto 0);

        quociente : out std_logic_vector(7 downto 0);
        resto     : out std_logic_vector(7 downto 0);
        erro_div0 : out std_logic;
        hex0      : out std_logic_vector(6 downto 0);   -- quociente, digito baixo
        hex1      : out std_logic_vector(6 downto 0)    -- quociente, digito alto
    );
end entity divisor_inteiro;

architecture estrutural of divisor_inteiro is

    component bloco_controle is
        port (
            clk, rst    : in  std_logic;
            comece      : in  std_logic;
            div_zero    : in  std_logic;
            maior_igual : in  std_logic;
            sel_r, ld_r, clr_q, inc_q, ld_erro, d_erro : out std_logic
        );
    end component;

    component bloco_operacional is
        port (
            clk, rst    : in  std_logic;
            dividendo   : in  std_logic_vector(7 downto 0);
            divisor     : in  std_logic_vector(7 downto 0);
            sel_r, ld_r, clr_q, inc_q, ld_erro, d_erro : in std_logic;
            div_zero    : out std_logic;
            maior_igual : out std_logic;
            quociente   : out std_logic_vector(7 downto 0);
            resto       : out std_logic_vector(7 downto 0);
            erro_div0   : out std_logic
        );
    end component;

    component decodificador_7seg is
        port (
            digito : in  std_logic_vector(3 downto 0);
            seg    : out std_logic_vector(6 downto 0)
        );
    end component;

    -- fios internos
    signal s_sel_r, s_ld_r, s_clr_q, s_inc_q, s_ld_erro, s_d_erro : std_logic;
    signal s_div_zero, s_maior_igual : std_logic;
    signal s_quociente : std_logic_vector(7 downto 0);

begin

    controle : bloco_controle
        port map (clk => clk, rst => rst, comece => comece,
                  div_zero => s_div_zero, maior_igual => s_maior_igual,
                  sel_r => s_sel_r, ld_r => s_ld_r, clr_q => s_clr_q,
                  inc_q => s_inc_q, ld_erro => s_ld_erro, d_erro => s_d_erro);

    operacional : bloco_operacional
        port map (clk => clk, rst => rst,
                  dividendo => dividendo, divisor => divisor,
                  sel_r => s_sel_r, ld_r => s_ld_r, clr_q => s_clr_q,
                  inc_q => s_inc_q, ld_erro => s_ld_erro, d_erro => s_d_erro,
                  div_zero => s_div_zero, maior_igual => s_maior_igual,
                  quociente => s_quociente, resto => resto, erro_div0 => erro_div0);

    -- quociente em hexadecimal nos 2 displays
    disp_baixo : decodificador_7seg port map (digito => s_quociente(3 downto 0), seg => hex0);
    disp_alto  : decodificador_7seg port map (digito => s_quociente(7 downto 4), seg => hex1);

    quociente <= s_quociente;

end architecture estrutural;