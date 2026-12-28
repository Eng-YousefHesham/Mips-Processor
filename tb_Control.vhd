library IEEE;
use IEEE.STD_LOGIC_1164.all;
use IEEE.NUMERIC_STD.all;

entity tb_Control is
end tb_Control;

architecture Behavioral of tb_Control is
  signal opcode   : std_logic_vector(5 downto 0);
  signal RegDst   : std_logic;
  signal Jump     : std_logic;
  signal Branch   : std_logic;
  signal MemRead  : std_logic;
  signal MemtoReg : std_logic;
  signal ALUOp    : std_logic_vector(1 downto 0);
  signal MemWrite : std_logic;
  signal ALUSrc   : std_logic;
  signal RegWrite : std_logic;
begin
  dut : entity work.Control
    port map
    (
      opcode   => opcode,
      RegDst   => RegDst,
      Jump     => Jump,
      Branch   => Branch,
      MemRead  => MemRead,
      MemtoReg => MemtoReg,
      ALUOp    => ALUOp,
      MemWrite => MemWrite,
      ALUSrc   => ALUSrc,
      RegWrite => RegWrite
    );

  process
  begin
    -- R-type: RegDst=1, ALUOp=10, RegWrite=1.
    opcode <= "000000";
    wait for 10 ns;
    assert (RegDst = '1' and Jump = '0' and Branch = '0' and
    MemRead = '0' and MemtoReg = '0' and ALUOp = "10" and
    MemWrite = '0' and ALUSrc = '0' and RegWrite = '1')
    report "R-type control decode failed" severity error;

    -- lw: address ADD, memory read, and register write from memory.
    opcode <= "100011";
    wait for 10 ns;
    assert (RegDst = '0' and Jump = '0' and Branch = '0' and
    MemRead = '1' and MemtoReg = '1' and ALUOp = "00" and
    MemWrite = '0' and ALUSrc = '1' and RegWrite = '1')
    report "lw control decode failed" severity error;

    -- sw: address ADD and memory write.
    opcode <= "101011";
    wait for 10 ns;
    assert (RegDst = '0' and Jump = '0' and Branch = '0' and
    MemRead = '0' and MemtoReg = '0' and ALUOp = "00" and
    MemWrite = '1' and ALUSrc = '1' and RegWrite = '0')
    report "sw control decode failed" severity error;

    -- beq: subtract operands for comparison.
    opcode <= "000100";
    wait for 10 ns;
    assert (RegDst = '0' and Jump = '0' and Branch = '1' and
    MemRead = '0' and MemtoReg = '0' and ALUOp = "01" and
    MemWrite = '0' and ALUSrc = '0' and RegWrite = '0')
    report "beq control decode failed" severity error;

    -- addi: immediate ADD and register write.
    opcode <= "001000";
    wait for 10 ns;
    assert (RegDst = '0' and Jump = '0' and Branch = '0' and
    MemRead = '0' and MemtoReg = '0' and ALUOp = "00" and
    MemWrite = '0' and ALUSrc = '1' and RegWrite = '1')
    report "addi control decode failed" severity error;

    -- j: jump asserted; ALUOp remains reserved.
    opcode <= "000010";
    wait for 10 ns;
    assert (RegDst = '0' and Jump = '1' and Branch = '0' and
    MemRead = '0' and MemtoReg = '0' and ALUOp = "11" and
    MemWrite = '0' and ALUSrc = '0' and RegWrite = '0')
    report "j control decode failed" severity error;

    -- Unsupported opcode: all side effects disabled, ALUOp reserved.
    opcode <= "111111";
    wait for 10 ns;
    assert (RegDst = '0' and Jump = '0' and Branch = '0' and
    MemRead = '0' and MemtoReg = '0' and ALUOp = "11" and
    MemWrite = '0' and ALUSrc = '0' and RegWrite = '0')
    report "unsupported opcode defaults failed" severity error;

    report "tb_Control PASS" severity note;
    wait;
  end process;
end Behavioral;
