use std.textio.all;
library ieee; use ieee.std_logic_1164.all;

entity ram_rv is
  port (
         clck : in std_logic;
         we : in std_logic;
         byte_en : in std_logic;
         sgn_en : in std_logic;
         address : in std_logic_vector;
         datain : in std_logic_vector;
         dataout : out std_logic_vector
       );
end entity ram_rv;



architecture RTL of ram_rv is
  component rom_rv is
    port (
           address : in std_logic_vector;
           dataout : out std_logic_vector
         );
  end component;
begin
  ROM : rom_rv port map(address, datain);
end;


