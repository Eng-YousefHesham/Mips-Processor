--made by yousef
library IEEE;
use IEEE.STD_LOGIC_1164.all;
use IEEE.NUMERIC_STD.all;
use work.Mypackage.all;

entity tb_Main_module is
end entity tb_Main_module;

architecture Behavioral of tb_Main_module is
  constant CLK_PERIOD : time := 10 ns;

  signal tb_clk       : std_logic := '0';
  signal tb_rst       : std_logic := '1';
  signal tb_writedata : std_logic_vector(31 downto 0);
  signal tb_dataadr   : std_logic_vector(31 downto 0);
  signal tb_memwrite  : std_logic;
begin
  -- Instantiate Unit Under Test (Main_module)
  uut : entity work.Main_module
    port map
    (
      CLK       => tb_clk,
      RST       => tb_rst,
      Writedata => tb_writedata,
      dataadr   => tb_dataadr,
      memwrite  => tb_memwrite
    );

  -- Clock generator (10 ns period -> toggles every 5 ns)
  p_clk : process
  begin
    tb_clk <= '0';
    wait for CLK_PERIOD / 2;
    tb_clk <= '1';
    wait for CLK_PERIOD / 2;
  end process p_clk;

  -- Reset stimulus (asserted at start, then released)
  p_rst : process
  begin
    tb_rst <= '1';
    wait for 22 ns;
    tb_rst <= '0';
    wait;
  end process p_rst;

  -- Monitor memory writes during simulation
  p_monitor : process (tb_clk)
  begin
    if rising_edge(tb_clk) then
      if tb_rst = '0' and tb_memwrite = '1' then
        assert false
        report "Memory write detected: addr=" & integer'image(to_integer(unsigned(tb_dataadr))) &
          ", data=" & integer'image(to_integer(unsigned(tb_writedata)))
          severity note;
      end if;
    end if;
  end process p_monitor;
end architecture Behavioral;