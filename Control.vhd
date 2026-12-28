-- made by mohamed elsheikh
library IEEE;
use IEEE.STD_LOGIC_1164.all;
use IEEE.NUMERIC_STD.all;

entity Control is
  port (
    opcode   : in std_logic_vector(5 downto 0);
    RegDst   : out std_logic;
    Jump     : out std_logic;
    Branch   : out std_logic;
    MemRead  : out std_logic;
    MemtoReg : out std_logic;
    ALUOp    : out std_logic_vector(1 downto 0);
    MemWrite : out std_logic;
    ALUSrc   : out std_logic;
    RegWrite : out std_logic
  );
end Control;

architecture Behavioral of Control is
begin
  process (opcode)
  begin

    RegDst   <= '0';
    Jump     <= '0';
    Branch   <= '0';
    MemRead  <= '0';
    MemtoReg <= '0';
    ALUOp    <= "11"; -- reserved for an unsupported opcode
    MemWrite <= '0';
    ALUSrc   <= '0';
    RegWrite <= '0';

    case opcode is
      when "000000" => -- R-type
        RegDst   <= '1';
        ALUOp    <= "10";
        RegWrite <= '1';

      when "100011" => -- lw
        ALUOp    <= "00";
        MemRead  <= '1';
        MemtoReg <= '1';
        ALUSrc   <= '1';
        RegWrite <= '1';

      when "101011" => -- sw
        ALUOp    <= "00";
        MemWrite <= '1';
        ALUSrc   <= '1';

      when "000100" => -- beq
        ALUOp  <= "01";
        Branch <= '1';

      when "001000" => -- addi
        ALUOp    <= "00";
        ALUSrc   <= '1';
        RegWrite <= '1';

      when "000010" => -- j
        Jump <= '1';

      when others =>
        null;
    end case;
  end process;
end Behavioral;
