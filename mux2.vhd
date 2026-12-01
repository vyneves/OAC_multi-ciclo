library ieee;
use ieee.std_logic_1164.all;

entity mux2 is
    generic (WSIZE : natural := 32);
    port (
        sel    : in  std_logic;
        d0, d1 : in  std_logic_vector(WSIZE-1 downto 0);
        y      : out std_logic_vector(WSIZE-1 downto 0)
    );
end mux2;

architecture rtl of mux2 is
begin
    y <= d0 when sel = '0' else d1;
end rtl;
