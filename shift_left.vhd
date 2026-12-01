library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity shift_left_unit is
    Port (
        data_in  : in  STD_LOGIC_VECTOR(31 downto 0);
        shamt    : in  STD_LOGIC_VECTOR(4 downto 0);
        data_out : out STD_LOGIC_VECTOR(31 downto 0)
    );
end shift_left_unit;

architecture Behavioral of shift_left_unit is

begin

    data_out <= STD_LOGIC_VECTOR(
        SHIFT_LEFT(
            UNSIGNED(data_in),
            TO_INTEGER(UNSIGNED(shamt))
        )
    );

end Behavioral;