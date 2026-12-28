library IEEE;
use IEEE.STD_LOGIC_1164.all;
use IEEE.NUMERIC_STD.all;

entity tb_RegisterFile is
end entity tb_RegisterFile;

architecture Behavioral of tb_RegisterFile is
  constant CLK_PERIOD : time := 10 ns;

  signal read_sel1  : std_logic_vector(4 downto 0)  := (others => '0');
  signal read_sel2  : std_logic_vector(4 downto 0)  := (others => '0');
  signal write_sel  : std_logic_vector(4 downto 0)  := (others => '0');
  signal write_ena  : std_logic                     := '0';
  signal clk        : std_logic                     := '0';
  signal write_data : std_logic_vector(31 downto 0) := (others => '0');
  signal data1      : std_logic_vector(31 downto 0);
  signal data2      : std_logic_vector(31 downto 0);
begin

  uut : entity work.RegisterFile
    port map
    (
      read_sel1  => read_sel1,
      read_sel2  => read_sel2,
      write_sel  => write_sel,
      write_ena  => write_ena,
      clk        => clk,
      write_data => write_data,
      data1      => data1,
      data2      => data2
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
    -- Wait a couple of cycles with clean selectors
    wait for CLK_PERIOD;

    -- Write 0xAABBCCDD to register 5
    write_sel  <= "00101";
    write_data <= x"AABBCCDD";
    write_ena  <= '1';
    wait until rising_edge(clk);
    wait for 1 ns;

    read_sel1 <= "00101";
    read_sel2 <= "00000";
    wait for 1 ns;
    assert data1 = x"AABBCCDD" report "FAIL: RegFile write/read r5" severity error;
    assert data2 = x"00000000" report "FAIL: RegFile r0 read" severity error;

    -- Attempt to write to register 0 (must stay 0)
    write_sel  <= "00000";
    write_data <= x"DEADBEEF";
    write_ena  <= '1';
    wait until rising_edge(clk);
    wait for 1 ns;
    assert data2 = x"00000000" report "FAIL: RegFile r0 protected" severity error;

    -- Write 0x11223344 to register 9 with write_ena = '0' (must be ignored)
    write_sel  <= "01001";
    write_data <= x"11223344";
    write_ena  <= '0';
    wait until rising_edge(clk);
    wait for 1 ns;

    read_sel2 <= "01001";
    wait for 1 ns;
    assert data2 = x"00000000" report "FAIL: RegFile write_ena gating" severity error;

    -- Dual-port read check (r5 and r9)
    write_ena <= '0';
    read_sel1 <= "00101";
    read_sel2 <= "01001";
    wait for 1 ns;
    assert data1 = x"AABBCCDD" and data2 = x"00000000"
    report "FAIL: RegFile dual read" severity error;

    report "PASS: All tb_RegisterFile checks passed" severity note;
    wait;
  end process;

end architecture Behavioral;