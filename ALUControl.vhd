-- made by mohamed elsheikh
library IEEE;
use IEEE.STD_LOGIC_1164.all;
use IEEE.NUMERIC_STD.all;

entity ALUControl is
  port (
    alu_op   : in std_logic_vector(1 downto 0);
    funct    : in std_logic_vector(5 downto 0);
    alu_ctrl : out std_logic_vector(3 downto 0)
  );
end ALUControl;

architecture Behavioral of ALUControl is
begin
  process (alu_op, funct)
  begin
    -- 1111 is reserved by the Phase1 ALU and returns zero for this code.
    alu_ctrl <= "1111";

    case alu_op is
      when "00" => -- load/store/addi address arithmetic
        alu_ctrl <= "0010"; -- ADD

      when "01" => -- branch comparison
        alu_ctrl <= "0110"; -- SUB

      when "10" => -- R-type funct field
        case funct is
          when "100100" => alu_ctrl <= "0000"; -- AND
          when "100101" => alu_ctrl <= "0001"; -- OR
          when "100000" => alu_ctrl <= "0010"; -- ADD
          when "100010" => alu_ctrl <= "0110"; -- SUB
          when "101010" => alu_ctrl <= "0111"; -- SLT
          when "100111" => alu_ctrl <= "1100"; -- NOR
          when others   => null; -- unsupported R-type funct
        end case;

      when others =>
        null;
    end case;
  end process;
end Behavioral;
