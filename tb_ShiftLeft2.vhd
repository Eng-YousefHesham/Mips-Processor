library IEEE;
use IEEE.STD_LOGIC_1164.all;
use IEEE.NUMERIC_STD.all;

entity tb_ShiftLeft2 is
end tb_ShiftLeft2;

architecture Behavioral of tb_ShiftLeft2 is
  signal din  : std_logic_vector(31 downto 0) := (others => '0');
  signal dout : std_logic_vector(31 downto 0);
begin

  uut : entity work.ShiftLeft2
    port map
    (
      din  => din,
      dout => dout
    );

  stim_proc : process
  begin

    din <= x"00000000";
    wait for 100 ns;
    assert dout = x"00000000"
    report "ShiftLeft2 failed for 0x00000000" severity error;

    din <= x"00000001";
    wait for 100 ns;
    assert dout = x"00000004"
    report "ShiftLeft2 failed for 0x00000001" severity error;

    din <= x"00000005";
    wait for 100 ns;
    assert dout = x"00000014"
    report "ShiftLeft2 failed for 0x00000005" severity error;

    din <= x"FFFFFFFF";
    wait for 100 ns;
    assert dout = x"FFFFFFFC"
    report "ShiftLeft2 failed for 0xFFFFFFFF" severity error;

    din <= x"C0000001";
    wait for 100 ns;
    assert dout = x"00000004"
    report "ShiftLeft2 failed for 0xC0000001" severity error;

    din <= x"12345678";
    wait for 100 ns;
    assert dout = x"48D159E0"
    report "ShiftLeft2 failed for 0x12345678" severity error;

    wait;
  end process;

end Behavioral;
