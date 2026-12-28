--made by yousef
library IEEE;
use IEEE.STD_LOGIC_1164.all;
use IEEE.NUMERIC_STD.all;
use work.Mypackage.all;

entity Main_module is
  port (
    CLK       : in std_logic;
    RST       : in std_logic;
    Writedata : out std_logic_vector(31 downto 0);
    dataadr   : out std_logic_vector(31 downto 0);
    memwrite  : out std_logic
  );
end entity Main_module;

architecture Structural of Main_module is
  signal s_pc_out     : std_logic_vector(31 downto 0);
  signal s_instr      : std_logic_vector(31 downto 0);
  signal s_alu_result : std_logic_vector(31 downto 0);
  signal s_write_data : std_logic_vector(31 downto 0);
  signal s_dm_read    : std_logic_vector(31 downto 0);
  signal s_alu_op     : std_logic_vector(1 downto 0);
  signal s_alu_ctrl   : std_logic_vector(3 downto 0);
  signal s_zero       : std_logic;

  signal s_reg_dst    : std_logic;
  signal s_jump       : std_logic;
  signal s_branch     : std_logic;
  signal s_mem_read   : std_logic;
  signal s_mem_to_reg : std_logic;
  signal s_mem_write  : std_logic;
  signal s_alu_src    : std_logic;
  signal s_reg_write  : std_logic;
begin
  -- Instruction Memory
  u_instr_mem : entity work.InstructionMemory
    port map
    (
      addr  => s_pc_out,
      instr => s_instr
    );

  -- Main Control Unit
  u_control : entity work.Control
    port map
    (
      opcode   => s_instr(31 downto 26),
      RegDst   => s_reg_dst,
      Jump     => s_jump,
      Branch   => s_branch,
      MemRead  => s_mem_read,
      MemtoReg => s_mem_to_reg,
      ALUOp    => s_alu_op,
      MemWrite => s_mem_write,
      ALUSrc   => s_alu_src,
      RegWrite => s_reg_write
    );

  -- ALU Control Unit
  u_alu_control : entity work.ALUControl
    port map
    (
      alu_op   => s_alu_op,
      funct    => s_instr(5 downto 0),
      alu_ctrl => s_alu_ctrl
    );

  -- Data Memory
  u_data_mem : entity work.DataMemory
    port map
    (
      clk        => CLK,
      mem_write  => s_mem_write,
      mem_read   => s_mem_read,
      addr       => s_alu_result,
      write_data => s_write_data,
      read_data  => s_dm_read
    );

  -- Core Datapath
  u_datapath : entity work.Datapath
    port map
    (
      clk        => CLK,
      rst        => RST,
      RegDst     => s_reg_dst,
      Jump       => s_jump,
      Branch     => s_branch,
      MemRead    => s_mem_read,
      MemtoReg   => s_mem_to_reg,
      MemWrite   => s_mem_write,
      ALUSrc     => s_alu_src,
      RegWrite   => s_reg_write,
      alu_ctrl   => s_alu_ctrl,
      instr      => s_instr,
      dm_read    => s_dm_read,
      zero       => s_zero,
      alu_result => s_alu_result,
      read_data2 => s_write_data,
      pc_out     => s_pc_out
    );

  Writedata <= s_write_data;
  dataadr   <= s_alu_result;
  memwrite  <= s_mem_write;
end architecture Structural;