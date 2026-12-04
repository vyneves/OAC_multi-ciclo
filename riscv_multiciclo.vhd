-- Top-level do RISC-V multiciclo (ref/Caminho_de_dados.png).
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity riscv_multiciclo is
    port (
        clk, rst : in  std_logic;
        -- saidas de depuracao (facilitam a observacao na simulacao)
        dbg_pc   : out std_logic_vector(31 downto 0);
        dbg_ir   : out std_logic_vector(31 downto 0)
    );
end entity riscv_multiciclo;

architecture estrutural of riscv_multiciclo is

    -- ---------------- sinais de controle ----------------
    signal EscrevePCCond, EscrevePC, IouD, EscreveMem, LeMem : std_logic;
    signal EscreveIR, OrigPC, EscrevePCB, EscreveReg         : std_logic;
    signal ALUOp, OrigAULA, OrigBULA, Mem2Reg : std_logic_vector(1 downto 0);
    signal ula_op : std_logic_vector(3 downto 0);
    signal pc_we  : std_logic;

    -- ---------------- registradores do datapath ----------------
    signal pc, pcback, ir, mdr, reg_a, reg_b, saida_ula : std_logic_vector(31 downto 0);

    -- ---------------- fios combinacionais ----------------
    signal prox_pc, endereco, mem_out          : std_logic_vector(31 downto 0);
    signal dado_escrita, r1, r2                : std_logic_vector(31 downto 0);
    signal imm, imm_sl1, ula_a, ula_b, ula_z   : std_logic_vector(31 downto 0);
    signal imm_s                               : signed(31 downto 0);
    signal ula_cond, ula_zero                  : std_logic;

    constant QUATRO : std_logic_vector(31 downto 0) := x"00000004";
    constant ZERO32 : std_logic_vector(31 downto 0) := (others => '0');

begin
    -- =========================== CONTROLE ===========================
    u_controle : entity work.controle
        port map (
            clk => clk, opcode => ir(6 downto 0),
            EscrevePCCond => EscrevePCCond, EscrevePC => EscrevePC,
            IouD => IouD, EscreveMem => EscreveMem, LeMem => LeMem,
            EscreveIR => EscreveIR, OrigPC => OrigPC, ALUOp => ALUOp,
            OrigAULA => OrigAULA, OrigBULA => OrigBULA,
            EscrevePCB => EscrevePCB, EscreveReg => EscreveReg,
            Mem2Reg => Mem2Reg
        );

    u_controle_ula : entity work.controleULA
        port map (
            ALUOp  => ALUOp,
            funct3 => ir(14 downto 12),   -- {[31:25],[14:12]} do slide
            funct7 => ir(31 downto 25),
            ula_op => ula_op
        );

    -- Porta AND + OR que habilita a escrita no PC
    pc_we <= EscrevePC or (EscrevePCCond and ula_cond);

    -- ============================ BUSCA ============================
    u_pc : entity work.reg32
        port map (clk => clk, rst => rst, we => pc_we, d => prox_pc, q => pc);

    u_pcback : entity work.reg32
        port map (clk => clk, rst => rst, we => EscrevePCB, d => pc, q => pcback);

    -- IouD: 0 = PC (instrucao), 1 = SaidaULA (dado)
    u_mux_iord : entity work.mux2
        port map (sel => IouD, d0 => pc, d1 => saida_ula, y => endereco);

    u_mem : entity work.ram_rv
        port map (
            clk => clk, we => EscreveMem,
            byte_en => '0', sgn_en => '0',
            address => endereco(13 downto 0),
            datain  => reg_b,
            dataout => mem_out
        );

    u_ir : entity work.reg32
        port map (clk => clk, rst => rst, we => EscreveIR, d => mem_out, q => ir);

    u_mdr : entity work.reg32
        port map (clk => clk, rst => rst, we => '1', d => mem_out, q => mdr);

    -- ===================== DECODIFICACAO / REGS =====================
    u_imm : entity work.genImm32
        port map (instr => ir, imm32 => imm_s);
    imm <= std_logic_vector(imm_s);

    u_sl1 : entity work.shift_left_unit
        port map (data_in => imm, shamt => "00001", data_out => imm_sl1);

    -- Mem2Reg: 0 = SaidaULA, 1 = PC (ja e PC+4), 2 = MDR
    u_mux_wb : entity work.mux4
        port map (sel => Mem2Reg, d0 => saida_ula, d1 => pc, d2 => mdr,
                  d3 => ZERO32, y => dado_escrita);

    u_banco : entity work.bancoreg
        port map (
            clk => clk, we => EscreveReg,
            rs1 => ir(19 downto 15), rs2 => ir(24 downto 20), rd => ir(11 downto 7),
            wdata => dado_escrita, r1 => r1, r2 => r2
        );

    u_a : entity work.reg32
        port map (clk => clk, rst => rst, we => '1', d => r1, q => reg_a);
    u_b : entity work.reg32
        port map (clk => clk, rst => rst, we => '1', d => r2, q => reg_b);

    -- =========================== EXECUCAO ===========================
    -- OrigAULA: 0 = PCback, 1 = A, 2 = PC, 3 = zero (LUI)
    u_mux_a : entity work.mux4
        port map (sel => OrigAULA, d0 => pcback, d1 => reg_a, d2 => pc,
                  d3 => ZERO32, y => ula_a);

    -- OrigBULA: 0 = B, 1 = 4, 2 = imm, 3 = imm << 1
    u_mux_b : entity work.mux4
        port map (sel => OrigBULA, d0 => reg_b, d1 => QUATRO, d2 => imm,
                  d3 => imm_sl1, y => ula_b);

    u_ula : entity work.ulaRV
        port map (opcode => ula_op, A => ula_a, B => ula_b,
                  Z => ula_z, cond => ula_cond, zero => ula_zero);

    u_saida_ula : entity work.reg32
        port map (clk => clk, rst => rst, we => '1', d => ula_z, q => saida_ula);

    -- OrigPC: 0 = saida direta da ULA (PC+4, JALR), 1 = SaidaULA (desvios, JAL)
    u_mux_pc : entity work.mux2
        port map (sel => OrigPC, d0 => ula_z, d1 => saida_ula, y => prox_pc);

    dbg_pc <= pc;
    dbg_ir <= ir;
end architecture estrutural;
