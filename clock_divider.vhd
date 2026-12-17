----------------------------------------------------------------------------------
-- clock_divider.vhd : 50 MHz board clock -> 25 MHz VGA pixel clock (divide by 2)
----------------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity clock_divider is
  port (
    clk_50 : in  std_logic;
    clk_25 : out std_logic
  );
end clock_divider;

architecture rtl of clock_divider is
  signal clk_div : std_logic := '0';
begin
  process (clk_50)
  begin
    if rising_edge(clk_50) then
      clk_div <= not clk_div;
    end if;
  end process;

  clk_25 <= clk_div;
end rtl;
