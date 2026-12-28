--made by omar
library IEEE;
use IEEE.STD_LOGIC_1164.all;

entity PC is
  port (
    clk     : in std_logic;
    rst     : in std_logic;
    pc_next : in std_logic_vector(31 downto 0);
    pc_out  : out std_logic_vector(31 downto 0)
  );
end PC;

architecture Behavioral of PC is
  signal pc_reg : std_logic_vector(31 downto 0) := (others => '0');
begin

  process (clk, rst)
  begin
    if rst = '1' then
      pc_reg <= (others => '0');
    elsif rising_edge(clk) then
      pc_reg <= pc_next;
    end if;
  end process;

  pc_out <= pc_reg;

end Behavioral;