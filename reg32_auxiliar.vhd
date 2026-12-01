-- Registrador generico com reset assincrono e habilitacao de escrita
-- Usado para: PC, IR, MDR, A, B, SaidaULA e PCback
library ieee;
use ieee.std_logic_1164.all;

entity reg32 is
    generic (WSIZE : natural := 32);
    port (
        clk, rst, we : in  std_logic;
        d            : in  std_logic_vector(WSIZE-1 downto 0);
        q            : out std_logic_vector(WSIZE-1 downto 0)
    );
end reg32;

architecture rtl of reg32 is
    signal r : std_logic_vector(WSIZE-1 downto 0) := (others => '0');
begin
    q <= r;

    process (clk, rst)
    begin
        if rst = '1' then
            r <= (others => '0');
        elsif rising_edge(clk) then
            if we = '1' then
                r <= d;
            end if;
        end if;
    end process;
end rtl;
