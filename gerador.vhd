library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity genImm32 is
  port (
    instr : in  std_logic_vector(31 downto 0);
    imm32 : out signed(31 downto 0));
end genImm32;

architecture a of genImm32 is
    signal opcode : std_logic_vector(6 downto 0);
    signal rs2 : std_logic_vector(4 downto 0);
    signal rs1 : std_logic_vector(4 downto 0);
    signal func3 : std_logic_vector(2 downto 0);
    signal func7 : std_logic_vector(6 downto 0);
    signal rd : std_logic_vector(4 downto 0);
    type FORMAT_RV is ( R_type, I_type, I_type_2, S_type, SB_type, UJ_type, U_type );

    signal imm_pre : FORMAT_RV;
begin
    func7 <= instr(31 downto 25);
    rs2 <= instr(24 downto 20);
    rs1 <= instr(19 downto 15);
    func3 <= instr(14 downto 12);
    rd <= instr(11 downto 7);
    opcode <= instr(6 downto 0);

process(instr)
begin
case instr(6 downto 0) is
    when "0110011" => imm_pre <= R_type;
    when "0000011" | "1100111" => imm_pre <= I_type;
    when "0010011" =>
        if (instr(14 downto 12) = "101") and (instr(30) = '1') then
            imm_pre <= I_type_2;
        else
            imm_pre <= I_type;
        end if;
    when "0100011" => imm_pre <= S_type;
    when "1100011" => imm_pre <= SB_type;
    when "0110111" | "0010111" => imm_pre <= U_type;  -- LUI, AUIPC
    when "1101111" => imm_pre <= UJ_type;
    when others => imm_pre <= R_type;
end case;
end process;

    with imm_pre select
        imm32 <= (others => '0') when R_type,
            resize(signed(instr(31 downto 20)), 32) when I_type,
            signed(resize(unsigned(rs2), 32)) when I_type_2,
            resize(signed(func7 & rd), 32) when S_type,
            resize(signed(instr(31) & instr(7) & instr(30 downto 25) & instr(11 downto 8) & '0'), 32) when SB_type,
            signed(instr(31 downto 12) & x"000") when U_type,
            resize(signed(instr(31) & instr(19 downto 12) & instr(20) & instr(30 downto 21) & '0'), 32) when UJ_type;


end a;
