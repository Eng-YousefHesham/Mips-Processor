--maed by michael
library IEEE;
use IEEE.STD_LOGIC_1164.all;
use IEEE.NUMERIC_STD.all;

entity SignExtend is
  port (
    imm16 : in std_logic_vector(15 downto 0);
    imm32 : out std_logic_vector(31 downto 0)
  );
end SignExtend;

architecture Behavioral of SignExtend is
begin

  imm32 <= std_logic_vector(resize(signed(imm16), 32));

end Behavioral;
