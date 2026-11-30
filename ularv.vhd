library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;

entity ulaRV is
  generic (WSIZE : natural := 32);
  port (
         opcode : in std_logic_vector(3 downto 0);
         A, B : in std_logic_vector(WSIZE-1 downto 0);
         Z : out std_logic_vector(WSIZE-1 downto 0);
         cond : out std_logic);
end ulaRV;

architecture behavorial of ulaRV is
  signal a32 : std_logic_vector(31 downto 0);
  signal bool : std_logic;
  signal zero : std_logic;
  constant ADD_OP : std_logic_vector(3 downto 0) := "0000";
  constant SUB_OP : std_logic_vector(3 downto 0) := "0001";
  constant AND_OP : std_logic_vector(3 downto 0) := "0010";
  constant OR_OP : std_logic_vector(3 downto 0) := "0011";
  constant XOR_OP : std_logic_vector(3 downto 0) := "0100";
  constant SLL_OP : std_logic_vector(3 downto 0) := "0101";
  constant SRL_OP : std_logic_vector(3 downto 0) := "0110";
  constant SRA_OP : std_logic_vector(3 downto 0) := "0111";
  constant SLT_OP : std_logic_vector(3 downto 0) := "1000";
  constant SLTU_OP : std_logic_vector(3 downto 0) := "1001";
  constant SGE_OP : std_logic_vector(3 downto 0) := "1010";
  constant SGEU_OP : std_logic_vector(3 downto 0) := "1011";
  constant SEQ_OP : std_logic_vector(3 downto 0) := "1100";
  constant SNE_OP : std_logic_vector(3 downto 0) := "1101";
begin
  Z <= a32; 
  cond <= bool;
  proc_ula: process(A, B, opcode)
  begin
    if (a32 = X"00000000") then zero <= '1'; else zero <= '0'; end if;
    if opcode(3) = '0' then bool <= '0'; end if;
    case opcode is
      when ADD_OP => a32 <= std_logic_vector(signed(A) + signed(B));
      when SUB_OP => a32 <= std_logic_vector(signed(A) - signed(B));
      when AND_OP => a32 <= A and B;
      when OR_OP => a32 <= A or B;
      when XOR_OP => a32 <= A xor B;
      when SLL_OP => a32 <= std_logic_vector(shift_left(unsigned(A), to_integer(unsigned(B))));
      when SRL_OP => a32 <= std_logic_vector(shift_right(unsigned(A), to_integer(unsigned(B))));
      when SRA_OP => a32 <= std_logic_vector(shift_right(signed(A), to_integer(unsigned(B))));
      when SLT_OP => bool <= '1' when signed(A) < signed(B) else '0';
      when SLTU_OP => bool <= '1' when unsigned(A) < unsigned(B) else '0';
      when SGE_OP => bool <= '1' when signed(A) >= signed(B) else '0';
      when SGEU_OP => bool <= '1' when unsigned(A) >= unsigned(B) else '0';
      when SEQ_OP => bool <= '1' when A = B else '0';
      when SNE_OP => bool <= '1' when A /= B else '0';
    
      when others =>
        
    
    end case;
  end process proc_ula;
  
  
end architecture behavorial;
