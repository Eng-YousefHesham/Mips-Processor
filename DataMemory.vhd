-- made by john
library IEEE;
use IEEE.STD_LOGIC_1164.all;
use IEEE.NUMERIC_STD.all;
entity DataMemory is
  port (
    clk        : in std_logic;
    mem_write  : in std_logic;
    mem_read   : in std_logic;
    addr       : in std_logic_vector(31 downto 0);
    write_data : in std_logic_vector(31 downto 0);
    read_data  : out std_logic_vector(31 downto 0)
  );
end DataMemory;
architecture Behavioral of DataMemory is
  constant MEM_WORDS : integer := 128;
  type mem_array is array (0 to MEM_WORDS - 1) of std_logic_vector(31 downto 0);
  signal mem      : mem_array := (others => (others => '0'));
  signal word_idx : integer range 0 to MEM_WORDS - 1;
begin
  word_idx <= to_integer(unsigned(addr(31 downto 2)))
    when to_integer(unsigned(addr(31 downto 2))) < MEM_WORDS
    else
    0;
  process (clk)
  begin
    if rising_edge(clk) then
      if mem_write = '1' then
        mem(word_idx) <= write_data;
      end if;
    end if;
  end process;
  read_data <= mem(word_idx) when mem_read = '1' else
    (others => '0');

end Behavioral;
