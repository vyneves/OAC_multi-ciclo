library ieee;
use ieee.std_logic_1164.all;

entity tb_riscv is end entity;

architecture sim of tb_riscv is
  signal clk : std_logic := '0';
  signal rst : std_logic := '1';
  signal pc, ir : std_logic_vector(31 downto 0);
begin
  dut : entity work.riscv_multiciclo
    port map (clk => clk, rst => rst, dbg_pc => pc, dbg_ir => ir);

  clk <= not clk after 5 ns;          -- período de 10 ns

  process
  begin
    rst <= '1';
    wait for 22 ns;
    rst <= '0';
    wait;
  end process;
end architecture;