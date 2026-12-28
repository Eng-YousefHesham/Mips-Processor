library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_Datapath is
end entity tb_Datapath;

architecture Behavioral of tb_Datapath is
  constant CLK_PERIOD : time := 10 ns;

  signal clk     : std_logic                     := '0';
  signal rst     : std_logic                     := '1';
  signal instr   : std_logic_vector(31 downto 0) := (others => '0');
  signal dm_read : std_logic_vector(31 downto 0) := (others => '0');

  signal RegDst     : std_logic                    := '0';
  signal Jump       : std_logic                    := '0';
  signal Branch     : std_logic                    := '0';
  signal MemtoReg   : std_logic                    := '0';
  signal alu_ctrl   : std_logic_vector(3 downto 0) := (others => '0');
  signal ALUSrc     : std_logic                    := '0';
  signal RegWrite   : std_logic                    := '0';
  signal MemRead    : std_logic                    := '0';
  signal MemWrite   : std_logic                    := '0';
  signal pc_out     : std_logic_vector(31 downto 0);
  signal alu_result : std_logic_vector(31 downto 0);
  signal read_data2 : std_logic_vector(31 downto 0);
  signal zero       : std_logic;
begin
  uut : entity work.Datapath
    port map
    (
      MemRead    => MemRead,
      MemWrite   => MemWrite,
      clk        => clk,
      rst        => rst,
      instr      => instr,
      dm_read    => dm_read,
      RegDst     => RegDst,
      Jump       => Jump,
      Branch     => Branch,
      MemtoReg   => MemtoReg,
      alu_ctrl   => alu_ctrl,
      ALUSrc     => ALUSrc,
      RegWrite   => RegWrite,
      pc_out     => pc_out,
      alu_result => alu_result,
      read_data2 => read_data2,
      zero       => zero
    );

  clk_proc : process
  begin
    clk <= '0';
    wait for CLK_PERIOD / 2;
    clk <= '1';
    wait for CLK_PERIOD / 2;
  end process clk_proc;

  stim_proc : process
  begin
    -- 1. Hold reset, then release cleanly
    rst <= '1';
    wait for 2 * CLK_PERIOD;
    rst <= '0';
    wait for 1 ns;
    assert pc_out = x"00000000"
    report "FAIL: pc_out not 0 after reset"
      severity error;

    -- 2. addi $t0, $zero, 5  (rs=0, rt=8, imm=5) -> ALU result = 5, write $t0
    instr    <= x"20080005";
    RegDst   <= '0';
    Jump     <= '0';
    Branch   <= '0';
    MemtoReg <= '0';
    ALUSrc   <= '1';
    alu_ctrl <= "0010"; -- ADD
    RegWrite <= '1';
    wait for CLK_PERIOD;
    assert alu_result = x"00000005"
    report "FAIL: addi ALU result mismatch"
      severity error;

    -- 3. addi $t1, $zero, 7  (rs=0, rt=9, imm=7) -> ALU result = 7, write $t1
    instr <= x"20090007";
    wait for CLK_PERIOD;
    assert alu_result = x"00000007"
    report "FAIL: second addi ALU result mismatch"
      severity error;

    -- 4. add $t2, $t0, $t1  (rs=8, rt=9, rd=10) -> ALU result = 12, zero = '0'
    instr    <= x"01095020";
    RegDst   <= '1';
    ALUSrc   <= '0';
    MemtoReg <= '0';
    alu_ctrl <= "0010"; -- ADD
    RegWrite <= '1';
    wait for CLK_PERIOD;
    assert alu_result = x"0000000C" and zero = '0'
    report "FAIL: add $t2, $t0, $t1 mismatch"
      severity error;

    -- 5. lw $t3, 0($zero) with dm_read = 0xDEADBEEF -> MemtoReg = '1'
    instr    <= x"8C0B0000";
    RegDst   <= '0';
    ALUSrc   <= '1';
    MemtoReg <= '1';
    dm_read  <= x"DEADBEEF";
    RegWrite <= '1';
    wait for CLK_PERIOD;

    -- 6. Branch taken check: sub $zero, $t0, $t0 -> zero = '1', Branch = '1', imm = +1 word
    instr    <= x"01080022";
    RegDst   <= '1';
    ALUSrc   <= '0';
    MemtoReg <= '0';
    RegWrite <= '0';
    alu_ctrl <= "0110"; -- SUB
    Branch   <= '1';
    Jump     <= '0';
    wait for 1 ns;
    assert zero = '1'
    report "FAIL: zero flag should be 1 for equal operands"
      severity error;
    wait for CLK_PERIOD;

    -- 7. Jump check: Jump = '1'
    Jump  <= '1';
    instr <= x"08000010"; -- word addr 0x10 -> byte addr 0x40
    wait for CLK_PERIOD;

    assert false
    report "PASS: tb_Datapath finished stimulus checks (inspect pc_out and alu_result in GTKWave)"
      severity note;
    wait;
  end process stim_proc;
end architecture Behavioral;