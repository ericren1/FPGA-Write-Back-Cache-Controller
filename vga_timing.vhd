----------------------------------------------------------------------------------
-- vga_timing.vhd : horizontal/vertical pixel counters and HSync/VSync generator.
--
--   h_count : 0..799  (0..639 visible, then front porch, sync, back porch)
--   v_count : 0..524  (0..479 visible, then front porch, sync, back porch)
--   frame_tick : one-clock pulse at the start of vertical blanking
--                (line 480). Moving objects update on this pulse, so they
--                never change position while the screen is being drawn.
--
-- HSync/VSync are registered, so they come out one clock after the counts.
-- vga_renderer also registers the colours, so sync and RGB stay lined up.
----------------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use work.game_pkg.all;

entity vga_timing is
  port (
    clk        : in  std_logic;                        -- 25 MHz
    h_count    : out integer range 0 to H_TOTAL - 1;
    v_count    : out integer range 0 to V_TOTAL - 1;
    h_sync     : out std_logic;
    v_sync     : out std_logic;
    frame_tick : out std_logic
  );
end vga_timing;

architecture rtl of vga_timing is
  signal h : integer range 0 to H_TOTAL - 1 := 0;
  signal v : integer range 0 to V_TOTAL - 1 := 0;
begin

  process (clk)
  begin
    if rising_edge(clk) then
      -- counters
      if h = H_TOTAL - 1 then
        h <= 0;
        if v = V_TOTAL - 1 then
          v <= 0;
        else
          v <= v + 1;
        end if;
      else
        h <= h + 1;
      end if;

      -- horizontal sync: pixels 656..751
      if (h >= H_ACTIVE + H_FP) and (h < H_ACTIVE + H_FP + H_PULSE) then
        h_sync <= SYNC_ACTIVE;
      else
        h_sync <= not SYNC_ACTIVE;
      end if;

      -- vertical sync: lines 490..491
      if (v >= V_ACTIVE + V_FP) and (v < V_ACTIVE + V_FP + V_PULSE) then
        v_sync <= SYNC_ACTIVE;
      else
        v_sync <= not SYNC_ACTIVE;
      end if;

      -- once-per-frame update pulse
      if (h = 0) and (v = V_ACTIVE) then
        frame_tick <= '1';
      else
        frame_tick <= '0';
      end if;
    end if;
  end process;

  h_count <= h;
  v_count <= v;

end rtl;
