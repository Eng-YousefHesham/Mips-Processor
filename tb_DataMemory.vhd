library IEEE;
use IEEE.STD_LOGIC_1164.all;
use IEEE.NUMERIC_STD.all;

entity tb_DataMemory is
end entity tb_DataMemory;

architecture Behavioral of tb_DataMemory is
  constant CLK_PERIOD : time := 10 ns;

  signal clk        : std_logic                     := '0';
  signal mem_write  : std_logic                     := '0';
  signal mem_read   : std_logic                     := '0';
  signal addr       : std_logic_vector(31 downto 0) := (others => '0');
  signal write_data : std_logic_vector(31 downto 0) := (others => '0');
  signal read_data  : std_logic_vector(31 downto 0);
begin

  uut : entity work.DataMemory
    port map
    (
      clk        => clk,
      mem_write  => mem_write,
      mem_read   => mem_read,
      addr       => addr,
      write_data => write_data,
      read_data  => read_data
    );

  clk_proc : process
  begin
    clk <= '0';
    wait for CLK_PERIOD / 2;
    clk <= '1';
    wait for CLK_PERIOD / 2;
  end process;

  stim : process
  begin
    -- Clean initial read with mem_read = '0' (should output 0)
    addr      <= x"00000010"; -- word index 4
    mem_read  <= '0';
    mem_write <= '0';
    wait for CLK_PERIOD;
    assert read_data = x"00000000"
    report "FAIL: DataMemory read_data should be 0 when mem_read=0" severity error;

    -- Write 0xCAFEBABE to byte addr 16 (word index 4)
    addr       <= x"00000010";
    write_data <= x"CAFEBABE";
    mem_write  <= '1';
    mem_read   <= '0';
    wait until rising_edge(clk);
    wait for 1 ns;

    -- Read back from addr 16
    mem_write <= '0';
    mem_read  <= '1';
    wait for 1 ns;
    assert read_data = x"CAFEBABE"
    report "FAIL: DataMemory write/read at addr 16" severity error;

    -- Attempt write with mem_write = '0' (must not overwrite)
    addr       <= x"00000010";
    write_data <= x"00000000";
    mem_write  <= '0';
    mem_read   <= '1';
    wait until rising_edge(clk);
    wait for 1 ns;
    assert read_data = x"CAFEBABE"
    report "FAIL: DataMemory write_ena gating" severity error;

    -- Check another address (addr 32 -> word index 8) is still 0
    addr     <= x"00000020";
    mem_read <= '1';
    wait for 1 ns;
    assert read_data = x"00000000"
    report "FAIL: DataMemory address decoding" severity error;

    report "PASS: All tb_DataMemory checks passed" severity note;
    wait;
  end process;

end architecture Behavioral;