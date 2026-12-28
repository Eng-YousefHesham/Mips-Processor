library IEEE;
use IEEE.STD_LOGIC_1164.all;
use IEEE.NUMERIC_STD.all;

entity tb_InstructionMemory is
end tb_InstructionMemory;

architecture Behavioral of tb_InstructionMemory is
  signal addr  : std_logic_vector(31 downto 0) := (others => '0');
  signal instr : std_logic_vector(31 downto 0);
begin

  UUT : entity work.InstructionMemory
    port map
      (addr => addr, instr => instr);

  process
  begin
    wait for 10 ns;
    assert instr = x"20020005" report "First instruction wrong" severity error;
    addr <= x"00000018";
    wait for 10 ns;
    assert instr = x"10a7000a" report "beq instruction wrong" severity error;
    addr <= x"00000038";
    wait for 10 ns;
    assert instr = x"8c020050" report "lw instruction wrong" severity error;

    for i in 0 to 17 loop
      addr <= std_logic_vector(to_unsigned(i * 4, 32));
      wait for 10 ns;
    end loop;
    assert instr = x"ac020054" report "Last instruction wrong" severity error;
    addr <= x"00000048";
    wait for 10 ns;
    assert instr = x"00000000" report "Past the program should read 0" severity error;
    wait;
  end process;

end Behavioral;