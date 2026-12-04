
library ieee;
use ieee.std_logic_1164.all;

entity controleULA is
    port (
        ALUOp   : in  std_logic_vector(1 downto 0);
        funct3  : in  std_logic_vector(2 downto 0);
        funct7  : in  std_logic_vector(6 downto 0);
        ula_op  : out std_logic_vector(3 downto 0)
    );
end entity controleULA;

architecture rtl of controleULA is

    -- Operacoes da ULA
    constant ADD_OP  : std_logic_vector(3 downto 0) := "0000";
    constant SUB_OP  : std_logic_vector(3 downto 0) := "0001";
    constant AND_OP  : std_logic_vector(3 downto 0) := "0010";
    constant OR_OP   : std_logic_vector(3 downto 0) := "0011";
    constant XOR_OP  : std_logic_vector(3 downto 0) := "0100";
    constant SLT_OP  : std_logic_vector(3 downto 0) := "1000";
    constant SLTU_OP : std_logic_vector(3 downto 0) := "1001";
    constant SEQ_OP  : std_logic_vector(3 downto 0) := "1100";
    constant SNE_OP  : std_logic_vector(3 downto 0) := "1101";

    constant INVALID_OP : std_logic_vector(3 downto 0) := "1111";

begin

    process(ALUOp, funct3, funct7)
    begin

        ula_op <= INVALID_OP;

        case ALUOp is

            -- 00: Soma direta
            when "00" =>
                ula_op <= ADD_OP;

            -- 01: Desvios condicionais (BEQ e BNE)
            -- A ULA compara A e B e sinaliza o resultado em 'cond',
            -- que vai para a porta AND com EscrevePCCond no topo.
            when "01" =>
                case funct3 is
                    when "000"  => ula_op <= SEQ_OP;  -- BEQ
                    when "001"  => ula_op <= SNE_OP;  -- BNE
                    when others => ula_op <= INVALID_OP;
                end case;

            -- 10: Instrucoes tipo R
            when "10" =>

                case funct3 is

                    -- ADD / SUB
                    when "000" =>
                        if funct7 = "0000000" then
                            ula_op <= ADD_OP;
                        elsif funct7 = "0100000" then
                            ula_op <= SUB_OP;
                        end if;

                    -- SLT
                    when "010" =>
                        if funct7 = "0000000" then
                            ula_op <= SLT_OP;
                        end if;

                    -- SLTU
                    when "011" =>
                        if funct7 = "0000000" then
                            ula_op <= SLTU_OP;
                        end if;

                    -- XOR
                    when "100" =>
                        if funct7 = "0000000" then
                            ula_op <= XOR_OP;
                        end if;

                    -- OR
                    when "110" =>
                        if funct7 = "0000000" then
                            ula_op <= OR_OP;
                        end if;

                    -- AND
                    when "111" =>
                        if funct7 = "0000000" then
                            ula_op <= AND_OP;
                        end if;

                    when others =>
                        ula_op <= INVALID_OP;

                end case;

            -- 11: Instrucoes tipo I
            when "11" =>

                case funct3 is

                    -- ADDi
                    when "000" =>
                        ula_op <= ADD_OP;

                    -- SLTi
                    when "010" =>
                        ula_op <= SLT_OP;

                    -- SLTIU
                    when "011" =>
                        ula_op <= SLTU_OP;

                    -- XORi
                    when "100" =>
                        ula_op <= XOR_OP;

                    -- ORi
                    when "110" =>
                        ula_op <= OR_OP;

                    -- ANDi
                    when "111" =>
                        ula_op <= AND_OP;

                    when others =>
                        ula_op <= INVALID_OP;

                end case;

            when others =>
                ula_op <= INVALID_OP;

        end case;

    end process;

end architecture rtl;
