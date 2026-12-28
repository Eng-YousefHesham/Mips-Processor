--made by yousef
library IEEE;
use IEEE.STD_LOGIC_1164.all;
use IEEE.NUMERIC_STD.all;
use work.Mypackage.all;

entity Datapath is
  port (
    clk        : in std_logic;
    rst        : in std_logic;
    RegDst     : in std_logic;
    Jump       : in std_logic;
    Branch     : in std_logic;
    MemRead    : in std_logic;
    MemtoReg   : in std_logic;
    MemWrite   : in std_logic;
    ALUSrc     : in std_logic;
    RegWrite   : in std_logic;
    alu_ctrl   : in std_logic_vector(3 downto 0);
    instr      : in std_logic_vector(31 downto 0);
    dm_read    : in std_logic_vector(31 downto 0);
    zero       : out std_logic;
    alu_result : out std_logic_vector(31 downto 0);
    read_data2 : out std_logic_vector(31 downto 0);
    pc_out     : out std_logic_vector(31 downto 0)
  );
end entity Datapath;

architecture Structural of Datapath is
  signal s_pc_cur        : std_logic_vector(31 downto 0);
  signal s_pc_plus4      : std_logic_vector(31 downto 0);
  signal s_pc_branch_in  : std_logic_vector(31 downto 0);
  signal s_pc_branch_out : std_logic_vector(31 downto 0);
  signal s_pc_jump_addr  : std_logic_vector(31 downto 0);
  signal s_pc_next       : std_logic_vector(31 downto 0);
  signal s_pc_src        : std_logic;

  signal s_write_reg    : std_logic_vector(4 downto 0);
  signal s_write_reg_32 : std_logic_vector(31 downto 0);
  signal s_read_data1   : std_logic_vector(31 downto 0);
  signal s_read_data2   : std_logic_vector(31 downto 0);
  signal s_reg_write_wd : std_logic_vector(31 downto 0);

  signal s_sign_ext      : std_logic_vector(31 downto 0);
  signal s_branch_shl2   : std_logic_vector(31 downto 0);
  signal s_jump_shl2_in  : std_logic_vector(31 downto 0);
  signal s_jump_shl2_out : std_logic_vector(31 downto 0);
  signal s_alu_src_b     : std_logic_vector(31 downto 0);
  signal s_alu_out       : std_logic_vector(31 downto 0);
  signal s_zero_int      : std_logic;

  -- 5-bit mux helper signals
  signal s_rt_32 : std_logic_vector(31 downto 0);
  signal s_rd_32 : std_logic_vector(31 downto 0);
begin
  -- Program Counter
  u_pc : entity work.PC
    port map
    (
      clk     => clk,
      rst     => rst,
      pc_next => s_pc_next,
      pc_out  => s_pc_cur
    );

  pc_out <= s_pc_cur;

  -- PC + 4
  s_pc_plus4 <= std_logic_vector(unsigned(s_pc_cur) + to_unsigned(4, 32));

  -- Sign-extend 16-bit immediate
  u_sign_ext : entity work.SignExtend
    port map
    (
      imm16 => instr(15 downto 0),
      imm32 => s_sign_ext
    );

  -- Shift-left-2 for branch offset
  u_branch_shl2 : entity work.ShiftLeft2
    port map
    (
      din  => s_sign_ext,
      dout => s_branch_shl2
    );

  -- Branch target address: (PC + 4) + (sign_ext << 2)
  s_pc_branch_in <= std_logic_vector(unsigned(s_pc_plus4) + unsigned(s_branch_shl2));

  -- Branch decision
  s_pc_src <= Branch and s_zero_int;

  -- Branch mux (selects PC+4 or branch target)
  u_branch_mux : entity work.Mux2to1
    generic map(WIDTH => 32)
    port map
    (
      sel => s_pc_src,
      d0  => s_pc_plus4,
      d1  => s_pc_branch_in,
      y   => s_pc_branch_out
    );

  -- Jump target address: {(PC+4)[31:28], (instr[25:0] << 2)[27:0]}
  s_jump_shl2_in <= "000000" & instr(25 downto 0);
  u_jump_shl2 : entity work.ShiftLeft2
    port map
    (
      din  => s_jump_shl2_in,
      dout => s_jump_shl2_out
    );
  s_pc_jump_addr <= s_pc_plus4(31 downto 28) & s_jump_shl2_out(27 downto 0);

  -- Jump mux (selects branch/sequential PC or jump target)
  u_jump_mux : entity work.Mux2to1
    generic map(WIDTH => 32)
    port map
    (
      sel => Jump,
      d0  => s_pc_branch_out,
      d1  => s_pc_jump_addr,
      y   => s_pc_next
    );

  -- RegDst mux (rt vs rd, adapted to 32-bit Mux2to1 generic)
  s_rt_32 <= (31 downto 5 => '0') & instr(20 downto 16);
  s_rd_32 <= (31 downto 5 => '0') & instr(15 downto 11);
  u_regdst_mux : entity work.Mux2to1
    generic map(WIDTH => 32)
    port map
    (
      sel => RegDst,
      d0  => s_rt_32,
      d1  => s_rd_32,
      y   => s_write_reg_32
    );
  s_write_reg <= s_write_reg_32(4 downto 0);

  -- Register File
  u_reg_file : entity work.RegisterFile
    port map
    (
      read_sel1  => instr(25 downto 21),
      read_sel2  => instr(20 downto 16),
      write_sel  => s_write_reg,
      write_ena  => RegWrite,
      clk        => clk,
      write_data => s_reg_write_wd,
      data1      => s_read_data1,
      data2      => s_read_data2
    );

  read_data2 <= s_read_data2;

  -- ALUSrc mux (read_data2 vs sign-extended immediate)
  u_alusrc_mux : entity work.Mux2to1
    generic map(WIDTH => 32)
    port map
    (
      sel => ALUSrc,
      d0  => s_read_data2,
      d1  => s_sign_ext,
      y   => s_alu_src_b
    );

  -- ALU
  u_alu : entity work.Alu
    port map
    (
      data1   => s_read_data1,
      data2   => s_alu_src_b,
      aluop   => alu_ctrl,
      dataout => s_alu_out,
      zflag   => s_zero_int
    );

  alu_result <= s_alu_out;
  zero       <= s_zero_int;

  -- MemtoReg mux (ALU result vs Data Memory read data)
  u_memtoreg_mux : entity work.Mux2to1
    generic map(WIDTH => 32)
    port map
    (
      sel => MemtoReg,
      d0  => s_alu_out,
      d1  => dm_read,
      y   => s_reg_write_wd
    );
end architecture Structural;