library IEEE;
use IEEE.STD_LOGIC_1164.all;
use IEEE.NUMERIC_STD.all;

entity tb_SignExtend is
end tb_SignExtend;

architecture Behavioral of tb_SignExtend is
  signal imm16 : std_logic_vector(15 downto 0) := (others => '0');
  signal imm32 : std_logic_vector(31 downto 0);
begin

  uut : entity work.SignExtend
    port map
    (
      imm16 => imm16,
      imm32 => imm32
    );

  stim_proc : process
  begin

    imm16 <= x"0000";
    wait for 100 ns;
    assert imm32 = x"00000000"
    report "SignExtend failed for 0x0000" severity error;

    imm16 <= x"0005";
    wait for 100 ns;
    assert imm32 = x"00000005"
    report "SignExtend failed for 0x0005" severity error;

    imm16 <= x"7FFF";
    wait for 100 ns;
    assert imm32 = x"00007FFF"
    report "SignExtend failed for 0x7FFF" severity error;

    imm16 <= x"FFFF";
    wait for 100 ns;
    assert imm32 = x"FFFFFFFF"
    report "SignExtend failed for 0xFFFF" severity error;

    imm16 <= x"FFFC";
    wait for 100 ns;
    assert imm32 = x"FFFFFFFC"
    report "SignExtend failed for 0xFFFC" severity error;

    imm16 <= x"8000";
    wait for 100 ns;
    assert imm32 = x"FFFF8000"
    report "SignExtend failed for 0x8000" severity error;

    wait;
  end process;

end Behavioral;
