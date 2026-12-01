library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity ulaRV is
    generic (WSIZE : natural := 32);
    port (
        opcode      : in  std_logic_vector(3 downto 0);
        A, B        : in  std_logic_vector(WSIZE-1 downto 0);
        Z           : out std_logic_vector(WSIZE-1 downto 0);
        cond, zero  : out std_logic
    );
end ulaRV;

architecture rtl of ulaRV is
    constant ADD_OP  : std_logic_vector(3 downto 0) := "0000";
    constant SUB_OP  : std_logic_vector(3 downto 0) := "0001";
    constant AND_OP  : std_logic_vector(3 downto 0) := "0010";
    constant OR_OP   : std_logic_vector(3 downto 0) := "0011";
    constant XOR_OP  : std_logic_vector(3 downto 0) := "0100";
    constant SLL_OP  : std_logic_vector(3 downto 0) := "0101";
    constant SRL_OP  : std_logic_vector(3 downto 0) := "0110";
    constant SRA_OP  : std_logic_vector(3 downto 0) := "0111";
    constant SLT_OP  : std_logic_vector(3 downto 0) := "1000";
    constant SLTU_OP : std_logic_vector(3 downto 0) := "1001";
    constant SGE_OP  : std_logic_vector(3 downto 0) := "1010";
    constant SGEU_OP : std_logic_vector(3 downto 0) := "1011";
    constant SEQ_OP  : std_logic_vector(3 downto 0) := "1100";
    constant SNE_OP  : std_logic_vector(3 downto 0) := "1101";

    signal aux  : std_logic_vector(WSIZE-1 downto 0);
begin
    Z <= aux;
    zero <= '1' when aux = (aux'range => '0') else '0';

    proc_ula: process (A, B, opcode)
    begin
        aux <= (others => '0');
        cond <= '0';
        case opcode is
            when ADD_OP     => 
                aux <= std_logic_vector(signed(A) + signed(B));
    
            when SUB_OP     => 
                aux <= std_logic_vector(signed(A) - signed(B));
            
            when AND_OP     =>
                aux <= A and B;

            when OR_OP      =>
                aux <= A or B;

            when XOR_OP     =>
                aux <= A xor B;
            
            when SLL_OP     => 
                -- Utiliza apenas os últimos 5 bits de B, por que o máximo de deslocamentos é 32, não faz sentido usar um número maior de bits
                aux <= std_logic_vector(shift_left (unsigned(A), to_integer(unsigned(B(4 downto 0)))));

            when SRL_OP     => 
                aux <= std_logic_vector(shift_right (unsigned(A), to_integer(unsigned(B(4 downto 0)))));

            when SRA_OP     => 
                aux <= std_logic_vector(shift_right (signed(A), to_integer(unsigned(B(4 downto 0)))));
            
            when SLT_OP     =>
                if (signed(A) < signed(B)) then
                    aux <= std_logic_vector(to_unsigned(1, aux'length));
                    cond <= '1';
                else
                    aux <= (others => '0');
                end if;

            when SLTU_OP    =>
                if (unsigned(A) < unsigned(B)) then
                    aux <= std_logic_vector(to_unsigned(1, aux'length));
                    cond <= '1';
                else
                    aux <= (others => '0');
                end if;

            when SGE_OP     =>
                if (signed(A) >= signed(B)) then
                    aux <= std_logic_vector(to_unsigned(1, aux'length));
                    cond <= '1';
                else
                    aux <= (others => '0');
                end if;

            when SGEU_OP    =>
                if (unsigned(A) >= unsigned(B)) then
                    aux <= std_logic_vector(to_unsigned(1, aux'length));
                    cond <= '1';
                else
                    aux <= (others => '0');
                end if;

            when SEQ_OP     =>
                if (A = B) then
                    aux <= std_logic_vector(to_unsigned(1, aux'length));
                    cond <= '1';
                else
                    aux <= (others => '0');
                end if;

            when SNE_OP    =>
                if (A /= B) then
                    aux <= std_logic_vector(to_unsigned(1, aux'length));
                    cond <= '1';
                else
                    aux <= (others => '0');
                end if;

            when others     =>
                aux <= (others => '0');
        end case;
    end process proc_ula;
end architecture rtl;
