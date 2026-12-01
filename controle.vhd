library ieee;
use ieee.std_logic_1164.all;

entity controle is
    port (
        clk      : in  std_logic;
        opcode        : in  std_logic_vector(6 downto 0);

        EscrevePCCond : out std_logic;
        EscrevePC     : out std_logic;
        IouD          : out std_logic;
        EscreveMem    : out std_logic;
        LeMem         : out std_logic;
        EscreveIR     : out std_logic;
        OrigPC        : out std_logic;
        ALUOp         : out std_logic_vector(1 downto 0);
        OrigAULA      : out std_logic_vector(1 downto 0);
        OrigBULA      : out std_logic_vector(1 downto 0);
        EscrevePCB    : out std_logic;
        EscreveReg    : out std_logic;
        Mem2Reg       : out std_logic_vector(1 downto 0)
    );
end entity controle;

architecture rtl of controle is

    type state_t is (
        S0_FETCH,   
        S1_DECODE,  
        S2_MEMADDR, 
        S3_MEMREAD, 
        S4_LW_WB,   
        S5_MEMWRITE,
        S6_R_EXEC,  
        S7_R_WB,    
        S8_BEQ,     
        S9_JAL      
    );

    signal state, next_state : state_t;

    -- Opcodes
    constant OP_LW  : std_logic_vector(6 downto 0) := "0000011";  -- 0x03
    constant OP_SW  : std_logic_vector(6 downto 0) := "0100011";  -- 0x23
    constant OP_R   : std_logic_vector(6 downto 0) := "0110011";  -- 0x33
    constant OP_BEQ : std_logic_vector(6 downto 0) := "1100011";  -- 0x63
    constant OP_JAL : std_logic_vector(6 downto 0) := "1101111";  -- 0x6F

begin

    reg_estado: process (clk)
    begin
        if rising_edge(clk) then
            state <= next_state;
        end if;
    end process;

    prox_estado: process (state, opcode)
    begin
        next_state <= S0_FETCH;  -- Pra inicializar o multiciclo

        case state is
            when S0_FETCH =>
                next_state <= S1_DECODE;

            when S1_DECODE =>
                if opcode = OP_LW or opcode = OP_SW then
                    next_state <= S2_MEMADDR;

                elsif opcode = OP_R then
                    next_state <= S6_R_EXEC;

                elsif opcode = OP_BEQ then
                    next_state <= S8_BEQ;

                elsif opcode = OP_JAL then
                    next_state <= S9_JAL;
                end if;

            when S2_MEMADDR => 
                if opcode = OP_LW then 
                    next_state <= S3_MEMREAD;
                elsif opcode = OP_SW then
                    next_state <= S5_MEMWRITE;
                end if;

            when S3_MEMREAD =>
                next_state <= S4_LW_WB;

            when S6_R_EXEC =>
                next_state <= S7_R_WB;

            when others =>
                next_state <= S0_FETCH;  -- S4, S5, S7, S8 (BEQ/BNE), S9 voltam ao fetch
        end case;
    end process;

    saidas: process (state)
    begin
        EscrevePCCond <= '0';
        EscrevePC     <= '0';
        IouD          <= '0';
        EscreveMem    <= '0';
        LeMem         <= '0';
        EscreveIR     <= '0';
        OrigPC        <= '0';
        ALUOp         <= "00";
        OrigAULA      <= "00";
        OrigBULA      <= "00";
        EscrevePCB    <= '0';
        EscreveReg    <= '0';
        Mem2Reg       <= "00";

        case state is
            when S0_FETCH =>
                IouD       <= '0';
                LeMem      <= '1';
                EscreveIR  <= '1';
                OrigAULA   <= "10";  -- PC
                OrigBULA   <= "01";  -- 4
                ALUOp      <= "00";
                OrigPC     <= '0';
                EscrevePC  <= '1';
                EscrevePCB <= '1';

            when S1_DECODE =>
                OrigAULA <= "00";    -- PCback
                OrigBULA <= "11";    -- imm << 1
                ALUOp    <= "00";

            when S2_MEMADDR =>
                OrigAULA <= "01";    -- A
                OrigBULA <= "10";    -- imm
                ALUOp    <= "00";

            when S3_MEMREAD =>
                IouD  <= '1';
                LeMem <= '1';

            when S4_LW_WB =>
                Mem2Reg    <= "10";  -- MDR
                EscreveReg <= '1';

            when S5_MEMWRITE =>
                IouD       <= '1';
                EscreveMem <= '1';

            when S6_R_EXEC =>
                OrigAULA <= "01";    -- A
                OrigBULA <= "00";    -- B
                ALUOp    <= "10";

            when S7_R_WB =>
                Mem2Reg    <= "00";  -- SaidaULA
                EscreveReg <= '1';

            when S8_BEQ =>
                OrigAULA      <= "01";
                OrigBULA      <= "00";
                ALUOp         <= "01";
                OrigPC        <= '1';  -- SaidaULA (alvo calculado no decode)
                EscrevePCCond <= '1';

            when S9_JAL =>
                OrigPC     <= '1';
                EscrevePC  <= '1';
                Mem2Reg    <= "01";  -- PC (ja vale PC+4)
                EscreveReg <= '1';
        end case;
    end process;

end architecture rtl;
