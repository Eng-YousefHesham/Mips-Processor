library IEEE;
use IEEE.STD_LOGIC_1164.all;
use IEEE.NUMERIC_STD.all;

entity tb_Mux2to1 is
end tb_Mux2to1;

architecture Behavioral of tb_Mux2to1 is
  signal sel   : std_logic                     := '0';
  signal d0_32 : std_logic_vector(31 downto 0) := (others => '0');
  signal d1_32 : std_logic_vector(31 downto 0) := (others => '0');
  signal y_32  : std_logic_vector(31 downto 0);

  signal d0_5 : std_logic_vector(4 downto 0) := (others => '0');
  signal d1_5 : std_logic_vector(4 downto 0) := (others => '0');
  signal y_5  : std_logic_vector(4 downto 0);
begin

  uut32 : entity work.Mux2to1
    generic map
    (
      WIDTH => 32
    )
    port map
    (
      sel => sel,
      d0  => d0_32,
      d1  => d1_32,
      y   => y_32
    );

  uut5 : entity work.Mux2to1
    generic map
    (
      WIDTH => 5
    )
    port map
    (
      sel => sel,
      d0  => d0_5,
      d1  => d1_5,
      y   => y_5
    );

  stim_proc : process
  begin

    d0_32 <= x"AAAAAAAA";
    d1_32 <= x"55555555";
    d0_5  <= "01010";
    d1_5  <= "10101";

    sel <= '0';
    wait for 100 ns;
    assert y_32 = x"AAAAAAAA"
    report "Mux2to1 (32-bit) failed for sel=0" severity error;
    assert y_5 = "01010"
    report "Mux2to1 (5-bit) failed for sel=0" severity error;

    sel <= '1';
    wait for 100 ns;
    assert y_32 = x"55555555"
    report "Mux2to1 (32-bit) failed for sel=1" severity error;
    assert y_5 = "10101"
    report "Mux2to1 (5-bit) failed for sel=1" severity error;

    d0_32 <= x"12345678";
    d0_5  <= "11111";
    wait for 100 ns;
    assert y_32 = x"55555555"
    report "Mux2to1 (32-bit) changed when unselected d0 changed" severity error;
    assert y_5 = "10101"
    report "Mux2to1 (5-bit) changed when unselected d0 changed" severity error;

    sel <= '0';
    wait for 100 ns;
    assert y_32 = x"12345678"
    report "Mux2to1 (32-bit) failed after switching back to sel=0" severity error;
    assert y_5 = "11111"
    report "Mux2to1 (5-bit) failed after switching back to sel=0" severity error;

    wait;
  end process;

end Behavioral;
