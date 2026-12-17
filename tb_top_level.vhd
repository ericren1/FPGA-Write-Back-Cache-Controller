----------------------------------------------------------------------------------
-- tb_top_level.vhd : ISim testbench.
--   * drives the 50 MHz clock
--   * holds SW0 on (blue player moves up) to show the switches working
--   * checks the HSync period (32 us), HSync pulse width (3.84 us),
--     VSync period (16.8 ms) and VSync pulse width (64 us)
--
-- Run for 40 ms:   ISim console ->  run 40 ms
-- Results print in the ISim console as "Note:" lines (or "Error:" if wrong).
----------------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use work.game_pkg.all;

entity tb_top_level is
end tb_top_level;

architecture sim of tb_top_level is
  constant CLK_PERIOD : time := 20 ns;            -- 50 MHz
  constant PIX        : time := 2 * CLK_PERIOD;   -- 40 ns (25 MHz)

  signal clk     : std_logic := '0';
  signal SW0, SW1, SW2, SW3 : std_logic := '0';
  signal H, V, DAC_CLK : std_logic;
  signal Rout, Gout, Bout : std_logic_vector(7 downto 0);
begin

  uut : entity work.top_level
    port map (
      clk => clk, SW0 => SW0, SW1 => SW1, SW2 => SW2, SW3 => SW3,
      H => H, V => V, DAC_CLK => DAC_CLK,
      Rout => Rout, Gout => Gout, Bout => Bout
    );

  clk <= not clk after CLK_PERIOD / 2;

  SW0 <= '1';   -- blue player moving up during the simulation

  -- HSync checks
  check_h : process
    variable t1, t2, t3 : time;
  begin
    wait until H = SYNC_ACTIVE;   -- skip power-up
    wait until H = not SYNC_ACTIVE;
    wait until H = SYNC_ACTIVE;  t1 := now;
    wait until H = not SYNC_ACTIVE; t2 := now;
    wait until H = SYNC_ACTIVE;  t3 := now;
    assert (t3 - t1) = H_TOTAL * PIX
      report "HSync period WRONG" severity error;
    assert (t2 - t1) = H_PULSE * PIX
      report "HSync pulse width WRONG" severity error;
    report "HSync period = " & integer'image((t3 - t1) / 1 ns) &
           " ns (expect 32000), pulse = " & integer'image((t2 - t1) / 1 ns) &
           " ns (expect 3840)";
    wait;
  end process;

  -- VSync checks
  check_v : process
    variable t1, t2, t3 : time;
  begin
    wait until V = SYNC_ACTIVE;  t1 := now;   -- first VSync pulse (~15.7 ms)
    wait until V = not SYNC_ACTIVE; t2 := now;
    wait until V = SYNC_ACTIVE;  t3 := now;
    assert (t3 - t1) = H_TOTAL * V_TOTAL * PIX
      report "VSync period WRONG" severity error;
    assert (t2 - t1) = V_PULSE * H_TOTAL * PIX
      report "VSync pulse width WRONG" severity error;
    report "VSync period = " & integer'image((t3 - t1) / 1 ns) &
           " ns (expect 16800000), pulse = " & integer'image((t2 - t1) / 1 ns) &
           " ns (expect 64000)";
    wait;
  end process;

end sim;
