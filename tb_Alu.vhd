library IEEE;
use IEEE.STD_LOGIC_1164.all;
use IEEE.NUMERIC_STD.all;

entity tb_Alu is
end entity tb_Alu;

architecture Behavioral of tb_Alu is
  signal data1   : std_logic_vector(31 downto 0) := (others => '0');
  signal data2   : std_logic_vector(31 downto 0) := (others => '0');
  signal aluop   : std_logic_vector(3 downto 0)  := (others => '0');
  signal dataout : std_logic_vector(31 downto 0);
  signal zflag   : std_logic;
begin

  uut : entity work.Alu
    port map
    (
      data1   => data1,
      data2   => data2,
      aluop   => aluop,
      dataout => dataout,
      zflag   => zflag
    );

  stim : process
  begin
    -- AND: 0xF0F0_0000 & 0x0FF0_0000 = 0x00F0_0000
    data1 <= x"F0F00000";
    data2 <= x"0FF00000";
    aluop <= "0000";
    wait for 10 ns;
    assert dataout = x"00F00000" and zflag = '0'
    report "FAIL: ALU AND" severity error;

    -- OR: 0x1234_0000 | 0x0000_5678 = 0x1234_5678
    data1 <= x"12340000";
    data2 <= x"00005678";
    aluop <= "0001";
    wait for 10 ns;
    assert dataout = x"12345678" and zflag = '0'
    report "FAIL: ALU OR" severity error;

    -- ADD: 10 + (-3) = 7
    data1 <= std_logic_vector(to_signed(10, 32));
    data2 <= std_logic_vector(to_signed(-3, 32));
    aluop <= "0010";
    wait for 10 ns;
    assert dataout = std_logic_vector(to_signed(7, 32)) and zflag = '0'
    report "FAIL: ALU ADD" severity error;

    -- SUB -> zero flag: 25 - 25 = 0
    data1 <= std_logic_vector(to_signed(25, 32));
    data2 <= std_logic_vector(to_signed(25, 32));
    aluop <= "0110";
    wait for 10 ns;
    assert dataout = x"00000000" and zflag = '1'
    report "FAIL: ALU SUB zero" severity error;

    -- NOR: ~(0x0000_0000 | 0xFFFF_FFFF) = 0x0000_0000
    data1 <= x"00000000";
    data2 <= x"FFFFFFFF";
    aluop <= "1100";
    wait for 10 ns;
    assert dataout = x"00000000" and zflag = '1'
    report "FAIL: ALU NOR" severity error;

    -- SLT (signed): -5 < 2 => 1
    data1 <= std_logic_vector(to_signed(-5, 32));
    data2 <= std_logic_vector(to_signed(2, 32));
    aluop <= "0111";
    wait for 10 ns;
    assert dataout = x"00000001" and zflag = '0'
    report "FAIL: ALU SLT true" severity error;

    -- SLT (signed): 2 < -5 => 0
    data1 <= std_logic_vector(to_signed(2, 32));
    data2 <= std_logic_vector(to_signed(-5, 32));
    aluop <= "0111";
    wait for 10 ns;
    assert dataout = x"00000000" and zflag = '1'
    report "FAIL: ALU SLT false" severity error;

    -- Default / others branch
    aluop <= "1010";
    wait for 10 ns;
    assert dataout = x"00000000" and zflag = '1'
    report "FAIL: ALU others" severity error;

    report "PASS: All tb_Alu checks passed" severity note;
    wait;
  end process;

end architecture Behavioral;