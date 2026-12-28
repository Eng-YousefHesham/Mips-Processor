library IEEE;
use IEEE.STD_LOGIC_1164.all;
use IEEE.NUMERIC_STD.all;

entity tb_ALUControl is
end tb_ALUControl;

architecture Behavioral of tb_ALUControl is
  signal alu_op   : std_logic_vector(1 downto 0);
  signal funct    : std_logic_vector(5 downto 0);
  signal alu_ctrl : std_logic_vector(3 downto 0);
begin
  dut : entity work.ALUControl
    port map
    (
      alu_op   => alu_op,
      funct    => funct,
      alu_ctrl => alu_ctrl
    );

  process
  begin
    -- 00 forces ADD.
    alu_op <= "00";
    funct  <= "100111";
    wait for 10 ns;
    assert alu_ctrl = "0010" report "00 must select ADD" severity error;

    -- 01 forces SUB.
    alu_op <= "01";
    funct  <= "100100";
    wait for 10 ns;
    assert alu_ctrl = "0110" report "01 must select SUB" severity error;

    -- 10 decodes the six supported R-type functions.
    alu_op <= "10";

    funct <= "100100"; -- AND
    wait for 10 ns;
    assert alu_ctrl = "0000" report "AND decode failed" severity error;

    funct <= "100101"; -- OR
    wait for 10 ns;
    assert alu_ctrl = "0001" report "OR decode failed" severity error;

    funct <= "100000"; -- ADD
    wait for 10 ns;
    assert alu_ctrl = "0010" report "ADD decode failed" severity error;

    funct <= "100010"; -- SUB
    wait for 10 ns;
    assert alu_ctrl = "0110" report "SUB decode failed" severity error;

    funct <= "101010"; -- SLT
    wait for 10 ns;
    assert alu_ctrl = "0111" report "SLT decode failed" severity error;

    funct <= "100111"; -- NOR
    wait for 10 ns;
    assert alu_ctrl = "1100" report "NOR decode failed" severity error;

    -- Unsupported function and reserved ALUOp return the reserved code.
    funct <= "111111";
    wait for 10 ns;
    assert alu_ctrl = "1111" report "unsupported funct must return 1111" severity error;

    alu_op <= "11";
    funct  <= "100101";
    wait for 10 ns;
    assert alu_ctrl = "1111" report "reserved ALUOp must return 1111" severity error;

    report "tb_ALUControl PASS" severity note;
    wait;
  end process;
end Behavioral;
