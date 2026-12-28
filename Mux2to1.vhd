--made by michael
library IEEE;
use IEEE.STD_LOGIC_1164.all;
use IEEE.NUMERIC_STD.all;

entity Mux2to1 is
  generic (
    WIDTH : integer := 32
  );
  port (
    sel : in std_logic;
    d0  : in std_logic_vector(WIDTH - 1 downto 0);
    d1  : in std_logic_vector(WIDTH - 1 downto 0);
    y   : out std_logic_vector(WIDTH - 1 downto 0)
  );
end Mux2to1;

architecture Behavioral of Mux2to1 is
begin

  y <= d0 when sel = '0' else
    d1;

end Behavioral;
