library IEEE;
use IEEE.STD_LOGIC_1164.all;

entity tb_PC is
end tb_PC;

architecture Behavioral of tb_PC is
  signal clk     : std_logic                     := '0';
  signal rst     : std_logic                     := '1';
  signal pc_next : std_logic_vector(31 downto 0) := (others => '0');
  signal pc_out  : std_logic_vector(31 downto 0);
begin

  UUT : entity work.PC
    port map
      (clk => clk, rst => rst, pc_next => pc_next, pc_out => pc_out);

  clk <= not clk after 5 ns when now < 100 ns;

  process
  begin
    wait for 12 ns;
    assert pc_out = x"00000000" report "PC not 0 during reset" severity error;
    rst     <= '0';
    pc_next <= x"00000004";
    wait for 10 ns;
    assert pc_out = x"00000004" report "PC did not load pc_next" severity error;
    rst <= '1';
    wait for 2 ns;
    assert pc_out = x"00000000" report "PC did not reset" severity error;
    wait;
  end process;

end Behavioral;