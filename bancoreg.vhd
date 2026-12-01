-- Banco de registradores 32 x 32. Escrita sincrona, leitura combinacional.
-- x0 sempre le 0 e nunca e escrito.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity bancoreg is
    port (
        clk, we       : in  std_logic;
        rs1, rs2, rd  : in  std_logic_vector(4 downto 0);
        wdata         : in  std_logic_vector(31 downto 0);
        r1, r2        : out std_logic_vector(31 downto 0)
    );
end bancoreg;

architecture rtl of bancoreg is
    type reg_array is array (0 to 31) of std_logic_vector(31 downto 0);
    signal regs : reg_array := (others => (others => '0'));
begin
    process (clk)
    begin
        if rising_edge(clk) then
            if we = '1' and rd /= "00000" then
                regs(to_integer(unsigned(rd))) <= wdata;
            end if;
        end if;
    end process;

    r1 <= (others => '0') when rs1 = "00000" else regs(to_integer(unsigned(rs1)));
    r2 <= (others => '0') when rs2 = "00000" else regs(to_integer(unsigned(rs2)));
end rtl;
