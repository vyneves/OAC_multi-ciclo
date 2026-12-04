library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use ieee.std_logic_textio.all; 
use std.textio.all;

-- Memoria unificada (instrucoes + dados) do RISC-V multiciclo.
-- 4096 palavras de 32 bits; codigo carregado em 0x0000, dados em 0x2000.
entity ram_rv is
  port (
    clk     : in  std_logic;
    we      : in  std_logic;
    byte_en : in  std_logic;                      -- '1' = acesso a byte (lb/lbu/sb)
    sgn_en  : in  std_logic;                      -- '1' = estende sinal na leitura de byte (lb)
    address : in  std_logic_vector(13 downto 0);  -- endereco em BYTES (16 KiB)
    datain  : in  std_logic_vector(31 downto 0);
    dataout : out std_logic_vector(31 downto 0)
  );
end entity ram_rv;

architecture RTL of ram_rv is
  constant WORDS     : integer := 4096;
  constant DATA_BASE : integer := 16#2000# / 4;   -- 0x2000 bytes = palavra 2048
  type mem_type is array (0 to WORDS-1) of std_logic_vector(31 downto 0);

  impure function load(code_f, data_f : string) return mem_type is
    file     f : text;
    variable l : line;
    variable m : mem_type := (others => (others => '0'));
    variable i : integer;
  begin
    file_open(f, code_f, read_mode);
    i := 0;
    while not endfile(f) and i < DATA_BASE loop
      readline(f, l);
      hread(l, m(i));
      i := i + 1;
    end loop;
    file_close(f);

    file_open(f, data_f, read_mode);
    i := DATA_BASE;
    while not endfile(f) and i < WORDS loop
      readline(f, l);
      hread(l, m(i));
      i := i + 1;
    end loop;
    file_close(f);
    return m;
  end function;

  signal mem : mem_type := load("hexa/code.txt", "hexa/data.txt");
begin
  -- escrita sincrona
  -- (indices calculados direto de address, sem sinal intermediario,
  --  para nao depender de delta-cycles entre address e clk)
  process(clk)
    variable word_idx : integer range 0 to WORDS-1;
    variable byte_sel : integer range 0 to 3;
  begin
    if rising_edge(clk) then
      word_idx := to_integer(unsigned(address(13 downto 2)));
      byte_sel := to_integer(unsigned(address(1 downto 0)));
      if we = '1' then
        if byte_en = '1' then
          mem(word_idx)(8*byte_sel+7 downto 8*byte_sel) <= datain(7 downto 0);
        else
          mem(word_idx) <= datain;
        end if;
      end if;
    end if;
  end process;

  -- leitura combinacional (IR/MDR ja registram a saida)
  process(mem, address, byte_en, sgn_en)
    variable word_idx : integer range 0 to WORDS-1;
    variable byte_sel : integer range 0 to 3;
    variable b        : std_logic_vector(7 downto 0);
  begin
    word_idx := to_integer(unsigned(address(13 downto 2)));
    byte_sel := to_integer(unsigned(address(1 downto 0)));
    if byte_en = '1' then
      b := mem(word_idx)(8*byte_sel+7 downto 8*byte_sel);
      if sgn_en = '1' then
        dataout <= std_logic_vector(resize(signed(b), 32));
      else
        dataout <= std_logic_vector(resize(unsigned(b), 32));
      end if;
    else
      dataout <= mem(word_idx);
    end if;
  end process;
end architecture RTL;
