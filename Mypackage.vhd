--made by john
library IEEE;
use IEEE.STD_LOGIC_1164.all;

package Mypackage is

  component RegisterFile is
    port (
      read_sel1  : in std_logic_vector(4 downto 0);
      read_sel2  : in std_logic_vector(4 downto 0);
      write_sel  : in std_logic_vector(4 downto 0);
      write_ena  : in std_logic;
      clk        : in std_logic;
      write_data : in std_logic_vector(31 downto 0);
      data1      : out std_logic_vector(31 downto 0);
      data2      : out std_logic_vector(31 downto 0)
    );
  end component;

  component Alu is
    port (
      data1   : in std_logic_vector(31 downto 0);
      data2   : in std_logic_vector(31 downto 0);
      aluop   : in std_logic_vector(3 downto 0);
      dataout : out std_logic_vector(31 downto 0);
      zflag   : out std_logic
    );
  end component;

  component PC is
    port (
      clk     : in std_logic;
      rst     : in std_logic;
      pc_next : in std_logic_vector(31 downto 0);
      pc_out  : out std_logic_vector(31 downto 0)
    );
  end component;

  component InstructionMemory is
    port (
      addr  : in std_logic_vector(31 downto 0);
      instr : out std_logic_vector(31 downto 0)
    );
  end component;

  component DataMemory is
    port (
      clk        : in std_logic;
      mem_write  : in std_logic;
      mem_read   : in std_logic;
      addr       : in std_logic_vector(31 downto 0);
      write_data : in std_logic_vector(31 downto 0);
      read_data  : out std_logic_vector(31 downto 0)
    );
  end component;

  component Control is
    port (
      opcode   : in std_logic_vector(5 downto 0);
      RegDst   : out std_logic;
      Jump     : out std_logic;
      Branch   : out std_logic;
      MemRead  : out std_logic;
      MemtoReg : out std_logic;
      MemWrite : out std_logic;
      ALUSrc   : out std_logic;
      RegWrite : out std_logic;
      ALUOp    : out std_logic_vector(1 downto 0)
    );
  end component;

  component ALUControl is
    port (
      alu_op   : in std_logic_vector(1 downto 0);
      funct    : in std_logic_vector(5 downto 0);
      alu_ctrl : out std_logic_vector(3 downto 0)
    );
  end component;

  component SignExtend is
    port (
      imm16 : in std_logic_vector(15 downto 0);
      imm32 : out std_logic_vector(31 downto 0)
    );
  end component;

  component ShiftLeft2 is
    port (
      din  : in std_logic_vector(31 downto 0);
      dout : out std_logic_vector(31 downto 0)
    );
  end component;

  component Mux2to1 is
    generic (
      WIDTH : integer := 32
    );
    port (
      sel : in std_logic;
      d0  : in std_logic_vector(WIDTH - 1 downto 0);
      d1  : in std_logic_vector(WIDTH - 1 downto 0);
      y   : out std_logic_vector(WIDTH - 1 downto 0)
    );
  end component;

  component Datapath is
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
  end component;

end Mypackage;